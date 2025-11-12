;; Expiration Date Optimism Bias
;; Tracks faith that '2018' soy sauce is 'probably fine'
;; 
;; This contract analyzes the cognitive bias that leads individuals to maintain 
;; optimistic beliefs about the safety and quality of condiment packets well past 
;; their expiration dates.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Minimum optimism score (0-100 scale)
(define-constant min-optimism-score u0)
(define-constant max-optimism-score u100)

;; Maximum years past expiration considered
(define-constant max-years-expired u50)

;; Data Variables
(define-data-var total-packets uint u0)
(define-data-var total-assessments uint u0)
(define-data-var average-optimism uint u50)
(define-data-var packet-counter uint u0)

;; Data Maps

;; Store packet information
(define-map packets
  { packet-id: uint }
  {
    packet-type: (string-ascii 50),
    expiration-date: uint,
    discovery-date: uint,
    years-expired: uint,
    owner: principal,
    created-at: uint
  }
)

;; Store optimism assessments for each packet
(define-map optimism-assessments
  { packet-id: uint, assessor: principal }
  {
    optimism-score: uint,
    confidence-level: uint,
    probably-fine: bool,
    would-consume: bool,
    assessment-date: uint,
    reasoning: (string-ascii 200)
  }
)

;; Track user statistics
(define-map user-stats
  { user: principal }
  {
    packets-recorded: uint,
    assessments-made: uint,
    average-optimism: uint,
    probably-fine-count: uint
  }
)

;; Track packet type statistics
(define-map packet-type-stats
  { packet-type: (string-ascii 50) }
  {
    total-count: uint,
    average-years-expired: uint,
    average-optimism: uint,
    probably-fine-percentage: uint
  }
)

;; Private Functions

;; Calculate years between two dates (simplified - assumes block height as proxy)
(define-private (calculate-years-expired (expiration uint) (discovery uint))
  (if (> discovery expiration)
    (/ (- discovery expiration) u52560) ;; Approximate blocks per year
    u0
  )
)

;; Calculate probably-fine coefficient
(define-private (calculate-probably-fine-coefficient (optimism uint) (years-expired uint))
  (if (is-eq years-expired u0)
    u100
    (/ (* optimism u100) (+ u100 (* years-expired u10)))
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (optimism uint) (probably-fine bool))
  (let (
    (current-stats (default-to 
      { packets-recorded: u0, assessments-made: u0, average-optimism: u50, probably-fine-count: u0 }
      (map-get? user-stats { user: user })
    ))
    (new-assessment-count (+ (get assessments-made current-stats) u1))
    (new-probably-fine-count (if probably-fine 
      (+ (get probably-fine-count current-stats) u1) 
      (get probably-fine-count current-stats)
    ))
    (new-avg-optimism (/ (+ (* (get average-optimism current-stats) (get assessments-made current-stats)) optimism) new-assessment-count))
  )
    (map-set user-stats
      { user: user }
      {
        packets-recorded: (get packets-recorded current-stats),
        assessments-made: new-assessment-count,
        average-optimism: new-avg-optimism,
        probably-fine-count: new-probably-fine-count
      }
    )
  )
)

;; Public Functions

;; Register a new condiment packet
(define-public (register-packet (packet-type (string-ascii 50)) (expiration-date uint) (discovery-date uint))
  (let (
    (new-packet-id (+ (var-get packet-counter) u1))
    (years-expired (calculate-years-expired expiration-date discovery-date))
  )
    (asserts! (> (len packet-type) u0) err-invalid-params)
    (asserts! (> discovery-date u0) err-invalid-params)
    (asserts! (<= years-expired max-years-expired) err-invalid-params)
    
    (map-set packets
      { packet-id: new-packet-id }
      {
        packet-type: packet-type,
        expiration-date: expiration-date,
        discovery-date: discovery-date,
        years-expired: years-expired,
        owner: tx-sender,
        created-at: stacks-block-height
      }
    )
    
    ;; Update counters
    (var-set packet-counter new-packet-id)
    (var-set total-packets (+ (var-get total-packets) u1))
    
    ;; Update user stats
    (let (
      (current-stats (default-to 
        { packets-recorded: u0, assessments-made: u0, average-optimism: u50, probably-fine-count: u0 }
        (map-get? user-stats { user: tx-sender })
      ))
    )
      (map-set user-stats
        { user: tx-sender }
        (merge current-stats { packets-recorded: (+ (get packets-recorded current-stats) u1) })
      )
    )
    
    (ok new-packet-id)
  )
)

;; Submit an optimism assessment for a packet
(define-public (submit-assessment 
  (packet-id uint) 
  (optimism-score uint) 
  (confidence-level uint) 
  (would-consume bool)
  (reasoning (string-ascii 200)))
  (let (
    (packet-data (unwrap! (map-get? packets { packet-id: packet-id }) err-not-found))
    (probably-fine (>= optimism-score u60))
  )
    (asserts! (>= optimism-score min-optimism-score) err-invalid-params)
    (asserts! (<= optimism-score max-optimism-score) err-invalid-params)
    (asserts! (<= confidence-level max-optimism-score) err-invalid-params)
    (asserts! (> (len reasoning) u0) err-invalid-params)
    
    (map-set optimism-assessments
      { packet-id: packet-id, assessor: tx-sender }
      {
        optimism-score: optimism-score,
        confidence-level: confidence-level,
        probably-fine: probably-fine,
        would-consume: would-consume,
        assessment-date: stacks-block-height,
        reasoning: reasoning
      }
    )
    
    ;; Update statistics
    (var-set total-assessments (+ (var-get total-assessments) u1))
    (update-user-stats tx-sender optimism-score probably-fine)
    
    (ok true)
  )
)

;; Read-only Functions

;; Get packet information
(define-read-only (get-packet (packet-id uint))
  (ok (map-get? packets { packet-id: packet-id }))
)

;; Get assessment for a specific packet and assessor
(define-read-only (get-assessment (packet-id uint) (assessor principal))
  (ok (map-get? optimism-assessments { packet-id: packet-id, assessor: assessor }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Get total packets registered
(define-read-only (get-total-packets)
  (ok (var-get total-packets))
)

;; Get total assessments made
(define-read-only (get-total-assessments)
  (ok (var-get total-assessments))
)

;; Get average optimism across all assessments
(define-read-only (get-average-optimism)
  (ok (var-get average-optimism))
)

;; Calculate probably-fine coefficient for a packet
(define-read-only (get-probably-fine-coefficient (packet-id uint))
  (match (map-get? packets { packet-id: packet-id })
    packet-data (ok (calculate-probably-fine-coefficient u50 (get years-expired packet-data)))
    err-not-found
  )
)

;; Get current packet counter
(define-read-only (get-packet-counter)
  (ok (var-get packet-counter))
)
