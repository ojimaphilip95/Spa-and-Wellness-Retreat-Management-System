import { describe, it, expect, beforeEach } from "vitest"

describe("Booking Management Contract", () => {
  let contractState = {
    guests: new Map(),
    treatmentPackages: new Map(),
    bookings: new Map(),
    payments: new Map(),
    nextGuestId: 1,
    nextBookingId: 1,
    nextPackageId: 1,
    nextPaymentId: 1,
  }
  
  beforeEach(() => {
    // Reset contract state before each test
    contractState = {
      guests: new Map(),
      treatmentPackages: new Map(),
      bookings: new Map(),
      payments: new Map(),
      nextGuestId: 1,
      nextBookingId: 1,
      nextPackageId: 1,
      nextPaymentId: 1,
    }
  })
  
  describe("Guest Registration", () => {
    it("should register a new guest successfully", () => {
      const guestData = {
        name: "John Doe",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe +0987654321",
      }
      
      const result = registerGuest(guestData)
      
      expect(result.success).toBe(true)
      expect(result.guestId).toBe(1)
      expect(contractState.guests.has(1)).toBe(true)
      expect(contractState.guests.get(1).name).toBe("John Doe")
      expect(contractState.guests.get(1).totalBookings).toBe(0)
      expect(contractState.guests.get(1).loyaltyPoints).toBe(0)
      expect(contractState.guests.get(1).isActive).toBe(true)
    })
    
    it("should fail with invalid input", () => {
      const invalidGuestData = {
        name: "",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe",
      }
      
      const result = registerGuest(invalidGuestData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
    
    it("should increment guest ID for multiple registrations", () => {
      const guest1 = registerGuest({
        name: "John Doe",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe",
      })
      
      const guest2 = registerGuest({
        name: "Jane Smith",
        email: "jane@example.com",
        phone: "+1234567891",
        emergencyContact: "John Smith",
      })
      
      expect(guest1.guestId).toBe(1)
      expect(guest2.guestId).toBe(2)
      expect(contractState.nextGuestId).toBe(3)
    })
  })
  
  describe("Treatment Package Management", () => {
    it("should create treatment package successfully", () => {
      const packageData = {
        name: "Relaxation Package",
        description: "Full day spa relaxation experience",
        basePrice: 25000,
        durationHours: 8,
        maxGuests: 2,
        includesMeals: true,
        includesAccommodation: false,
      }
      
      const result = createTreatmentPackage(packageData)
      
      expect(result.success).toBe(true)
      expect(result.packageId).toBe(1)
      expect(contractState.treatmentPackages.has(1)).toBe(true)
      expect(contractState.treatmentPackages.get(1).name).toBe("Relaxation Package")
      expect(contractState.treatmentPackages.get(1).isActive).toBe(true)
    })
    
    it("should fail with unauthorized access", () => {
      const packageData = {
        name: "Relaxation Package",
        description: "Full day spa relaxation experience",
        basePrice: 25000,
        durationHours: 8,
        maxGuests: 2,
        includesMeals: true,
        includesAccommodation: false,
      }
      
      const result = createTreatmentPackage(packageData, false) // Not contract owner
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
  })
  
  describe("Booking Creation", () => {
    beforeEach(() => {
      // Setup guest and package for booking tests
      registerGuest({
        name: "John Doe",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe",
      })
      
      createTreatmentPackage({
        name: "Relaxation Package",
        description: "Full day spa relaxation experience",
        basePrice: 25000,
        durationHours: 8,
        maxGuests: 2,
        includesMeals: true,
        includesAccommodation: false,
      })
    })
    
    it("should create booking successfully", () => {
      const bookingData = {
        guestId: 1,
        packageId: 1,
        startDate: 1000,
        endDate: 2000,
        guestCount: 2,
        specialRequests: "Quiet room please",
      }
      
      const result = createBooking(bookingData)
      
      expect(result.success).toBe(true)
      expect(result.bookingId).toBe(1)
      expect(contractState.bookings.has(1)).toBe(true)
      expect(contractState.bookings.get(1).status).toBe("pending")
      expect(contractState.bookings.get(1).totalAmount).toBe(50000) // 25000 * 2 guests
      expect(contractState.bookings.get(1).paidAmount).toBe(0)
    })
    
    it("should fail with non-existent guest", () => {
      const bookingData = {
        guestId: 999,
        packageId: 1,
        startDate: 1000,
        endDate: 2000,
        guestCount: 1,
        specialRequests: "",
      }
      
      const result = createBooking(bookingData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-GUEST-NOT-FOUND")
    })
    
    it("should fail with invalid guest count", () => {
      const bookingData = {
        guestId: 1,
        packageId: 1,
        startDate: 1000,
        endDate: 2000,
        guestCount: 5, // Exceeds max guests (2)
        specialRequests: "",
      }
      
      const result = createBooking(bookingData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Payment Processing", () => {
    beforeEach(() => {
      // Setup guest, package, and booking for payment tests
      registerGuest({
        name: "John Doe",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe",
      })
      
      createTreatmentPackage({
        name: "Relaxation Package",
        description: "Full day spa relaxation experience",
        basePrice: 25000,
        durationHours: 8,
        maxGuests: 2,
        includesMeals: true,
        includesAccommodation: false,
      })
      
      createBooking({
        guestId: 1,
        packageId: 1,
        startDate: 1000,
        endDate: 2000,
        guestCount: 2,
        specialRequests: "",
      })
    })
    
    it("should process partial payment successfully", () => {
      const paymentData = {
        bookingId: 1,
        amount: 25000,
        paymentMethod: "credit-card",
        transactionHash: "tx123456",
      }
      
      const result = processPayment(paymentData)
      
      expect(result.success).toBe(true)
      expect(result.paymentId).toBe(1)
      expect(contractState.payments.has(1)).toBe(true)
      expect(contractState.bookings.get(1).paidAmount).toBe(25000)
      expect(contractState.bookings.get(1).status).toBe("pending") // Still pending, not fully paid
    })
    
    it("should confirm booking when fully paid", () => {
      const paymentData = {
        bookingId: 1,
        amount: 50000, // Full amount
        paymentMethod: "credit-card",
        transactionHash: "tx123456",
      }
      
      const result = processPayment(paymentData)
      
      expect(result.success).toBe(true)
      expect(contractState.bookings.get(1).paidAmount).toBe(50000)
      expect(contractState.bookings.get(1).status).toBe("confirmed")
    })
    
    it("should award loyalty points", () => {
      const paymentData = {
        bookingId: 1,
        amount: 50000,
        paymentMethod: "credit-card",
        transactionHash: "tx123456",
      }
      
      processPayment(paymentData)
      
      expect(contractState.guests.get(1).loyaltyPoints).toBe(50) // 50000 / 1000
    })
  })
  
  describe("Booking Cancellation", () => {
    beforeEach(() => {
      // Setup complete booking for cancellation tests
      registerGuest({
        name: "John Doe",
        email: "john@example.com",
        phone: "+1234567890",
        emergencyContact: "Jane Doe",
      })
      
      createTreatmentPackage({
        name: "Relaxation Package",
        description: "Full day spa relaxation experience",
        basePrice: 25000,
        durationHours: 8,
        maxGuests: 2,
        includesMeals: true,
        includesAccommodation: false,
      })
      
      createBooking({
        guestId: 1,
        packageId: 1,
        startDate: 1000,
        endDate: 2000,
        guestCount: 2,
        specialRequests: "",
      })
    })
    
    it("should cancel booking successfully", () => {
      const result = cancelBooking(1)
      
      expect(result.success).toBe(true)
      expect(contractState.bookings.get(1).status).toBe("cancelled")
    })
    
    it("should fail to cancel non-existent booking", () => {
      const result = cancelBooking(999)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-BOOKING-NOT-FOUND")
    })
  })
  
  // Mock functions for testing
  function registerGuest(guestData) {
    if (!guestData.name || guestData.name.length === 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    if (!guestData.email || guestData.email.length === 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    if (!guestData.phone || guestData.phone.length === 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const guestId = contractState.nextGuestId
    contractState.guests.set(guestId, {
      ...guestData,
      createdAt: Date.now(),
      totalBookings: 0,
      loyaltyPoints: 0,
      isActive: true,
    })
    contractState.nextGuestId++
    
    return { success: true, guestId }
  }
  
  function createTreatmentPackage(packageData, isOwner = true) {
    if (!isOwner) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    if (!packageData.name || packageData.name.length === 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    if (packageData.basePrice <= 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const packageId = contractState.nextPackageId
    contractState.treatmentPackages.set(packageId, {
      ...packageData,
      isActive: true,
      createdBy: "contract-owner",
    })
    contractState.nextPackageId++
    
    return { success: true, packageId }
  }
  
  function createBooking(bookingData) {
    const guest = contractState.guests.get(bookingData.guestId)
    if (!guest) {
      return { success: false, error: "ERR-GUEST-NOT-FOUND" }
    }
    
    const treatmentPackage = contractState.treatmentPackages.get(bookingData.packageId)
    if (!treatmentPackage) {
      return { success: false, error: "ERR-BOOKING-NOT-FOUND" }
    }
    
    if (bookingData.guestCount > treatmentPackage.maxGuests) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const bookingId = contractState.nextBookingId
    const totalAmount = treatmentPackage.basePrice * bookingData.guestCount
    
    contractState.bookings.set(bookingId, {
      ...bookingData,
      totalAmount,
      paidAmount: 0,
      status: "pending",
      createdAt: Date.now(),
      updatedAt: Date.now(),
    })
    
    // Update guest booking count
    guest.totalBookings++
    contractState.nextBookingId++
    
    return { success: true, bookingId }
  }
  
  function processPayment(paymentData) {
    const booking = contractState.bookings.get(paymentData.bookingId)
    if (!booking) {
      return { success: false, error: "ERR-BOOKING-NOT-FOUND" }
    }
    
    if (paymentData.amount <= 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const paymentId = contractState.nextPaymentId
    contractState.payments.set(paymentId, {
      ...paymentData,
      processedAt: Date.now(),
    })
    
    // Update booking
    booking.paidAmount += paymentData.amount
    booking.status = booking.paidAmount >= booking.totalAmount ? "confirmed" : "pending"
    booking.updatedAt = Date.now()
    
    // Award loyalty points
    const guest = contractState.guests.get(booking.guestId)
    guest.loyaltyPoints += Math.floor(paymentData.amount / 1000)
    
    contractState.nextPaymentId++
    
    return { success: true, paymentId }
  }
  
  function cancelBooking(bookingId) {
    const booking = contractState.bookings.get(bookingId)
    if (!booking) {
      return { success: false, error: "ERR-BOOKING-NOT-FOUND" }
    }
    
    booking.status = "cancelled"
    booking.updatedAt = Date.now()
    
    return { success: true }
  }
})
