;; Spa and Wellness Treatment Scheduling System Contract
;; Handles treatment services, staff scheduling, and resource management

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-SERVICE-NOT-FOUND (err u201))
(define-constant ERR-STAFF-NOT-FOUND (err u202))
(define-constant ERR-SCHEDULE-NOT-FOUND (err u203))
(define-constant ERR-INVALID-INPUT (err u204))
(define-constant ERR-TIME-CONFLICT (err u205))
(define-constant ERR-STAFF-UNAVAILABLE (err u206))
(define-constant ERR-RESOURCE-UNAVAILABLE (err u207))
(define-constant ERR-INVALID-TIME-SLOT (err u208))
(define-constant ERR-SCHEDULE-ALREADY-EXISTS (err u209))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var next-service-id uint u1)
(define-data-var next-staff-id uint u1)
(define-data-var next-schedule-id uint u1)
(define-data-var next-resource-id uint u1)

;; Treatment service data structure
(define-map treatment-services
  { service-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    duration-minutes: uint,
    base-price: uint,
    required-certification: (string-ascii 50),
    max-concurrent: uint,
    requires-equipment: bool,
    equipment-type: (string-ascii 100),
    category: (string-ascii 50),
    is-active: bool,
    created-by: principal,
    created-at: uint
  }
)

;; Staff member data structure
(define-map staff-members
  { staff-id: uint }
  {
    name: (string-ascii 100),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    certifications: (string-ascii 200),
    specializations: (string-ascii 200),
    hourly-rate: uint,
    availability-start: uint,
    availability-end: uint,
    max-daily-hours: uint,
    is-active: bool,
    hire-date: uint,
    created-by: principal
  }
)

;; Resource/Equipment data structure
(define-map resources
  { resource-id: uint }
  {
    name: (string-ascii 100),
    type: (string-ascii 50),
    location: (string-ascii 100),
    capacity: uint,
    maintenance-schedule: uint,
    is-available: bool,
    created-at: uint
  }
)

;; Treatment schedule data structure
(define-map treatment-schedules
  { schedule-id: uint }
  {
    booking-id: uint,
    service-id: uint,
    staff-id: uint,
    resource-id: uint,
    guest-id: uint,
    scheduled-date: uint,
    start-time: uint,
    end-time: uint,
    guest-count: uint,
    special-notes: (string-ascii 300),
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    created-by: principal
  }
)

;; Staff availability tracking
(define-map staff-daily-schedules
  { staff-id: uint, date: uint }
  {
    total-hours-scheduled: uint,
    schedule-ids: (list 20 uint),
    is-available: bool
  }
)

;; Resource booking tracking
(define-map resource-bookings
  { resource-id: uint, time-slot: uint }
  {
    schedule-id: uint,
    is-booked: bool
  }
)

;; Create treatment service function
(define-public (create-treatment-service
  (name (string-ascii 100))
  (description (string-ascii 500))
  (duration-minutes uint)
  (base-price uint)
  (required-certification (string-ascii 50))
  (max-concurrent uint)
  (requires-equipment bool)
  (equipment-type (string-ascii 100))
  (category (string-ascii 50)))
  (let ((service-id (var-get next-service-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> duration-minutes u0) ERR-INVALID-INPUT)
    (asserts! (> base-price u0) ERR-INVALID-INPUT)
    (asserts! (> max-concurrent u0) ERR-INVALID-INPUT)

    (map-set treatment-services
      { service-id: service-id }
      {
        name: name,
        description: description,
        duration-minutes: duration-minutes,
        base-price: base-price,
        required-certification: required-certification,
        max-concurrent: max-concurrent,
        requires-equipment: requires-equipment,
        equipment-type: equipment-type,
        category: category,
        is-active: true,
        created-by: tx-sender,
        created-at: block-height
      }
    )

    (var-set next-service-id (+ service-id u1))
    (ok service-id)
  )
)

;; Register staff member function
(define-public (register-staff-member
  (name (string-ascii 100))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (certifications (string-ascii 200))
  (specializations (string-ascii 200))
  (hourly-rate uint)
  (availability-start uint)
  (availability-end uint)
  (max-daily-hours uint))
  (let ((staff-id (var-get next-staff-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len email) u0) ERR-INVALID-INPUT)
    (asserts! (> hourly-rate u0) ERR-INVALID-INPUT)
    (asserts! (< availability-start availability-end) ERR-INVALID-INPUT)
    (asserts! (> max-daily-hours u0) ERR-INVALID-INPUT)

    (map-set staff-members
      { staff-id: staff-id }
      {
        name: name,
        email: email,
        phone: phone,
        certifications: certifications,
        specializations: specializations,
        hourly-rate: hourly-rate,
        availability-start: availability-start,
        availability-end: availability-end,
        max-daily-hours: max-daily-hours,
        is-active: true,
        hire-date: block-height,
        created-by: tx-sender
      }
    )

    (var-set next-staff-id (+ staff-id u1))
    (ok staff-id)
  )
)

;; Add resource/equipment function
(define-public (add-resource
  (name (string-ascii 100))
  (type (string-ascii 50))
  (location (string-ascii 100))
  (capacity uint))
  (let ((resource-id (var-get next-resource-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len type) u0) ERR-INVALID-INPUT)
    (asserts! (> capacity u0) ERR-INVALID-INPUT)

    (map-set resources
      { resource-id: resource-id }
      {
        name: name,
        type: type,
        location: location,
        capacity: capacity,
        maintenance-schedule: u0,
        is-available: true,
        created-at: block-height
      }
    )

    (var-set next-resource-id (+ resource-id u1))
    (ok resource-id)
  )
)

;; Schedule treatment function
(define-public (schedule-treatment
  (booking-id uint)
  (service-id uint)
  (staff-id uint)
  (resource-id uint)
  (guest-id uint)
  (scheduled-date uint)
  (start-time uint)
  (guest-count uint)
  (special-notes (string-ascii 300)))
  (let (
    (schedule-id (var-get next-schedule-id))
    (service-data (unwrap! (map-get? treatment-services { service-id: service-id }) ERR-SERVICE-NOT-FOUND))
    (staff-data (unwrap! (map-get? staff-members { staff-id: staff-id }) ERR-STAFF-NOT-FOUND))
    (end-time (+ start-time (get duration-minutes service-data)))
  )
    (asserts! (get is-active service-data) ERR-INVALID-INPUT)
    (asserts! (get is-active staff-data) ERR-INVALID-INPUT)
    (asserts! (> scheduled-date block-height) ERR-INVALID-INPUT)
    (asserts! (> guest-count u0) ERR-INVALID-INPUT)
    (asserts! (<= guest-count (get max-concurrent service-data)) ERR-INVALID-INPUT)

    ;; Check staff availability
    (asserts! (is-staff-available staff-id scheduled-date start-time end-time) ERR-STAFF-UNAVAILABLE)

    ;; Check resource availability if required
    (if (get requires-equipment service-data)
      (asserts! (is-resource-available resource-id start-time end-time) ERR-RESOURCE-UNAVAILABLE)
      true
    )

    ;; Create schedule entry
    (map-set treatment-schedules
      { schedule-id: schedule-id }
      {
        booking-id: booking-id,
        service-id: service-id,
        staff-id: staff-id,
        resource-id: resource-id,
        guest-id: guest-id,
        scheduled-date: scheduled-date,
        start-time: start-time,
        end-time: end-time,
        guest-count: guest-count,
        special-notes: special-notes,
        status: "scheduled",
        created-at: block-height,
        updated-at: block-height,
        created-by: tx-sender
      }
    )

    ;; Update staff daily schedule
    (update-staff-daily-schedule staff-id scheduled-date schedule-id (get duration-minutes service-data))

    ;; Book resource if required
    (if (get requires-equipment service-data)
      (map-set resource-bookings
        { resource-id: resource-id, time-slot: start-time }
        { schedule-id: schedule-id, is-booked: true }
      )
      true
    )

    (var-set next-schedule-id (+ schedule-id u1))
    (ok schedule-id)
  )
)

;; Reschedule treatment function
(define-public (reschedule-treatment
  (schedule-id uint)
  (new-date uint)
  (new-start-time uint))
  (let (
    (schedule-data (unwrap! (map-get? treatment-schedules { schedule-id: schedule-id }) ERR-SCHEDULE-NOT-FOUND))
    (service-data (unwrap! (map-get? treatment-services { service-id: (get service-id schedule-data) }) ERR-SERVICE-NOT-FOUND))
    (new-end-time (+ new-start-time (get duration-minutes service-data)))
  )
    (asserts! (or
      (is-eq tx-sender (get created-by schedule-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (> new-date block-height) ERR-INVALID-INPUT)
    (asserts! (is-eq (get status schedule-data) "scheduled") ERR-INVALID-INPUT)

    ;; Check new time slot availability
    (asserts! (is-staff-available (get staff-id schedule-data) new-date new-start-time new-end-time) ERR-STAFF-UNAVAILABLE)

    ;; Free up old resource booking
    (if (get requires-equipment service-data)
      (map-delete resource-bookings { resource-id: (get resource-id schedule-data), time-slot: (get start-time schedule-data) })
      true
    )

    ;; Update schedule
    (map-set treatment-schedules
      { schedule-id: schedule-id }
      (merge schedule-data {
        scheduled-date: new-date,
        start-time: new-start-time,
        end-time: new-end-time,
        updated-at: block-height
      })
    )

    ;; Book new resource slot
    (if (get requires-equipment service-data)
      (map-set resource-bookings
        { resource-id: (get resource-id schedule-data), time-slot: new-start-time }
        { schedule-id: schedule-id, is-booked: true }
      )
      true
    )

    (ok true)
  )
)

;; Cancel scheduled treatment function
(define-public (cancel-scheduled-treatment (schedule-id uint))
  (let (
    (schedule-data (unwrap! (map-get? treatment-schedules { schedule-id: schedule-id }) ERR-SCHEDULE-NOT-FOUND))
    (service-data (unwrap! (map-get? treatment-services { service-id: (get service-id schedule-data) }) ERR-SERVICE-NOT-FOUND))
  )
    (asserts! (or
      (is-eq tx-sender (get created-by schedule-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status schedule-data) "scheduled") ERR-INVALID-INPUT)

    ;; Update schedule status
    (map-set treatment-schedules
      { schedule-id: schedule-id }
      (merge schedule-data {
        status: "cancelled",
        updated-at: block-height
      })
    )

    ;; Free up resource booking
    (if (get requires-equipment service-data)
      (map-delete resource-bookings { resource-id: (get resource-id schedule-data), time-slot: (get start-time schedule-data) })
      true
    )

    (ok true)
  )
)

;; Helper function to update staff daily schedule
(define-private (update-staff-daily-schedule (staff-id uint) (date uint) (schedule-id uint) (duration-minutes uint))
  (let (
    (current-schedule (default-to
      { total-hours-scheduled: u0, schedule-ids: (list), is-available: true }
      (map-get? staff-daily-schedules { staff-id: staff-id, date: date })
    ))
    (new-hours (+ (get total-hours-scheduled current-schedule) (/ duration-minutes u60)))
    (updated-schedule-ids (unwrap-panic (as-max-len? (append (get schedule-ids current-schedule) schedule-id) u20)))
  )
    (map-set staff-daily-schedules
      { staff-id: staff-id, date: date }
      {
        total-hours-scheduled: new-hours,
        schedule-ids: updated-schedule-ids,
        is-available: (< new-hours u8)
      }
    )
  )
)

;; Read-only functions

;; Check staff availability
(define-read-only (is-staff-available (staff-id uint) (date uint) (start-time uint) (end-time uint))
  (let (
    (staff-data (unwrap! (map-get? staff-members { staff-id: staff-id }) false))
    (daily-schedule (map-get? staff-daily-schedules { staff-id: staff-id, date: date }))
  )
    (and
      (get is-active staff-data)
      (>= start-time (get availability-start staff-data))
      (<= end-time (get availability-end staff-data))
      (match daily-schedule
        schedule (< (get total-hours-scheduled schedule) (get max-daily-hours staff-data))
        true
      )
    )
  )
)

;; Check resource availability
(define-read-only (is-resource-available (resource-id uint) (start-time uint) (end-time uint))
  (let ((resource-data (unwrap! (map-get? resources { resource-id: resource-id }) false)))
    (and
      (get is-available resource-data)
      (is-none (map-get? resource-bookings { resource-id: resource-id, time-slot: start-time }))
    )
  )
)

;; Get treatment service details
(define-read-only (get-treatment-service (service-id uint))
  (map-get? treatment-services { service-id: service-id })
)

;; Get staff member details
(define-read-only (get-staff-member (staff-id uint))
  (map-get? staff-members { staff-id: staff-id })
)

;; Get resource details
(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

;; Get treatment schedule details
(define-read-only (get-treatment-schedule (schedule-id uint))
  (map-get? treatment-schedules { schedule-id: schedule-id })
)

;; Get staff daily schedule
(define-read-only (get-staff-daily-schedule (staff-id uint) (date uint))
  (map-get? staff-daily-schedules { staff-id: staff-id, date: date })
)

;; Calculate treatment cost
(define-read-only (calculate-treatment-cost (service-id uint) (staff-id uint) (duration-override uint))
  (match (map-get? treatment-services { service-id: service-id })
    service-data
      (match (map-get? staff-members { staff-id: staff-id })
        staff-data
          (let (
            (base-cost (get base-price service-data))
            (staff-cost (* (get hourly-rate staff-data) (/ (if (> duration-override u0) duration-override (get duration-minutes service-data)) u60)))
          )
            (ok (+ base-cost staff-cost))
          )
        ERR-STAFF-NOT-FOUND
      )
    ERR-SERVICE-NOT-FOUND
  )
)

;; Get next available IDs
(define-read-only (get-next-service-id)
  (ok (var-get next-service-id))
)

(define-read-only (get-next-staff-id)
  (ok (var-get next-staff-id))
)

(define-read-only (get-next-schedule-id)
  (ok (var-get next-schedule-id))
)

(define-read-only (get-next-resource-id)
  (ok (var-get next-resource-id))
)
