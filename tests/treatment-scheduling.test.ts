import { describe, it, expect, beforeEach } from "vitest"

describe("Treatment Scheduling Contract", () => {
  let contractState = {
    treatmentServices: new Map(),
    staffMembers: new Map(),
    resources: new Map(),
    treatmentSchedules: new Map(),
    staffDailySchedules: new Map(),
    resourceBookings: new Map(),
    nextServiceId: 1,
    nextStaffId: 1,
    nextScheduleId: 1,
    nextResourceId: 1,
  }
  
  beforeEach(() => {
    contractState = {
      treatmentServices: new Map(),
      staffMembers: new Map(),
      resources: new Map(),
      treatmentSchedules: new Map(),
      staffDailySchedules: new Map(),
      resourceBookings: new Map(),
      nextServiceId: 1,
      nextStaffId: 1,
      nextScheduleId: 1,
      nextResourceId: 1,
    }
  })
  
  describe("Treatment Service Management", () => {
    it("should create treatment service successfully", () => {
      const serviceData = {
        name: "Swedish Massage",
        description: "Relaxing full body massage",
        durationMinutes: 60,
        basePrice: 8000,
        requiredCertification: "massage-therapy",
        maxConcurrent: 1,
        requiresEquipment: true,
        equipmentType: "massage-table",
        category: "massage",
      }
      
      const result = createTreatmentService(serviceData)
      
      expect(result.success).toBe(true)
      expect(result.serviceId).toBe(1)
      expect(contractState.treatmentServices.has(1)).toBe(true)
      expect(contractState.treatmentServices.get(1).name).toBe("Swedish Massage")
      expect(contractState.treatmentServices.get(1).isActive).toBe(true)
    })
    
    it("should fail with invalid input", () => {
      const invalidServiceData = {
        name: "",
        description: "Relaxing massage",
        durationMinutes: 60,
        basePrice: 8000,
        requiredCertification: "massage-therapy",
        maxConcurrent: 1,
        requiresEquipment: true,
        equipmentType: "massage-table",
        category: "massage",
      }
      
      const result = createTreatmentService(invalidServiceData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Staff Management", () => {
    it("should register staff member successfully", () => {
      const staffData = {
        name: "Alice Johnson",
        email: "alice@spa.com",
        phone: "+1234567890",
        certifications: "massage-therapy,aromatherapy",
        specializations: "deep-tissue,swedish",
        hourlyRate: 5000,
        availabilityStart: 480, // 8 AM in minutes
        availabilityEnd: 1020, // 5 PM in minutes
        maxDailyHours: 8,
      }
      
      const result = registerStaffMember(staffData)
      
      expect(result.success).toBe(true)
      expect(result.staffId).toBe(1)
      expect(contractState.staffMembers.has(1)).toBe(true)
      expect(contractState.staffMembers.get(1).name).toBe("Alice Johnson")
      expect(contractState.staffMembers.get(1).isActive).toBe(true)
    })
    
    it("should fail with invalid availability times", () => {
      const invalidStaffData = {
        name: "Alice Johnson",
        email: "alice@spa.com",
        phone: "+1234567890",
        certifications: "massage-therapy",
        specializations: "deep-tissue",
        hourlyRate: 5000,
        availabilityStart: 1020, // 5 PM
        availabilityEnd: 480, // 8 AM (invalid - end before start)
        maxDailyHours: 8,
      }
      
      const result = registerStaffMember(invalidStaffData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Resource Management", () => {
    it("should add resource successfully", () => {
      const resourceData = {
        name: "Massage Table 1",
        type: "massage-table",
        location: "Room A",
        capacity: 1,
      }
      
      const result = addResource(resourceData)
      
      expect(result.success).toBe(true)
      expect(result.resourceId).toBe(1)
      expect(contractState.resources.has(1)).toBe(true)
      expect(contractState.resources.get(1).isAvailable).toBe(true)
    })
  })
  
  describe("Treatment Scheduling", () => {
    beforeEach(() => {
      // Setup service, staff, and resource for scheduling tests
      createTreatmentService({
        name: "Swedish Massage",
        description: "Relaxing massage",
        durationMinutes: 60,
        basePrice: 8000,
        requiredCertification: "massage-therapy",
        maxConcurrent: 1,
        requiresEquipment: true,
        equipmentType: "massage-table",
        category: "massage",
      })
      
      registerStaffMember({
        name: "Alice Johnson",
        email: "alice@spa.com",
        phone: "+1234567890",
        certifications: "massage-therapy",
        specializations: "swedish",
        hourlyRate: 5000,
        availabilityStart: 480,
        availabilityEnd: 1020,
        maxDailyHours: 8,
      })
      
      addResource({
        name: "Massage Table 1",
        type: "massage-table",
        location: "Room A",
        capacity: 1,
      })
    })
    
    it("should schedule treatment successfully", () => {
      const scheduleData = {
        bookingId: 1,
        serviceId: 1,
        staffId: 1,
        resourceId: 1,
        guestId: 1,
        scheduledDate: 1000,
        startTime: 600, // 10 AM
        guestCount: 1,
        specialNotes: "First time client",
      }
      
      const result = scheduleTreatment(scheduleData)
      
      expect(result.success).toBe(true)
      expect(result.scheduleId).toBe(1)
      expect(contractState.treatmentSchedules.has(1)).toBe(true)
      expect(contractState.treatmentSchedules.get(1).status).toBe("scheduled")
    })
    
    it("should fail with staff unavailable", () => {
      const scheduleData = {
        bookingId: 1,
        serviceId: 1,
        staffId: 1,
        resourceId: 1,
        guestId: 1,
        scheduledDate: 1000,
        startTime: 300, // 5 AM - outside availability
        guestCount: 1,
        specialNotes: "",
      }
      
      const result = scheduleTreatment(scheduleData)
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-STAFF-UNAVAILABLE")
    })
  })
  
  describe("Rescheduling", () => {
    beforeEach(() => {
      // Setup complete schedule for rescheduling tests
      createTreatmentService({
        name: "Swedish Massage",
        description: "Relaxing massage",
        durationMinutes: 60,
        basePrice: 8000,
        requiredCertification: "massage-therapy",
        maxConcurrent: 1,
        requiresEquipment: true,
        equipmentType: "massage-table",
        category: "massage",
      })
      
      registerStaffMember({
        name: "Alice Johnson",
        email: "alice@spa.com",
        phone: "+1234567890",
        certifications: "massage-therapy",
        specializations: "swedish",
        hourlyRate: 5000,
        availabilityStart: 480,
        availabilityEnd: 1020,
        maxDailyHours: 8,
      })
      
      addResource({
        name: "Massage Table 1",
        type: "massage-table",
        location: "Room A",
        capacity: 1,
      })
      
      scheduleTreatment({
        bookingId: 1,
        serviceId: 1,
        staffId: 1,
        resourceId: 1,
        guestId: 1,
        scheduledDate: 1000,
        startTime: 600,
        guestCount: 1,
        specialNotes: "",
      })
    })
    
    it("should reschedule treatment successfully", () => {
      const result = rescheduleTreatment(1, 1001, 660) // New date and time
      
      expect(result.success).toBe(true)
      expect(contractState.treatmentSchedules.get(1).scheduledDate).toBe(1001)
      expect(contractState.treatmentSchedules.get(1).startTime).toBe(660)
    })
    
    it("should cancel scheduled treatment successfully", () => {
      const result = cancelScheduledTreatment(1)
      
      expect(result.success).toBe(true)
      expect(contractState.treatmentSchedules.get(1).status).toBe("cancelled")
    })
  })
  
  // Mock functions for testing
  function createTreatmentService(serviceData, isOwner = true) {
    if (!isOwner) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    if (!serviceData.name || serviceData.name.length === 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    if (serviceData.durationMinutes <= 0) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const serviceId = contractState.nextServiceId
    contractState.treatmentServices.set(serviceId, {
      ...serviceData,
      isActive: true,
      createdBy: "contract-owner",
      createdAt: Date.now(),
    })
    contractState.nextServiceId++
    
    return { success: true, serviceId }
  }
  
  function registerStaffMember(staffData, isOwner = true) {
    if (!isOwner) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    if (staffData.availabilityStart >= staffData.availabilityEnd) {
      return { success: false, error: "ERR-INVALID-INPUT" }
    }
    
    const staffId = contractState.nextStaffId
    contractState.staffMembers.set(staffId, {
      ...staffData,
      isActive: true,
      hireDate: Date.now(),
      createdBy: "contract-owner",
    })
    contractState.nextStaffId++
    
    return { success: true, staffId }
  }
  
  function addResource(resourceData, isOwner = true) {
    if (!isOwner) {
      return { success: false, error: "ERR-NOT-AUTHORIZED" }
    }
    
    const resourceId = contractState.nextResourceId
    contractState.resources.set(resourceId, {
      ...resourceData,
      maintenanceSchedule: 0,
      isAvailable: true,
      createdAt: Date.now(),
    })
    contractState.nextResourceId++
    
    return { success: true, resourceId }
  }
  
  function scheduleTreatment(scheduleData) {
    const service = contractState.treatmentServices.get(scheduleData.serviceId)
    const staff = contractState.staffMembers.get(scheduleData.staffId)
    
    if (!service) {
      return { success: false, error: "ERR-SERVICE-NOT-FOUND" }
    }
    if (!staff) {
      return { success: false, error: "ERR-STAFF-NOT-FOUND" }
    }
    
    // Check staff availability
    if (scheduleData.startTime < staff.availabilityStart || scheduleData.startTime > staff.availabilityEnd) {
      return { success: false, error: "ERR-STAFF-UNAVAILABLE" }
    }
    
    const scheduleId = contractState.nextScheduleId
    contractState.treatmentSchedules.set(scheduleId, {
      ...scheduleData,
      endTime: scheduleData.startTime + service.durationMinutes,
      status: "scheduled",
      createdAt: Date.now(),
      updatedAt: Date.now(),
    })
    contractState.nextScheduleId++
    
    return { success: true, scheduleId }
  }
  
  function rescheduleTreatment(scheduleId, newDate, newStartTime) {
    const schedule = contractState.treatmentSchedules.get(scheduleId)
    if (!schedule) {
      return { success: false, error: "ERR-SCHEDULE-NOT-FOUND" }
    }
    
    const service = contractState.treatmentServices.get(schedule.serviceId)
    schedule.scheduledDate = newDate
    schedule.startTime = newStartTime
    schedule.endTime = newStartTime + service.durationMinutes
    schedule.updatedAt = Date.now()
    
    return { success: true }
  }
  
  function cancelScheduledTreatment(scheduleId) {
    const schedule = contractState.treatmentSchedules.get(scheduleId)
    if (!schedule) {
      return { success: false, error: "ERR-SCHEDULE-NOT-FOUND" }
    }
    
    schedule.status = "cancelled"
    schedule.updatedAt = Date.now()
    
    return { success: true }
  }
})
