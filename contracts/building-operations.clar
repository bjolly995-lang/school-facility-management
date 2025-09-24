;; School Facility Management Contract
;; Manages building operations with maintenance scheduling, energy monitoring, safety compliance, and space utilization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-invalid-priority (err u104))

;; Data Variables
(define-data-var next-facility-id uint u1)
(define-data-var next-maintenance-id uint u1)
(define-data-var next-energy-reading-id uint u1)
(define-data-var next-safety-check-id uint u1)

;; Data Maps
(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    building-type: (string-ascii 50),
    capacity: uint,
    floor-area: uint,
    status: (string-ascii 20),
    manager: (string-ascii 100)
  }
)

(define-map maintenance-schedules
  { maintenance-id: uint }
  {
    facility-id: uint,
    task-description: (string-ascii 200),
    scheduled-date: uint,
    priority: (string-ascii 10),
    assigned-to: (string-ascii 100),
    status: (string-ascii 20),
    completion-date: (optional uint)
  }
)

(define-map energy-readings
  { reading-id: uint }
  {
    facility-id: uint,
    reading-date: uint,
    electricity-kwh: uint,
    water-gallons: uint,
    gas-therms: uint,
    cost-total: uint
  }
)

(define-map safety-compliance
  { safety-check-id: uint }
  {
    facility-id: uint,
    check-type: (string-ascii 50),
    inspector: (string-ascii 100),
    check-date: uint,
    compliance-status: (string-ascii 20),
    notes: (string-ascii 300),
    next-check-due: uint
  }
)

(define-map space-utilization
  { facility-id: uint, date: uint }
  {
    occupancy-count: uint,
    max-capacity: uint,
    utilization-rate: uint,
    event-type: (string-ascii 50),
    hours-used: uint
  }
)

;; Public Functions

;; Register a new facility
(define-public (register-facility (name (string-ascii 100)) (building-type (string-ascii 50)) (capacity uint) (floor-area uint) (manager (string-ascii 100)))
  (let
    (
      (facility-id (var-get next-facility-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? facilities {facility-id: facility-id})) err-already-exists)
    
    (map-set facilities
      {facility-id: facility-id}
      {
        name: name,
        building-type: building-type,
        capacity: capacity,
        floor-area: floor-area,
        status: "active",
        manager: manager
      }
    )
    
    (var-set next-facility-id (+ facility-id u1))
    (ok facility-id)
  )
)

;; Schedule maintenance task
(define-public (schedule-maintenance (facility-id uint) (task-description (string-ascii 200)) (scheduled-date uint) (priority (string-ascii 10)) (assigned-to (string-ascii 100)))
  (let
    (
      (maintenance-id (var-get next-maintenance-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? facilities {facility-id: facility-id})) err-not-found)
    
    (map-set maintenance-schedules
      {maintenance-id: maintenance-id}
      {
        facility-id: facility-id,
        task-description: task-description,
        scheduled-date: scheduled-date,
        priority: priority,
        assigned-to: assigned-to,
        status: "scheduled",
        completion-date: none
      }
    )
    
    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

;; Complete maintenance task
(define-public (complete-maintenance (maintenance-id uint))
  (let
    (
      (maintenance (unwrap! (map-get? maintenance-schedules {maintenance-id: maintenance-id}) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set maintenance-schedules
      {maintenance-id: maintenance-id}
      (merge maintenance {
        status: "completed",
        completion-date: (some stacks-block-height)
      })
    )
    
    (ok true)
  )
)

;; Record energy reading
(define-public (record-energy-reading (facility-id uint) (electricity-kwh uint) (water-gallons uint) (gas-therms uint) (cost-total uint))
  (let
    (
      (reading-id (var-get next-energy-reading-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? facilities {facility-id: facility-id})) err-not-found)
    
    (map-set energy-readings
      {reading-id: reading-id}
      {
        facility-id: facility-id,
        reading-date: stacks-block-height,
        electricity-kwh: electricity-kwh,
        water-gallons: water-gallons,
        gas-therms: gas-therms,
        cost-total: cost-total
      }
    )
    
    (var-set next-energy-reading-id (+ reading-id u1))
    (ok reading-id)
  )
)

;; Record safety compliance check
(define-public (record-safety-check (facility-id uint) (check-type (string-ascii 50)) (inspector (string-ascii 100)) (compliance-status (string-ascii 20)) (notes (string-ascii 300)) (next-check-due uint))
  (let
    (
      (safety-check-id (var-get next-safety-check-id))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? facilities {facility-id: facility-id})) err-not-found)
    
    (map-set safety-compliance
      {safety-check-id: safety-check-id}
      {
        facility-id: facility-id,
        check-type: check-type,
        inspector: inspector,
        check-date: stacks-block-height,
        compliance-status: compliance-status,
        notes: notes,
        next-check-due: next-check-due
      }
    )
    
    (var-set next-safety-check-id (+ safety-check-id u1))
    (ok safety-check-id)
  )
)

;; Record space utilization
(define-public (record-space-utilization (facility-id uint) (date uint) (occupancy-count uint) (event-type (string-ascii 50)) (hours-used uint))
  (let
    (
      (facility (unwrap! (map-get? facilities {facility-id: facility-id}) err-not-found))
      (max-capacity (get capacity facility))
      (utilization-rate (if (> max-capacity u0) (/ (* occupancy-count u100) max-capacity) u0))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set space-utilization
      {facility-id: facility-id, date: date}
      {
        occupancy-count: occupancy-count,
        max-capacity: max-capacity,
        utilization-rate: utilization-rate,
        event-type: event-type,
        hours-used: hours-used
      }
    )
    
    (ok true)
  )
)

;; Update facility status
(define-public (update-facility-status (facility-id uint) (new-status (string-ascii 20)))
  (let
    (
      (facility (unwrap! (map-get? facilities {facility-id: facility-id}) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set facilities
      {facility-id: facility-id}
      (merge facility {status: new-status})
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get facility information
(define-read-only (get-facility (facility-id uint))
  (map-get? facilities {facility-id: facility-id})
)

;; Get maintenance schedule
(define-read-only (get-maintenance-schedule (maintenance-id uint))
  (map-get? maintenance-schedules {maintenance-id: maintenance-id})
)

;; Get energy reading
(define-read-only (get-energy-reading (reading-id uint))
  (map-get? energy-readings {reading-id: reading-id})
)

;; Get safety compliance check
(define-read-only (get-safety-check (safety-check-id uint))
  (map-get? safety-compliance {safety-check-id: safety-check-id})
)

;; Get space utilization
(define-read-only (get-space-utilization (facility-id uint) (date uint))
  (map-get? space-utilization {facility-id: facility-id, date: date})
)

;; Get next available IDs
(define-read-only (get-next-facility-id)
  (var-get next-facility-id)
)

(define-read-only (get-next-maintenance-id)
  (var-get next-maintenance-id)
)

(define-read-only (get-next-energy-reading-id)
  (var-get next-energy-reading-id)
)

(define-read-only (get-next-safety-check-id)
  (var-get next-safety-check-id)
)


;; title: building-operations
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

