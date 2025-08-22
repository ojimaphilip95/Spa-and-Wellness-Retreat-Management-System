;; Spa and Wellness Retreat Booking Management Contract
;; Handles guest registration, booking coordination, and payment processing

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-GUEST-NOT-FOUND (err u101))
(define-constant ERR-BOOKING-NOT-FOUND (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-BOOKING-ALREADY-EXISTS (err u104))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u105))
(define-constant ERR-BOOKING-NOT-CANCELLABLE (err u106))
(define-constant ERR-INVALID-STATUS (err u107))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var next-guest-id uint u1)
(define-data-var next-booking-id uint u1)
(define-data-var next-package-id uint u1)

;; Guest data structure
(define-map guests
  { guest-id: uint }
  {
    name: (string-ascii 100),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    emergency-contact: (string-ascii 100),
    created-at: uint,
    total-bookings: uint,
    loyalty-points: uint,
    is-active: bool
  }
)

;; Treatment package data structure
(define-map treatment-packages
  { package-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    base-price: uint,
    duration-hours: uint,
    max-guests: uint,
    includes-meals: bool,
    includes-accommodation: bool,
    is-active: bool,
    created-by: principal
  }
)

;; Booking data structure
(define-map bookings
  { booking-id: uint }
  {
    guest-id: uint,
    package-id: uint,
    start-date: uint,
    end-date: uint,
    total-amount: uint,
    paid-amount: uint,
    guest-count: uint,
    special-requests: (string-ascii 500),
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    created-by: principal
  }
)

;; Payment records
(define-map payments
  { payment-id: uint }
  {
    booking-id: uint,
    amount: uint,
    payment-method: (string-ascii 50),
    transaction-hash: (string-ascii 100),
    processed-at: uint,
    processed-by: principal
  }
)

(define-data-var next-payment-id uint u1)

;; Guest registration function
(define-public (register-guest
  (name (string-ascii 100))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (emergency-contact (string-ascii 100)))
  (let ((guest-id (var-get next-guest-id)))
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len email) u0) ERR-INVALID-INPUT)
    (asserts! (> (len phone) u0) ERR-INVALID-INPUT)

    (map-set guests
      { guest-id: guest-id }
      {
        name: name,
        email: email,
        phone: phone,
        emergency-contact: emergency-contact,
        created-at: block-height,
        total-bookings: u0,
        loyalty-points: u0,
        is-active: true
      }
    )

    (var-set next-guest-id (+ guest-id u1))
    (ok guest-id)
  )
)

;; Create treatment package function
(define-public (create-treatment-package
  (name (string-ascii 100))
  (description (string-ascii 500))
  (base-price uint)
  (duration-hours uint)
  (max-guests uint)
  (includes-meals bool)
  (includes-accommodation bool))
  (let ((package-id (var-get next-package-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> base-price u0) ERR-INVALID-INPUT)
    (asserts! (> duration-hours u0) ERR-INVALID-INPUT)
    (asserts! (> max-guests u0) ERR-INVALID-INPUT)

    (map-set treatment-packages
      { package-id: package-id }
      {
        name: name,
        description: description,
        base-price: base-price,
        duration-hours: duration-hours,
        max-guests: max-guests,
        includes-meals: includes-meals,
        includes-accommodation: includes-accommodation,
        is-active: true,
        created-by: tx-sender
      }
    )

    (var-set next-package-id (+ package-id u1))
    (ok package-id)
  )
)

;; Create booking function
(define-public (create-booking
  (guest-id uint)
  (package-id uint)
  (start-date uint)
  (end-date uint)
  (guest-count uint)
  (special-requests (string-ascii 500)))
  (let (
    (booking-id (var-get next-booking-id))
    (guest-data (unwrap! (map-get? guests { guest-id: guest-id }) ERR-GUEST-NOT-FOUND))
    (package-data (unwrap! (map-get? treatment-packages { package-id: package-id }) ERR-BOOKING-NOT-FOUND))
    (total-amount (* (get base-price package-data) guest-count))
  )
    (asserts! (get is-active guest-data) ERR-INVALID-INPUT)
    (asserts! (get is-active package-data) ERR-INVALID-INPUT)
    (asserts! (> start-date block-height) ERR-INVALID-INPUT)
    (asserts! (> end-date start-date) ERR-INVALID-INPUT)
    (asserts! (> guest-count u0) ERR-INVALID-INPUT)
    (asserts! (<= guest-count (get max-guests package-data)) ERR-INVALID-INPUT)

    (map-set bookings
      { booking-id: booking-id }
      {
        guest-id: guest-id,
        package-id: package-id,
        start-date: start-date,
        end-date: end-date,
        total-amount: total-amount,
        paid-amount: u0,
        guest-count: guest-count,
        special-requests: special-requests,
        status: "pending",
        created-at: block-height,
        updated-at: block-height,
        created-by: tx-sender
      }
    )

    ;; Update guest booking count
    (map-set guests
      { guest-id: guest-id }
      (merge guest-data { total-bookings: (+ (get total-bookings guest-data) u1) })
    )

    (var-set next-booking-id (+ booking-id u1))
    (ok booking-id)
  )
)

;; Process payment function
(define-public (process-payment
  (booking-id uint)
  (amount uint)
  (payment-method (string-ascii 50))
  (transaction-hash (string-ascii 100)))
  (let (
    (payment-id (var-get next-payment-id))
    (booking-data (unwrap! (map-get? bookings { booking-id: booking-id }) ERR-BOOKING-NOT-FOUND))
    (new-paid-amount (+ (get paid-amount booking-data) amount))
  )
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (asserts! (> (len payment-method) u0) ERR-INVALID-INPUT)
    (asserts! (is-eq (get status booking-data) "pending") ERR-INVALID-STATUS)

    ;; Record payment
    (map-set payments
      { payment-id: payment-id }
      {
        booking-id: booking-id,
        amount: amount,
        payment-method: payment-method,
        transaction-hash: transaction-hash,
        processed-at: block-height,
        processed-by: tx-sender
      }
    )

    ;; Update booking with new paid amount
    (let ((new-status (if (>= new-paid-amount (get total-amount booking-data)) "confirmed" "pending")))
      (map-set bookings
        { booking-id: booking-id }
        (merge booking-data {
          paid-amount: new-paid-amount,
          status: new-status,
          updated-at: block-height
        })
      )
    )

    ;; Award loyalty points (1 point per 1000 units paid)
    (let (
      (guest-data (unwrap! (map-get? guests { guest-id: (get guest-id booking-data) }) ERR-GUEST-NOT-FOUND))
      (points-earned (/ amount u1000))
    )
      (map-set guests
        { guest-id: (get guest-id booking-data) }
        (merge guest-data { loyalty-points: (+ (get loyalty-points guest-data) points-earned) })
      )
    )

    (var-set next-payment-id (+ payment-id u1))
    (ok payment-id)
  )
)

;; Cancel booking function
(define-public (cancel-booking (booking-id uint))
  (let ((booking-data (unwrap! (map-get? bookings { booking-id: booking-id }) ERR-BOOKING-NOT-FOUND)))
    (asserts! (or
      (is-eq tx-sender (get created-by booking-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (or
      (is-eq (get status booking-data) "pending")
      (is-eq (get status booking-data) "confirmed")
    ) ERR-BOOKING-NOT-CANCELLABLE)

    (map-set bookings
      { booking-id: booking-id }
      (merge booking-data {
        status: "cancelled",
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Update booking status function
(define-public (update-booking-status
  (booking-id uint)
  (new-status (string-ascii 20)))
  (let ((booking-data (unwrap! (map-get? bookings { booking-id: booking-id }) ERR-BOOKING-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len new-status) u0) ERR-INVALID-INPUT)

    (map-set bookings
      { booking-id: booking-id }
      (merge booking-data {
        status: new-status,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Read-only functions

;; Get guest details
(define-read-only (get-guest (guest-id uint))
  (map-get? guests { guest-id: guest-id })
)

;; Get booking details
(define-read-only (get-booking (booking-id uint))
  (map-get? bookings { booking-id: booking-id })
)

;; Get treatment package details
(define-read-only (get-treatment-package (package-id uint))
  (map-get? treatment-packages { package-id: package-id })
)

;; Get payment details
(define-read-only (get-payment (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

;; Get guest booking count
(define-read-only (get-guest-booking-count (guest-id uint))
  (match (map-get? guests { guest-id: guest-id })
    guest-data (ok (get total-bookings guest-data))
    ERR-GUEST-NOT-FOUND
  )
)

;; Calculate package price with guest count
(define-read-only (calculate-package-price (package-id uint) (guest-count uint))
  (match (map-get? treatment-packages { package-id: package-id })
    package-data (ok (* (get base-price package-data) guest-count))
    ERR-BOOKING-NOT-FOUND
  )
)

;; Check booking payment status
(define-read-only (is-booking-fully-paid (booking-id uint))
  (match (map-get? bookings { booking-id: booking-id })
    booking-data (ok (>= (get paid-amount booking-data) (get total-amount booking-data)))
    ERR-BOOKING-NOT-FOUND
  )
)

;; Get next available IDs
(define-read-only (get-next-guest-id)
  (ok (var-get next-guest-id))
)

(define-read-only (get-next-booking-id)
  (ok (var-get next-booking-id))
)

(define-read-only (get-next-package-id)
  (ok (var-get next-package-id))
)
