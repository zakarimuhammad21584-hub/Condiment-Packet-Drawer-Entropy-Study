;; Packet to Usage Ratio Calculator
;; Divides collection size by times actually used (approaches infinity)
;;
;; This contract implements the mathematical principle that as condiment packet 
;; collections grow, the ratio of packets to actual usage approaches infinity.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-params (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-division-by-zero (err u205))

;; Maximum values for data integrity
(define-constant max-packet-count u1000000000)
(define-constant max-usage-count u1000000)

;; Ratio calculation precision multiplier
(define-constant precision-multiplier u1000000)

;; Data Variables
(define-data-var total-packets-global uint u0)
(define-data-var total-usage-events-global uint u0)
(define-data-var total-collections uint u0)
(define-data-var collection-counter uint u0)
(define-data-var usage-event-counter uint u0)

;; Data Maps

;; Store collection information for each user
(define-map packet-collections
  { collection-id: uint }
  {
    owner: principal,
    packet-type: (string-ascii 50),
    packet-count: uint,
    usage-count: uint,
    created-at: uint,
    last-updated: uint
  }
)

;; Track individual usage events
(define-map usage-events
  { event-id: uint }
  {
    collection-id: uint,
    user: principal,
    packet-type: (string-ascii 50),
    usage-date: uint,
    purpose: (string-ascii 100)
  }
)

;; User statistics
(define-map user-collection-stats
  { user: principal }
  {
    total-packets: uint,
    total-usage: uint,
    collection-count: uint,
    current-ratio: uint,
    last-activity: uint
  }
)

;; Packet type statistics
(define-map packet-type-ratios
  { packet-type: (string-ascii 50) }
  {
    total-packets: uint,
    total-usage: uint,
    average-ratio: uint,
    collection-count: uint
  }
)

;; Historical ratio snapshots
(define-map ratio-history
  { user: principal, timestamp: uint }
  {
    ratio-value: uint,
    packet-count: uint,
    usage-count: uint
  }
)

;; Private Functions

;; Calculate ratio with precision handling
(define-private (calculate-ratio (packets uint) (usage uint))
  (if (is-eq usage u0)
    precision-multiplier ;; Return maximum ratio when usage is zero
    (/ (* packets precision-multiplier) usage)
  )
)

;; Calculate accumulation rate
(define-private (calculate-accumulation-rate (packet-count uint) (time-period uint))
  (if (is-eq time-period u0)
    u0
    (/ (* packet-count u100) time-period)
  )
)

;; Update user statistics
(define-private (update-user-collection-stats 
  (user principal) 
  (packet-delta int) 
  (usage-delta int))
  (let (
    (current-stats (default-to 
      { total-packets: u0, total-usage: u0, collection-count: u0, current-ratio: u0, last-activity: u0 }
      (map-get? user-collection-stats { user: user })
    ))
    (new-packet-total (if (> packet-delta 0) 
      (+ (get total-packets current-stats) (to-uint packet-delta))
      (get total-packets current-stats)
    ))
    (new-usage-total (if (> usage-delta 0)
      (+ (get total-usage current-stats) (to-uint usage-delta))
      (get total-usage current-stats)
    ))
    (new-ratio (calculate-ratio new-packet-total new-usage-total))
  )
    (map-set user-collection-stats
      { user: user }
      {
        total-packets: new-packet-total,
        total-usage: new-usage-total,
        collection-count: (get collection-count current-stats),
        current-ratio: new-ratio,
        last-activity: stacks-block-height
      }
    )
    new-ratio
  )
)

;; Public Functions

;; Create a new packet collection
(define-public (create-collection (packet-type (string-ascii 50)) (initial-count uint))
  (let (
    (new-collection-id (+ (var-get collection-counter) u1))
  )
    (asserts! (> (len packet-type) u0) err-invalid-params)
    (asserts! (> initial-count u0) err-invalid-params)
    (asserts! (<= initial-count max-packet-count) err-invalid-params)
    
    (map-set packet-collections
      { collection-id: new-collection-id }
      {
        owner: tx-sender,
        packet-type: packet-type,
        packet-count: initial-count,
        usage-count: u0,
        created-at: stacks-block-height,
        last-updated: stacks-block-height
      }
    )
    
    ;; Update counters
    (var-set collection-counter new-collection-id)
    (var-set total-collections (+ (var-get total-collections) u1))
    (var-set total-packets-global (+ (var-get total-packets-global) initial-count))
    
    ;; Update user stats
    (let (
      (current-stats (default-to 
        { total-packets: u0, total-usage: u0, collection-count: u0, current-ratio: u0, last-activity: u0 }
        (map-get? user-collection-stats { user: tx-sender })
      ))
    )
      (map-set user-collection-stats
        { user: tx-sender }
        {
          total-packets: (+ (get total-packets current-stats) initial-count),
          total-usage: (get total-usage current-stats),
          collection-count: (+ (get collection-count current-stats) u1),
          current-ratio: (calculate-ratio (+ (get total-packets current-stats) initial-count) (get total-usage current-stats)),
          last-activity: stacks-block-height
        }
      )
    )
    
    (ok new-collection-id)
  )
)

;; Add packets to existing collection
(define-public (add-packets (collection-id uint) (packet-count uint))
  (let (
    (collection-data (unwrap! (map-get? packet-collections { collection-id: collection-id }) err-not-found))
    (new-packet-count (+ (get packet-count collection-data) packet-count))
  )
    (asserts! (is-eq (get owner collection-data) tx-sender) err-unauthorized)
    (asserts! (> packet-count u0) err-invalid-params)
    (asserts! (<= new-packet-count max-packet-count) err-invalid-params)
    
    (map-set packet-collections
      { collection-id: collection-id }
      (merge collection-data { 
        packet-count: new-packet-count,
        last-updated: stacks-block-height
      })
    )
    
    ;; Update global counter
    (var-set total-packets-global (+ (var-get total-packets-global) packet-count))
    
    ;; Update user stats
    (update-user-collection-stats tx-sender (to-int packet-count) 0)
    
    (ok new-packet-count)
  )
)

;; Record a usage event
(define-public (record-usage (collection-id uint) (purpose (string-ascii 100)))
  (let (
    (collection-data (unwrap! (map-get? packet-collections { collection-id: collection-id }) err-not-found))
    (new-event-id (+ (var-get usage-event-counter) u1))
    (new-usage-count (+ (get usage-count collection-data) u1))
  )
    (asserts! (is-eq (get owner collection-data) tx-sender) err-unauthorized)
    (asserts! (> (get packet-count collection-data) u0) err-invalid-params)
    (asserts! (> (len purpose) u0) err-invalid-params)
    
    ;; Record the usage event
    (map-set usage-events
      { event-id: new-event-id }
      {
        collection-id: collection-id,
        user: tx-sender,
        packet-type: (get packet-type collection-data),
        usage-date: stacks-block-height,
        purpose: purpose
      }
    )
    
    ;; Update collection
    (map-set packet-collections
      { collection-id: collection-id }
      (merge collection-data {
        usage-count: new-usage-count,
        last-updated: stacks-block-height
      })
    )
    
    ;; Update counters
    (var-set usage-event-counter new-event-id)
    (var-set total-usage-events-global (+ (var-get total-usage-events-global) u1))
    
    ;; Update user stats
    (update-user-collection-stats tx-sender 0 1)
    
    (ok new-event-id)
  )
)

;; Read-only Functions

;; Get collection information
(define-read-only (get-collection (collection-id uint))
  (ok (map-get? packet-collections { collection-id: collection-id }))
)

;; Get usage event details
(define-read-only (get-usage-event (event-id uint))
  (ok (map-get? usage-events { event-id: event-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-collection-stats { user: user }))
)

;; Calculate current ratio for a collection
(define-read-only (get-collection-ratio (collection-id uint))
  (match (map-get? packet-collections { collection-id: collection-id })
    collection-data (ok (calculate-ratio (get packet-count collection-data) (get usage-count collection-data)))
    err-not-found
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-packets: (var-get total-packets-global),
    total-usage: (var-get total-usage-events-global),
    total-collections: (var-get total-collections),
    global-ratio: (calculate-ratio (var-get total-packets-global) (var-get total-usage-events-global))
  })
)

;; Get packet type statistics
(define-read-only (get-packet-type-stats (packet-type (string-ascii 50)))
  (ok (map-get? packet-type-ratios { packet-type: packet-type }))
)

;; Calculate accumulation rate for a collection
(define-read-only (get-accumulation-rate (collection-id uint))
  (match (map-get? packet-collections { collection-id: collection-id })
    collection-data 
      (let (
        (time-period (- stacks-block-height (get created-at collection-data)))
      )
        (ok (calculate-accumulation-rate (get packet-count collection-data) time-period))
      )
    err-not-found
  )
)

;; Get total collections count
(define-read-only (get-total-collections)
  (ok (var-get total-collections))
)

;; Get collection counter
(define-read-only (get-collection-counter)
  (ok (var-get collection-counter))
)
