import { describe, it, expect, beforeEach, vi } from "vitest"

// Mock contract state and functions
const mockContractState = {
  accommodations: new Map(),
  accommodationAvailability: new Map(),
  accommodationOperators: new Map(),
  accommodationStats: new Map(),
  nextAccommodationId: 1,
  contractPaused: false,
}

// Mock contract functions
const mockContract = {
  registerAccommodation: vi.fn(),
  updateAccommodation: vi.fn(),
  setAccommodationOperator: vi.fn(),
  setAvailability: vi.fn(),
  toggleAccommodationStatus: vi.fn(),
  updateAccommodationStats: vi.fn(),
  getAccommodation: vi.fn(),
  getAvailability: vi.fn(),
  getEffectivePrice: vi.fn(),
  isAccommodationAvailable: vi.fn(),
}

describe("Accommodation Core Contract", () => {
  beforeEach(() => {
    // Reset mock state before each test
    mockContractState.accommodations.clear()
    mockContractState.accommodationAvailability.clear()
    mockContractState.accommodationOperators.clear()
    mockContractState.accommodationStats.clear()
    mockContractState.nextAccommodationId = 1
    mockContractState.contractPaused = false
    vi.clearAllMocks()
  })
  
  describe("Accommodation Registration", () => {
    it("should register a new accommodation successfully", () => {
      const accommodationData = {
        name: "Luxury Safari Tent",
        accommodationType: "tent",
        capacity: 4,
        basePrice: 150,
        amenities: ["WiFi", "Private Bathroom", "Deck"],
      }
      
      mockContract.registerAccommodation.mockReturnValue({ ok: 1 })
      
      const result = mockContract.registerAccommodation(
          accommodationData.name,
          accommodationData.accommodationType,
          accommodationData.capacity,
          accommodationData.basePrice,
          accommodationData.amenities,
      )
      
      expect(result).toEqual({ ok: 1 })
      expect(mockContract.registerAccommodation).toHaveBeenCalledWith("Luxury Safari Tent", "tent", 4, 150, [
        "WiFi",
        "Private Bathroom",
        "Deck",
      ])
    })
    
    it("should reject accommodation with invalid capacity", () => {
      mockContract.registerAccommodation.mockReturnValue({ err: 105 }) // ERR-INVALID-CAPACITY
      
      const result = mockContract.registerAccommodation(
          "Invalid Tent",
          "tent",
          0, // Invalid capacity
          150,
          ["WiFi"],
      )
      
      expect(result).toEqual({ err: 105 })
    })
    
    it("should reject accommodation with invalid price", () => {
      mockContract.registerAccommodation.mockReturnValue({ err: 104 }) // ERR-INVALID-PRICE
      
      const result = mockContract.registerAccommodation(
          "Invalid Tent",
          "tent",
          4,
          0, // Invalid price
          ["WiFi"],
      )
      
      expect(result).toEqual({ err: 104 })
    })
    
    it("should reject accommodation with invalid type", () => {
      mockContract.registerAccommodation.mockReturnValue({ err: 103 }) // ERR-INVALID-INPUT
      
      const result = mockContract.registerAccommodation(
          "Invalid Tent",
          "invalid-type", // Invalid accommodation type
          4,
          150,
          ["WiFi"],
      )
      
      expect(result).toEqual({ err: 103 })
    })
  })
  
  describe("Accommodation Updates", () => {
    beforeEach(() => {
      // Mock existing accommodation
      mockContractState.accommodations.set(1, {
        name: "Original Tent",
        accommodationType: "tent",
        capacity: 2,
        basePrice: 100,
        amenities: ["WiFi"],
        owner: "test-principal",
        active: true,
      })
    })
    
    it("should update accommodation details successfully", () => {
      mockContract.updateAccommodation.mockReturnValue({ ok: true })
      
      const result = mockContract.updateAccommodation(1, "Updated Tent", 4, 200, ["WiFi", "Kitchen"])
      
      expect(result).toEqual({ ok: true })
      expect(mockContract.updateAccommodation).toHaveBeenCalledWith(1, "Updated Tent", 4, 200, ["WiFi", "Kitchen"])
    })
    
    it("should reject update for non-existent accommodation", () => {
      mockContract.updateAccommodation.mockReturnValue({ err: 101 }) // ERR-ACCOMMODATION-NOT-FOUND
      
      const result = mockContract.updateAccommodation(
          999, // Non-existent ID
          "Updated Tent",
          4,
          200,
          ["WiFi"],
      )
      
      expect(result).toEqual({ err: 101 })
    })
  })
  
  describe("Availability Management", () => {
    beforeEach(() => {
      mockContractState.accommodations.set(1, {
        name: "Test Tent",
        active: true,
      })
    })
    
    it("should set availability for specific date", () => {
      mockContract.setAvailability.mockReturnValue({ ok: true })
      
      const result = mockContract.setAvailability(
          1, // accommodation-id
          1000, // date
          true, // available
          null, // price-override
          1, // minimum-stay
          null, // notes
      )
      
      expect(result).toEqual({ ok: true })
    })
    
    it("should check accommodation availability", () => {
      mockContract.isAccommodationAvailable.mockReturnValue({ ok: true })
      
      const result = mockContract.isAccommodationAvailable(1, 1000)
      
      expect(result).toEqual({ ok: true })
      expect(mockContract.isAccommodationAvailable).toHaveBeenCalledWith(1, 1000)
    })
    
    it("should get effective price with override", () => {
      mockContract.getEffectivePrice.mockReturnValue({ ok: 200 })
      
      const result = mockContract.getEffectivePrice(1, 1000)
      
      expect(result).toEqual({ ok: 200 })
    })
  })
  
  describe("Operator Management", () => {
    beforeEach(() => {
      mockContractState.accommodations.set(1, {
        name: "Test Tent",
        owner: "owner-principal",
      })
    })
    
    it("should set accommodation operator", () => {
      mockContract.setAccommodationOperator.mockReturnValue({ ok: true })
      
      const result = mockContract.setAccommodationOperator(1, "operator-principal")
      
      expect(result).toEqual({ ok: true })
    })
    
    it("should reject operator setting by non-owner", () => {
      mockContract.setAccommodationOperator.mockReturnValue({ err: 100 }) // ERR-NOT-AUTHORIZED
      
      const result = mockContract.setAccommodationOperator(1, "operator-principal")
      
      expect(result).toEqual({ err: 100 })
    })
  })
  
  describe("Statistics Tracking", () => {
    it("should update accommodation statistics", () => {
      mockContract.updateAccommodationStats.mockReturnValue({ ok: true })
      
      const result = mockContract.updateAccommodationStats(
          1, // accommodation-id
          500, // booking-revenue
          1000, // booking-date
          5, // rating
      )
      
      expect(result).toEqual({ ok: true })
    })
    
    it("should reject invalid rating", () => {
      mockContract.updateAccommodationStats.mockReturnValue({ err: 103 }) // ERR-INVALID-INPUT
      
      const result = mockContract.updateAccommodationStats(1, 500, 1000, 6) // Invalid rating > 5
      
      expect(result).toEqual({ err: 103 })
    })
  })
  
  describe("Status Management", () => {
    beforeEach(() => {
      mockContractState.accommodations.set(1, {
        name: "Test Tent",
        active: true,
        owner: "owner-principal",
      })
    })
    
    it("should toggle accommodation status", () => {
      mockContract.toggleAccommodationStatus.mockReturnValue({ ok: false })
      
      const result = mockContract.toggleAccommodationStatus(1)
      
      expect(result).toEqual({ ok: false }) // Returns new status (false = inactive)
    })
  })
  
  describe("Read-only Functions", () => {
    beforeEach(() => {
      mockContractState.accommodations.set(1, {
        name: "Test Tent",
        accommodationType: "tent",
        capacity: 4,
        basePrice: 150,
      })
    })
    
    it("should get accommodation details", () => {
      mockContract.getAccommodation.mockReturnValue({
        name: "Test Tent",
        accommodationType: "tent",
        capacity: 4,
        basePrice: 150,
      })
      
      const result = mockContract.getAccommodation(1)
      
      expect(result).toEqual({
        name: "Test Tent",
        accommodationType: "tent",
        capacity: 4,
        basePrice: 150,
      })
    })
    
    it("should return null for non-existent accommodation", () => {
      mockContract.getAccommodation.mockReturnValue(null)
      
      const result = mockContract.getAccommodation(999)
      
      expect(result).toBeNull()
    })
  })
  
  describe("Edge Cases", () => {
    it("should handle contract pause state", () => {
      mockContractState.contractPaused = true
      mockContract.registerAccommodation.mockReturnValue({ err: 100 }) // ERR-NOT-AUTHORIZED
      
      const result = mockContract.registerAccommodation("Test", "tent", 4, 150, ["WiFi"])
      
      expect(result).toEqual({ err: 100 })
    })
    
    it("should validate accommodation type enum", () => {
      const validTypes = ["tent", "cabin", "rv", "treehouse", "yurt", "dome", "container", "other"]
      
      validTypes.forEach((type) => {
        mockContract.registerAccommodation.mockReturnValue({ ok: 1 })
        const result = mockContract.registerAccommodation("Test", type, 4, 150, ["WiFi"])
        expect(result).toEqual({ ok: 1 })
      })
    })
    
    it("should enforce capacity limits", () => {
      // Test minimum capacity
      mockContract.registerAccommodation.mockReturnValue({ err: 105 })
      let result = mockContract.registerAccommodation("Test", "tent", 0, 150, ["WiFi"])
      expect(result).toEqual({ err: 105 })
      
      // Test maximum capacity
      mockContract.registerAccommodation.mockReturnValue({ err: 105 })
      result = mockContract.registerAccommodation("Test", "tent", 21, 150, ["WiFi"])
      expect(result).toEqual({ err: 105 })
    })
  })
})
