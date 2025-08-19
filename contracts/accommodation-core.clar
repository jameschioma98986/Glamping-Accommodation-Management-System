;; Glamping Accommodation Core Contract
;; Manages accommodation units, properties, pricing, and availability

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ACCOMMODATION-NOT-FOUND (err u101))
(define-constant ERR-ACCOMMODATION-EXISTS (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INVALID-PRICE (err u104))
(define-constant ERR-INVALID-CAPACITY (err u105))
(define-constant ERR-INVALID-DATE (err u106))

;; Data Variables
(define-data-var next-accommodation-id uint u1)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map accommodations
  { accommodation-id: uint }
  {
    name: (string-ascii 100),
    accommodation-type: (string-ascii 50),
    capacity: uint,
    base-price: uint,
    amenities: (list 20 (string-ascii 50)),
    owner: principal,
    operator: (optional principal),
    active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map accommodation-availability
  { accommodation-id: uint, date: uint }
  {
    available: bool,
    price-override: (optional uint),
    minimum-stay: uint,
    notes: (optional (string-ascii 200))
  }
)

(define-map accommodation-operators
  { accommodation-id: uint, operator: principal }
  { authorized: bool, permissions: (list 10 (string-ascii 30)) }
)

(define-map accommodation-stats
  { accommodation-id: uint }
  {
    total-bookings: uint,
    total-revenue: uint,
    average-rating: uint,
    last-booked: (optional uint)
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-accommodation-owner (accommodation-id uint))
  (match (map-get? accommodations { accommodation-id: accommodation-id })
    accommodation (is-eq tx-sender (get owner accommodation))
    false
  )
)

(define-private (is-authorized-operator (accommodation-id uint))
  (match (map-get? accommodations { accommodation-id: accommodation-id })
    accommodation
      (or
        (is-eq tx-sender (get owner accommodation))
        (match (get operator accommodation)
          operator (is-eq tx-sender operator)
          false
        )
      )
    false
  )
)

(define-private (has-operator-permission (accommodation-id uint) (permission (string-ascii 30)))
  (match (map-get? accommodation-operators { accommodation-id: accommodation-id, operator: tx-sender })
    operator-data
      (and
        (get authorized operator-data)
        (is-some (index-of (get permissions operator-data) permission))
      )
    false
  )
)

;; Validation Functions
(define-private (is-valid-accommodation-type (accommodation-type (string-ascii 50)))
  (or
    (is-eq accommodation-type "tent")
    (is-eq accommodation-type "cabin")
    (is-eq accommodation-type "rv")
    (is-eq accommodation-type "treehouse")
    (is-eq accommodation-type "yurt")
    (is-eq accommodation-type "dome")
    (is-eq accommodation-type "container")
    (is-eq accommodation-type "other")
  )
)

(define-private (is-valid-capacity (capacity uint))
  (and (> capacity u0) (<= capacity u20))
)

(define-private (is-valid-price (price uint))
  (and (> price u0) (<= price u100000))
)

(define-private (is-valid-date (date uint))
  (> date block-height)
)

;; Core Functions

;; Register a new accommodation
(define-public (register-accommodation
  (name (string-ascii 100))
  (accommodation-type (string-ascii 50))
  (capacity uint)
  (base-price uint)
  (amenities (list 20 (string-ascii 50)))
)
  (let
    (
      (accommodation-id (var-get next-accommodation-id))
      (current-time block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-accommodation-type accommodation-type) ERR-INVALID-INPUT)
    (asserts! (is-valid-capacity capacity) ERR-INVALID-CAPACITY)
    (asserts! (is-valid-price base-price) ERR-INVALID-PRICE)

    (map-set accommodations
      { accommodation-id: accommodation-id }
      {
        name: name,
        accommodation-type: accommodation-type,
        capacity: capacity,
        base-price: base-price,
        amenities: amenities,
        owner: tx-sender,
        operator: none,
        active: true,
        created-at: current-time,
        updated-at: current-time
      }
    )

    (map-set accommodation-stats
      { accommodation-id: accommodation-id }
      {
        total-bookings: u0,
        total-revenue: u0,
        average-rating: u0,
        last-booked: none
      }
    )

    (var-set next-accommodation-id (+ accommodation-id u1))
    (ok accommodation-id)
  )
)

;; Update accommodation details
(define-public (update-accommodation
  (accommodation-id uint)
  (name (string-ascii 100))
  (capacity uint)
  (base-price uint)
  (amenities (list 20 (string-ascii 50)))
)
  (let
    (
      (accommodation (unwrap! (map-get? accommodations { accommodation-id: accommodation-id }) ERR-ACCOMMODATION-NOT-FOUND))
      (current-time block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-operator accommodation-id) ERR-NOT-AUTHORIZED)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-valid-capacity capacity) ERR-INVALID-CAPACITY)
    (asserts! (is-valid-price base-price) ERR-INVALID-PRICE)

    (map-set accommodations
      { accommodation-id: accommodation-id }
      (merge accommodation {
        name: name,
        capacity: capacity,
        base-price: base-price,
        amenities: amenities,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Set accommodation operator
(define-public (set-accommodation-operator
  (accommodation-id uint)
  (operator (optional principal))
)
  (let
    (
      (accommodation (unwrap! (map-get? accommodations { accommodation-id: accommodation-id }) ERR-ACCOMMODATION-NOT-FOUND))
      (current-time block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-accommodation-owner accommodation-id) ERR-NOT-AUTHORIZED)

    (map-set accommodations
      { accommodation-id: accommodation-id }
      (merge accommodation {
        operator: operator,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Authorize operator with specific permissions
(define-public (authorize-operator
  (accommodation-id uint)
  (operator principal)
  (permissions (list 10 (string-ascii 30)))
)
  (begin
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-accommodation-owner accommodation-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? accommodations { accommodation-id: accommodation-id })) ERR-ACCOMMODATION-NOT-FOUND)

    (map-set accommodation-operators
      { accommodation-id: accommodation-id, operator: operator }
      { authorized: true, permissions: permissions }
    )
    (ok true)
  )
)

;; Set accommodation availability for specific date
(define-public (set-availability
  (accommodation-id uint)
  (date uint)
  (available bool)
  (price-override (optional uint))
  (minimum-stay uint)
  (notes (optional (string-ascii 200)))
)
  (begin
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-operator accommodation-id) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? accommodations { accommodation-id: accommodation-id })) ERR-ACCOMMODATION-NOT-FOUND)
    (asserts! (is-valid-date date) ERR-INVALID-DATE)
    (asserts! (> minimum-stay u0) ERR-INVALID-INPUT)

    (match price-override
      override-price (asserts! (is-valid-price override-price) ERR-INVALID-PRICE)
      true
    )

    (map-set accommodation-availability
      { accommodation-id: accommodation-id, date: date }
      {
        available: available,
        price-override: price-override,
        minimum-stay: minimum-stay,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Toggle accommodation active status
(define-public (toggle-accommodation-status (accommodation-id uint))
  (let
    (
      (accommodation (unwrap! (map-get? accommodations { accommodation-id: accommodation-id }) ERR-ACCOMMODATION-NOT-FOUND))
      (current-time block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-accommodation-owner accommodation-id) ERR-NOT-AUTHORIZED)

    (map-set accommodations
      { accommodation-id: accommodation-id }
      (merge accommodation {
        active: (not (get active accommodation)),
        updated-at: current-time
      })
    )
    (ok (not (get active accommodation)))
  )
)

;; Update accommodation statistics (called by booking contract)
(define-public (update-accommodation-stats
  (accommodation-id uint)
  (booking-revenue uint)
  (booking-date uint)
  (rating uint)
)
  (let
    (
      (current-stats (default-to
        { total-bookings: u0, total-revenue: u0, average-rating: u0, last-booked: none }
        (map-get? accommodation-stats { accommodation-id: accommodation-id })
      ))
      (new-total-bookings (+ (get total-bookings current-stats) u1))
      (new-total-revenue (+ (get total-revenue current-stats) booking-revenue))
      (current-rating (get average-rating current-stats))
      (new-average-rating
        (if (is-eq current-rating u0)
          rating
          (/ (+ (* current-rating (get total-bookings current-stats)) rating) new-total-bookings)
        )
      )
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? accommodations { accommodation-id: accommodation-id })) ERR-ACCOMMODATION-NOT-FOUND)
    (asserts! (<= rating u5) ERR-INVALID-INPUT)

    (map-set accommodation-stats
      { accommodation-id: accommodation-id }
      {
        total-bookings: new-total-bookings,
        total-revenue: new-total-revenue,
        average-rating: new-average-rating,
        last-booked: (some booking-date)
      }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get accommodation details
(define-read-only (get-accommodation (accommodation-id uint))
  (map-get? accommodations { accommodation-id: accommodation-id })
)

;; Get accommodation availability for specific date
(define-read-only (get-availability (accommodation-id uint) (date uint))
  (map-get? accommodation-availability { accommodation-id: accommodation-id, date: date })
)

;; Get accommodation statistics
(define-read-only (get-accommodation-stats (accommodation-id uint))
  (map-get? accommodation-stats { accommodation-id: accommodation-id })
)

;; Get effective price for accommodation on specific date
(define-read-only (get-effective-price (accommodation-id uint) (date uint))
  (match (map-get? accommodations { accommodation-id: accommodation-id })
    accommodation
      (match (map-get? accommodation-availability { accommodation-id: accommodation-id, date: date })
        availability
          (match (get price-override availability)
            override-price (ok override-price)
            (ok (get base-price accommodation))
          )
        (ok (get base-price accommodation))
      )
    ERR-ACCOMMODATION-NOT-FOUND
  )
)

;; Check if accommodation is available for booking
(define-read-only (is-accommodation-available (accommodation-id uint) (date uint))
  (match (map-get? accommodations { accommodation-id: accommodation-id })
    accommodation
      (if (get active accommodation)
        (match (map-get? accommodation-availability { accommodation-id: accommodation-id, date: date })
          availability (ok (get available availability))
          (ok true) ;; Default to available if no specific availability set
        )
        (ok false)
      )
    ERR-ACCOMMODATION-NOT-FOUND
  )
)

;; Get operator permissions
(define-read-only (get-operator-permissions (accommodation-id uint) (operator principal))
  (map-get? accommodation-operators { accommodation-id: accommodation-id, operator: operator })
)

;; Get next accommodation ID
(define-read-only (get-next-accommodation-id)
  (var-get next-accommodation-id)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Admin Functions

;; Pause/unpause contract (emergency use)
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Emergency accommodation deactivation
(define-public (emergency-deactivate-accommodation (accommodation-id uint))
  (let
    (
      (accommodation (unwrap! (map-get? accommodations { accommodation-id: accommodation-id }) ERR-ACCOMMODATION-NOT-FOUND))
      (current-time block-height)
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)

    (map-set accommodations
      { accommodation-id: accommodation-id }
      (merge accommodation {
        active: false,
        updated-at: current-time
      })
    )
    (ok true)
  )
)
