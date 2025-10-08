;; Charger Location Memory Eraser
;; Makes you forget where you left every charging cable the moment your phone hits 5%
;; Utilizes advanced memory manipulation protocols
;; Maintains a comprehensive database of hiding spots and forgetting triggers

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_CHARGER_NOT_FOUND (err u201))
(define-constant ERR_LOCATION_ALREADY_EXISTS (err u202))
(define-constant ERR_INVALID_BATTERY_LEVEL (err u203))
(define-constant ERR_MEMORY_WIPE_FAILED (err u204))
(define-constant ERR_INSUFFICIENT_PANIC_LEVEL (err u205))
(define-constant CRITICAL_BATTERY_THRESHOLD u5)
(define-constant MAX_MEMORY_LOCATIONS u50)
(define-constant FORGETTING_MULTIPLIER u7)
(define-constant PANIC_AMPLIFICATION u15)
(define-constant MEMORY_DECAY_RATE u3)

;; Data maps and variables
(define-map charger-locations
  { user: principal, location-id: uint }
  {
    location-name: (string-ascii 100),
    charger-type: (string-ascii 50),
    hiding-difficulty: uint,
    last-seen: uint,
    memory-strength: uint,
    forgetting-triggers: (list 10 (string-ascii 50)),
    accessibility-rating: uint,
    frustration-potential: uint,
    is-currently-hidden: bool,
    memory-wiped: bool
  }
)

(define-map memory-manipulation-sessions
  { user: principal, session-id: uint }
  {
    start-battery-level: uint,
    target-battery-level: uint,
    total-locations-forgotten: uint,
    panic-intensity: uint,
    memory-wipe-success-rate: uint,
    session-active: bool,
    emergency-situation: bool,
    critical-moment: bool
  }
)

(define-map forgetting-patterns
  { user: principal }
  {
    most-forgotten-location: (string-ascii 100),
    average-search-time: uint,
    peak-frustration-level: uint,
    successful-memory-wipes: uint,
    total-charger-hunts: uint,
    desperation-threshold: uint,
    muscle-memory-override: bool
  }
)

(define-map environmental-triggers
  { trigger-id: uint }
  {
    trigger-name: (string-ascii 80),
    effectiveness-rating: uint,
    battery-threshold: uint,
    memory-impact: uint,
    situational-multiplier: uint,
    activation-frequency: uint
  }
)

(define-data-var location-counter uint u0)
(define-data-var session-counter uint u0)
(define-data-var trigger-counter uint u0)
(define-data-var global-memory-wipes uint u0)
(define-data-var total-frustration-generated uint u0)
(define-data-var system-efficiency-rating uint u95)

;; Private functions
(define-private (calculate-forgetting-probability (battery-level uint) (hiding-difficulty uint) (memory-strength uint))
  (let (
    (battery-panic (if (<= battery-level CRITICAL_BATTERY_THRESHOLD) 
                     (* (- CRITICAL_BATTERY_THRESHOLD battery-level) u20) 
                     u0))
    (difficulty-factor (* hiding-difficulty u5))
    (memory-weakness (- u100 memory-strength))
    (base-probability (+ battery-panic difficulty-factor memory-weakness))
  )
    (if (> base-probability u100) u100 base-probability)
  )
)

(define-private (determine-hiding-spot (location-name (string-ascii 100)) (charger-type (string-ascii 50)))
  (let (
    (base-difficulty u5)
    (type-multiplier (if (is-eq charger-type "lightning") u3
                       (if (is-eq charger-type "usb-c") u2 u1)))
    (location-factor (if (> (len location-name) u20) u4 u2))
  )
    (+ base-difficulty (* type-multiplier location-factor))
  )
)

(define-private (calculate-search-frustration (location-count uint) (battery-level uint) (time-elapsed uint))
  (let (
    (location-frustration (* location-count u8))
    (battery-desperation (if (<= battery-level u3) u50 
                           (if (<= battery-level u5) u25 u10)))
    (time-pressure (* time-elapsed u2))
    (total-frustration (+ location-frustration battery-desperation time-pressure))
  )
    (if (> total-frustration u100) u100 total-frustration)
  )
)

(define-private (trigger-memory-wipe (user principal) (battery-level uint))
  (let (
    (wipe-intensity (calculate-forgetting-probability battery-level u8 u3))
    (success-rate (if (>= wipe-intensity u75) u95 u60))
  )
    (begin
      (var-set global-memory-wipes (+ (var-get global-memory-wipes) u1))
      (var-set total-frustration-generated (+ (var-get total-frustration-generated) wipe-intensity))
      success-rate
    )
  )
)

(define-private (update-forgetting-patterns (user principal) (locations-forgotten uint) (search-time uint))
  (let (
    (current-pattern (default-to 
      {
        most-forgotten-location: "couch-cushions",
        average-search-time: u0,
        peak-frustration-level: u0,
        successful-memory-wipes: u0,
        total-charger-hunts: u0,
        desperation-threshold: u5,
        muscle-memory-override: false
      }
      (map-get? forgetting-patterns { user: user })))
    (new-hunt-count (+ (get total-charger-hunts current-pattern) u1))
    (new-avg-search (/ (+ (* (get average-search-time current-pattern) (get total-charger-hunts current-pattern)) search-time) new-hunt-count))
  )
    (map-set forgetting-patterns
      { user: user }
      (merge current-pattern {
        average-search-time: new-avg-search,
        successful-memory-wipes: (+ (get successful-memory-wipes current-pattern) locations-forgotten),
        total-charger-hunts: new-hunt-count,
        peak-frustration-level: (if (> (get peak-frustration-level current-pattern) (calculate-search-frustration locations-forgotten u2 search-time)) 
                                     (get peak-frustration-level current-pattern) 
                                     (calculate-search-frustration locations-forgotten u2 search-time))
      })
    )
  )
)

;; Public functions
(define-public (register-charger-location (location-name (string-ascii 100)) (charger-type (string-ascii 50)))
  (let (
    (location-id (+ (var-get location-counter) u1))
    (hiding-difficulty (determine-hiding-spot location-name charger-type))
    (initial-memory-strength u80)
  )
    (asserts! (<= (len location-name) u100) ERR_CHARGER_NOT_FOUND)
    (asserts! (<= (len charger-type) u50) ERR_CHARGER_NOT_FOUND)
    
    (map-set charger-locations
      { user: tx-sender, location-id: location-id }
      {
        location-name: location-name,
        charger-type: charger-type,
        hiding-difficulty: hiding-difficulty,
        last-seen: stacks-block-height,
        memory-strength: initial-memory-strength,
        forgetting-triggers: (list "low-battery" "time-pressure" "stress"),
        accessibility-rating: (- u10 hiding-difficulty),
        frustration-potential: (* hiding-difficulty u8),
        is-currently-hidden: false,
        memory-wiped: false
      }
    )
    
    (var-set location-counter location-id)
    (ok location-id)
  )
)

(define-public (activate-memory-erasure (battery-level uint))
  (let (
    (session-id (+ (var-get session-counter) u1))
    (panic-level (if (<= battery-level CRITICAL_BATTERY_THRESHOLD) u90 u40))
    (wipe-success-rate (trigger-memory-wipe tx-sender battery-level))
  )
    (asserts! (<= battery-level CRITICAL_BATTERY_THRESHOLD) ERR_INVALID_BATTERY_LEVEL)
    
    (map-set memory-manipulation-sessions
      { user: tx-sender, session-id: session-id }
      {
        start-battery-level: battery-level,
        target-battery-level: u0,
        total-locations-forgotten: u0,
        panic-intensity: panic-level,
        memory-wipe-success-rate: wipe-success-rate,
        session-active: true,
        emergency-situation: (<= battery-level u3),
        critical-moment: true
      }
    )
    
    (var-set session-counter session-id)
    (ok "Memory erasure protocol activated - forgetting initiated")
  )
)

(define-public (execute-location-wipe (location-id uint))
  (let (
    (location-data (unwrap! (map-get? charger-locations { user: tx-sender, location-id: location-id }) ERR_CHARGER_NOT_FOUND))
    (current-memory (get memory-strength location-data))
    (wipe-intensity FORGETTING_MULTIPLIER)
    (new-memory-strength (if (> current-memory wipe-intensity) (- current-memory wipe-intensity) u0))
  )
    (asserts! (not (get memory-wiped location-data)) ERR_MEMORY_WIPE_FAILED)
    (asserts! (get is-currently-hidden location-data) ERR_CHARGER_NOT_FOUND)
    
    (map-set charger-locations
      { user: tx-sender, location-id: location-id }
      (merge location-data {
        memory-strength: new-memory-strength,
        memory-wiped: (is-eq new-memory-strength u0),
        frustration-potential: (+ (get frustration-potential location-data) u15)
      })
    )
    
    (ok (if (is-eq new-memory-strength u0) 
          "Complete memory wipe successful - location permanently forgotten"
          "Partial memory degradation applied - confusion enhanced"))
  )
)

(define-public (hide-charger (location-id uint))
  (let (
    (location-data (unwrap! (map-get? charger-locations { user: tx-sender, location-id: location-id }) ERR_CHARGER_NOT_FOUND))
  )
    (asserts! (not (get is-currently-hidden location-data)) ERR_LOCATION_ALREADY_EXISTS)
    
    (map-set charger-locations
      { user: tx-sender, location-id: location-id }
      (merge location-data {
        is-currently-hidden: true,
        last-seen: stacks-block-height,
        memory-strength: (if (> (- (get memory-strength location-data) MEMORY_DECAY_RATE) u1) 
                              (- (get memory-strength location-data) MEMORY_DECAY_RATE) 
                              u1)
      })
    )
    
    (ok "Charger successfully hidden - memory degradation initiated")
  )
)

(define-public (register-environmental-trigger (trigger-name (string-ascii 80)) (effectiveness uint) (battery-threshold uint))
  (let (
    (trigger-id (+ (var-get trigger-counter) u1))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (<= effectiveness u100) ERR_INSUFFICIENT_PANIC_LEVEL)
    
    (map-set environmental-triggers
      { trigger-id: trigger-id }
      {
        trigger-name: trigger-name,
        effectiveness-rating: effectiveness,
        battery-threshold: battery-threshold,
        memory-impact: (* effectiveness u2),
        situational-multiplier: u5,
        activation-frequency: u0
      }
    )
    
    (var-set trigger-counter trigger-id)
    (ok trigger-id)
  )
)

;; Read-only functions
(define-read-only (get-charger-location (user principal) (location-id uint))
  (map-get? charger-locations { user: user, location-id: location-id })
)

(define-read-only (get-memory-session (user principal) (session-id uint))
  (map-get? memory-manipulation-sessions { user: user, session-id: session-id })
)

(define-read-only (get-forgetting-pattern (user principal))
  (map-get? forgetting-patterns { user: user })
)

(define-read-only (calculate-current-frustration (user principal) (battery-level uint))
  (let (
    (pattern-data (default-to
      {
        most-forgotten-location: "unknown",
        average-search-time: u30,
        peak-frustration-level: u0,
        successful-memory-wipes: u0,
        total-charger-hunts: u0,
        desperation-threshold: u5,
        muscle-memory-override: false
      }
      (map-get? forgetting-patterns { user: user })))
    (battery-factor (if (<= battery-level u3) u40 (if (<= battery-level u5) u25 u10)))
    (experience-factor (* (get total-charger-hunts pattern-data) u2))
    (desperation-modifier (if (<= battery-level (get desperation-threshold pattern-data)) u20 u0))
  )
    (ok (+ battery-factor experience-factor desperation-modifier))
  )
)

(define-read-only (get-optimal-hiding-spots)
  (ok (list
    "between-couch-cushions"
    "behind-nightstand"
    "in-random-drawer"
    "car-glove-compartment"
    "office-desk-maze"
    "kitchen-junk-drawer"
    "bedroom-floor-tangle"
    "backpack-inner-pocket"
    "under-pile-of-papers"
    "mystery-box-location"
  ))
)

(define-read-only (get-system-statistics)
  {
    total-memory-wipes: (var-get global-memory-wipes),
    frustration-generated: (var-get total-frustration-generated),
    system-efficiency: (var-get system-efficiency-rating),
    active-locations: (var-get location-counter),
    status: "Operational - Maximum Forgetfulness Mode"
  }
)
