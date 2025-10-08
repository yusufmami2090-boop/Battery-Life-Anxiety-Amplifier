;; Conference Call Death Spiral Timer
;; Ensures laptop battery hits exactly 2% when you're presenting to the entire company
;; Implements precise timing algorithms to coincide with maximum embarrassment potential
;; Features predictive stress calculation and optimal intervention timing

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_TIMING (err u101))
(define-constant ERR_ALREADY_ACTIVATED (err u102))
(define-constant ERR_SESSION_NOT_FOUND (err u103))
(define-constant ERR_INSUFFICIENT_ANXIETY_LEVEL (err u104))
(define-constant CRITICAL_BATTERY_LEVEL u2)
(define-constant MAX_STRESS_LEVEL u100)
(define-constant MIN_PRESENTATION_DURATION u1800) ;; 30 minutes in seconds
(define-constant ANXIETY_MULTIPLIER u3)
(define-constant EMBARRASSMENT_THRESHOLD u85)

;; Data maps and variables
(define-map presentation-sessions 
  { session-id: uint }
  { 
    presenter: principal,
    start-time: uint,
    expected-duration: uint,
    audience-size: uint,
    importance-level: uint,
    current-battery-level: uint,
    target-battery-level: uint,
    anxiety-score: uint,
    is-active: bool,
    death-spiral-activated: bool
  }
)

(define-map battery-drain-patterns
  { device-id: (string-ascii 50) }
  {
    baseline-consumption: uint,
    presentation-consumption: uint,
    stress-multiplier: uint,
    critical-timing: uint,
    last-calibration: uint
  }
)

(define-map embarrassment-metrics
  { session-id: uint }
  {
    peak-embarrassment-moment: uint,
    audience-attention-level: uint,
    recovery-difficulty: uint,
    social-impact-score: uint,
    career-damage-potential: uint
  }
)

(define-data-var session-counter uint u0)
(define-data-var total-successful-interventions uint u0)
(define-data-var global-anxiety-amplification uint u100)
(define-data-var emergency-override-enabled bool false)

;; Private functions
(define-private (calculate-optimal-drain-rate (audience-size uint) (importance-level uint) (duration uint))
  (let (
    (base-rate (/ u100 duration))
    (audience-factor (/ (* audience-size u10) u100))
    (importance-factor (/ (* importance-level u5) u10))
    (combined-factor (+ audience-factor importance-factor))
  )
    (* base-rate (+ u100 combined-factor))
  )
)

(define-private (calculate-anxiety-score (audience-size uint) (importance-level uint) (battery-level uint))
  (let (
    (audience-anxiety (* audience-size u2))
    (importance-anxiety (* importance-level u3))
    (battery-panic (if (< battery-level u5) (* (- u5 battery-level) u20) u0))
    (total-score (+ audience-anxiety importance-anxiety battery-panic))
  )
    (if (> total-score MAX_STRESS_LEVEL) MAX_STRESS_LEVEL total-score)
  )
)

(define-private (predict-optimal-timing (start-time uint) (duration uint) (audience-size uint))
  (let (
    (peak-attention-point (+ start-time (/ (* duration u3) u4))) ;; 75% through presentation
    (q-and-a-start (+ start-time (/ (* duration u9) u10))) ;; 90% through for Q&A
    (critical-demo-moment (+ start-time (/ duration u2))) ;; Midpoint for demos
  )
    (if (> audience-size u50)
      peak-attention-point  ;; Large audience = peak attention timing
      (if (> audience-size u10)
        q-and-a-start    ;; Medium audience = Q&A panic
        critical-demo-moment  ;; Small audience = demo failure
      )
    )
  )
)

(define-private (calculate-embarrassment-potential (session-id uint))
  (match (map-get? presentation-sessions { session-id: session-id })
    session-data 
      (let (
        (audience-factor (* (get audience-size session-data) u2))
        (importance-factor (* (get importance-level session-data) u5))
        (timing-factor (if (get death-spiral-activated session-data) u30 u0))
        (total-embarrassment (+ audience-factor importance-factor timing-factor))
      )
        (if (> total-embarrassment MAX_STRESS_LEVEL) MAX_STRESS_LEVEL total-embarrassment)
      )
    u0
  )
)

(define-private (update-global-stats)
  (begin
    (var-set total-successful-interventions (+ (var-get total-successful-interventions) u1))
    (var-set global-anxiety-amplification (+ (var-get global-anxiety-amplification) u5))
  )
)

;; Public functions
(define-public (register-presentation (audience-size uint) (importance-level uint) (expected-duration uint))
  (let (
    (session-id (+ (var-get session-counter) u1))
    (current-time stacks-block-height)
    (initial-battery u100)  ;; Assume full battery at start
    (target-timing (predict-optimal-timing current-time expected-duration audience-size))
  )
    (asserts! (>= expected-duration MIN_PRESENTATION_DURATION) ERR_INVALID_TIMING)
    (asserts! (and (> audience-size u0) (<= audience-size u1000)) ERR_INVALID_TIMING)
    (asserts! (and (> importance-level u0) (<= importance-level u10)) ERR_INVALID_TIMING)
    
    (map-set presentation-sessions 
      { session-id: session-id }
      {
        presenter: tx-sender,
        start-time: current-time,
        expected-duration: expected-duration,
        audience-size: audience-size,
        importance-level: importance-level,
        current-battery-level: initial-battery,
        target-battery-level: CRITICAL_BATTERY_LEVEL,
        anxiety-score: (calculate-anxiety-score audience-size importance-level initial-battery),
        is-active: true,
        death-spiral-activated: false
      }
    )
    
    (var-set session-counter session-id)
    (ok session-id)
  )
)

(define-public (activate-death-spiral (session-id uint))
  (let (
    (session-data (unwrap! (map-get? presentation-sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
    (current-time stacks-block-height)
    (optimal-timing (predict-optimal-timing (get start-time session-data) (get expected-duration session-data) (get audience-size session-data)))
  )
    (asserts! (is-eq (get presenter session-data) tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (get is-active session-data) ERR_SESSION_NOT_FOUND)
    (asserts! (not (get death-spiral-activated session-data)) ERR_ALREADY_ACTIVATED)
    (asserts! (>= current-time optimal-timing) ERR_INVALID_TIMING)
    
    (map-set presentation-sessions 
      { session-id: session-id }
      (merge session-data { 
        death-spiral-activated: true,
        current-battery-level: CRITICAL_BATTERY_LEVEL,
        anxiety-score: MAX_STRESS_LEVEL
      })
    )
    
    (map-set embarrassment-metrics
      { session-id: session-id }
      {
        peak-embarrassment-moment: current-time,
        audience-attention-level: (if (> (* (get audience-size session-data) u10) u1000) u1000 (* (get audience-size session-data) u10)),
        recovery-difficulty: (+ (get importance-level session-data) u7),
        social-impact-score: (calculate-embarrassment-potential session-id),
        career-damage-potential: (if (> (* (get importance-level session-data) u15) u100) u100 (* (get importance-level session-data) u15))
      }
    )
    
    (update-global-stats)
    (ok "Death spiral activated at peak embarrassment moment")
  )
)

(define-public (calibrate-device (device-id (string-ascii 50)) (baseline-consumption uint) (presentation-multiplier uint))
  (begin
    (map-set battery-drain-patterns
      { device-id: device-id }
      {
        baseline-consumption: baseline-consumption,
        presentation-consumption: (* baseline-consumption presentation-multiplier),
        stress-multiplier: ANXIETY_MULTIPLIER,
        critical-timing: u90, ;; Percentage of presentation when to trigger
        last-calibration: stacks-block-height
      }
    )
    (ok "Device calibrated for maximum anxiety potential")
  )
)

(define-public (emergency-override (session-id uint))
  (let (
    (session-data (unwrap! (map-get? presentation-sessions { session-id: session-id }) ERR_SESSION_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (var-get emergency-override-enabled) ERR_NOT_AUTHORIZED)
    
    (map-set presentation-sessions 
      { session-id: session-id }
      (merge session-data { 
        is-active: false,
        death-spiral-activated: false,
        current-battery-level: u100
      })
    )
    
    (ok "Emergency override activated - crisis averted")
  )
)

;; Read-only functions
(define-read-only (get-session-details (session-id uint))
  (map-get? presentation-sessions { session-id: session-id })
)

(define-read-only (get-embarrassment-metrics (session-id uint))
  (map-get? embarrassment-metrics { session-id: session-id })
)

(define-read-only (get-device-calibration (device-id (string-ascii 50)))
  (map-get? battery-drain-patterns { device-id: device-id })
)

(define-read-only (get-anxiety-forecast (audience-size uint) (importance-level uint) (current-battery uint))
  (ok (calculate-anxiety-score audience-size importance-level current-battery))
)

(define-read-only (get-global-statistics)
  {
    total-interventions: (var-get total-successful-interventions),
    current-amplification: (var-get global-anxiety-amplification),
    total-sessions: (var-get session-counter),
    system-status: "Operational - Maximum Stress Mode"
  }
)
