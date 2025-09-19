
;; title: ClimateMigration
;; version: 1.0.0
;; summary: Smart contract for tracking climate refugee and population displacement impacts
;; description: This contract creates synthetic assets to track and quantify the impacts of climate-induced migration and displacement events

;; traits
;;

;; token definitions
(define-fungible-token displacement-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-INVALID-DISPLACEMENT (err u101))
(define-constant ERR-INVALID-REGION (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))
(define-constant ERR-NOT-FOUND (err u105))

;; Maximum displacement events per region per block
(define-constant MAX-EVENTS-PER-BLOCK u10)

;; Climate impact severity levels
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)

;; data vars
(define-data-var next-displacement-id uint u1)
(define-data-var total-displaced-population uint u0)
(define-data-var contract-active bool true)

;; data maps
;; Main displacement record structure
(define-map displacement-records
  uint ;; displacement-id
  {
    region: (string-ascii 50),
    population-affected: uint,
    climate-factor: (string-ascii 100), ;; drought, flood, hurricane, wildfire, etc.
    severity: uint, ;; 1-4 scale
    timestamp: uint,
    reporter: principal,
    verified: bool,
    synthetic-asset-value: uint ;; calculated value based on impact
  }
)

;; Regional impact tracking
(define-map regional-impact
  (string-ascii 50) ;; region name
  {
    total-displaced: uint,
    event-count: uint,
    last-updated: uint,
    severity-score: uint ;; weighted average
  }
)

;; Reporter verification and reputation system
(define-map verified-reporters
  principal
  {
    reputation-score: uint,
    reports-submitted: uint,
    reports-verified: uint,
    is-authorized: bool
  }
)

;; Synthetic asset balances for displacement tracking
(define-map displacement-asset-balance
  principal
  uint
)

;; public functions

;; Initialize or authorize a reporter
(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set verified-reporters reporter {
      reputation-score: u100,
      reports-submitted: u0,
      reports-verified: u0,
      is-authorized: true
    })
    (ok true)
  )
)

;; Report a displacement event
(define-public (report-displacement-event
    (region (string-ascii 50))
    (population-affected uint)
    (climate-factor (string-ascii 100))
    (severity uint))
  (let (
    (displacement-id (var-get next-displacement-id))
    (reporter-data (default-to {reputation-score: u0, reports-submitted: u0, reports-verified: u0, is-authorized: false}
                                (map-get? verified-reporters tx-sender)))
    (synthetic-value (calculate-synthetic-value population-affected severity))
  )
    ;; Validate inputs
    (asserts! (get is-authorized reporter-data) ERR-OWNER-ONLY)
    (asserts! (> population-affected u0) ERR-INVALID-DISPLACEMENT)
    (asserts! (and (>= severity SEVERITY-LOW) (<= severity SEVERITY-CRITICAL)) ERR-INVALID-DISPLACEMENT)
    (asserts! (> (len region) u0) ERR-INVALID-REGION)

    ;; Create displacement record
    (map-set displacement-records displacement-id {
      region: region,
      population-affected: population-affected,
      climate-factor: climate-factor,
      severity: severity,
      timestamp: block-height,
      reporter: tx-sender,
      verified: false,
      synthetic-asset-value: synthetic-value
    })

    ;; Update regional impact
    (update-regional-impact region population-affected severity)

    ;; Update reporter statistics
    (update-reporter-stats tx-sender)

    ;; Increment displacement ID
    (var-set next-displacement-id (+ displacement-id u1))

    ;; Update total displaced population
    (var-set total-displaced-population (+ (var-get total-displaced-population) population-affected))

    (ok displacement-id)
  )
)

;; Verify a displacement event (owner only)
(define-public (verify-displacement-event (displacement-id uint))
  (let (
    (displacement-data (unwrap! (map-get? displacement-records displacement-id) ERR-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (not (get verified displacement-data)) ERR-ALREADY-EXISTS)

    ;; Mark as verified
    (map-set displacement-records displacement-id
      (merge displacement-data {verified: true}))

    ;; Mint synthetic assets to reporter
    (try! (ft-mint? displacement-token (get synthetic-asset-value displacement-data) (get reporter displacement-data)))

    ;; Update reporter reputation
    (update-reporter-verification (get reporter displacement-data))

    (ok true)
  )
)

;; Transfer displacement tokens
(define-public (transfer-displacement-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (>= (ft-get-balance displacement-token tx-sender) amount) ERR-INSUFFICIENT-BALANCE)
    (ft-transfer? displacement-token amount tx-sender recipient)
  )
)

;; read only functions

;; Get displacement record by ID
(define-read-only (get-displacement-record (displacement-id uint))
  (map-get? displacement-records displacement-id)
)

;; Get regional impact data
(define-read-only (get-regional-impact (region (string-ascii 50)))
  (map-get? regional-impact region)
)

;; Get reporter information
(define-read-only (get-reporter-info (reporter principal))
  (map-get? verified-reporters reporter)
)

;; Get total displaced population
(define-read-only (get-total-displaced-population)
  (var-get total-displaced-population)
)

;; Get displacement token balance
(define-read-only (get-displacement-token-balance (account principal))
  (ft-get-balance displacement-token account)
)

;; Get total displacement token supply
(define-read-only (get-total-displacement-tokens)
  (ft-get-supply displacement-token)
)

;; Calculate synthetic asset impact score for a region
(define-read-only (calculate-regional-impact-score (region (string-ascii 50)))
  (match (map-get? regional-impact region)
    impact-data (* (get total-displaced impact-data) (get severity-score impact-data))
    u0
  )
)

;; private functions

;; Calculate synthetic asset value based on population and severity
(define-private (calculate-synthetic-value (population uint) (severity uint))
  (let (
    (base-value (* population u100)) ;; Base 100 tokens per person displaced
    (severity-multiplier (if (is-eq severity SEVERITY-LOW) u1
                         (if (is-eq severity SEVERITY-MEDIUM) u2
                         (if (is-eq severity SEVERITY-HIGH) u3 u4))))
  )
    (* base-value severity-multiplier)
  )
)

;; Update regional impact statistics
(define-private (update-regional-impact (region (string-ascii 50)) (population uint) (severity uint))
  (let (
    (current-impact (default-to {total-displaced: u0, event-count: u0, last-updated: u0, severity-score: u0}
                               (map-get? regional-impact region)))
    (new-total (+ (get total-displaced current-impact) population))
    (new-count (+ (get event-count current-impact) u1))
    (new-severity-score (/ (+ (* (get severity-score current-impact) (get event-count current-impact)) severity) new-count))
  )
    (map-set regional-impact region {
      total-displaced: new-total,
      event-count: new-count,
      last-updated: block-height,
      severity-score: new-severity-score
    })
  )
)

;; Update reporter statistics
(define-private (update-reporter-stats (reporter principal))
  (let (
    (current-stats (unwrap-panic (map-get? verified-reporters reporter)))
    (new-reports (+ (get reports-submitted current-stats) u1))
  )
    (map-set verified-reporters reporter
      (merge current-stats {reports-submitted: new-reports}))
  )
)

;; Update reporter verification count and reputation
(define-private (update-reporter-verification (reporter principal))
  (let (
    (current-stats (unwrap-panic (map-get? verified-reporters reporter)))
    (new-verified (+ (get reports-verified current-stats) u1))
    (total-reports (get reports-submitted current-stats))
    (new-reputation (if (> total-reports u0)
                     (/ (* new-verified u100) total-reports)
                     u100))
  )
    (map-set verified-reporters reporter
      (merge current-stats {
        reports-verified: new-verified,
        reputation-score: new-reputation
      }))
  )
)
