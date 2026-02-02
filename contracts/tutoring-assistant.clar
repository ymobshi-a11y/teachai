;; TeachAI - Decentralized AI Tutoring Assistant
;; A peer-reviewed AI education platform where tutors create sessions,
;; students participate, peers review content, and quality is maintained through
;; a reputation-based system with token rewards.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-SESSION (err u101))
(define-constant ERR-SESSION-CLOSED (err u102))
(define-constant ERR-ALREADY-REVIEWED (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-INVALID-RATING (err u105))
(define-constant ERR-NOT-PARTICIPANT (err u106))
(define-constant ERR-INVALID-CONTENT (err u107))
(define-constant ERR-SESSION-FULL (err u108))
(define-constant ERR-SELF-REVIEW (err u109))
(define-constant ERR-INSUFFICIENT-STAKE (err u110))

;; Session status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-COMPLETED u2)
(define-constant STATUS-CANCELLED u3)

;; Minimum values
(define-constant MIN-SESSION-FEE u100)
(define-constant MIN-STAKE-AMOUNT u50)
(define-constant MAX-PARTICIPANTS u20)
(define-constant MIN-RATING u1)
(define-constant MAX-RATING u10)
(define-constant REVIEW-REWARD u25)
(define-constant QUALITY-THRESHOLD u7)

;; Data Variables
(define-data-var next-session-id uint u1)
(define-data-var next-review-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5%
(define-data-var total-platform-earnings uint u0)

;; Data Maps
;; Tutor profiles with reputation and earnings
(define-map tutors
  principal
  {
    reputation-score: uint,
    total-sessions: uint,
    total-earnings: uint,
    specialties: (string-ascii 200),
    is-active: bool,
    stake-amount: uint
  }
)

;; Student profiles with learning progress
(define-map students
  principal
  {
    sessions-attended: uint,
    total-spent: uint,
    preferred-subjects: (string-ascii 200),
    completion-rate: uint
  }
)

;; Tutoring sessions with comprehensive details
(define-map tutoring-sessions
  uint
  {
    tutor: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    subject: (string-ascii 50),
    fee-per-student: uint,
    max-participants: uint,
    current-participants: uint,
    session-duration: uint,
    status: uint,
    created-at: uint,
    completed-at: (optional uint),
    total-earned: uint,
    average-rating: uint,
    review-count: uint
  }
)

;; Session participants tracking
(define-map session-participants
  { session-id: uint, student: principal }
  {
    enrolled-at: uint,
    completed: bool,
    payment-status: bool,
    attendance-score: uint
  }
)

;; Peer reviews for sessions
(define-map session-reviews
  uint
  {
    session-id: uint,
    reviewer: principal,
    content-quality: uint,
    teaching-effectiveness: uint,
    material-accuracy: uint,
    overall-rating: uint,
    comments: (string-ascii 300),
    review-date: uint,
    helpful-votes: uint
  }
)

;; Review participation tracking
(define-map review-participation
  { session-id: uint, reviewer: principal }
  bool
)

;; Content submissions for sessions
(define-map session-content
  { session-id: uint, content-type: (string-ascii 20) }
  {
    content-hash: (string-ascii 64),
    uploader: principal,
    upload-date: uint,
    verified: bool
  }
)

;; Tutor earnings pending withdrawal
(define-map tutor-balances principal uint)

;; Session quality metrics
(define-map session-metrics
  uint
  {
    engagement-score: uint,
    completion-rate: uint,
    peer-validation-score: uint,
    content-accuracy: uint
  }
)

;; Private Functions

;; Calculate platform fee
(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percentage)) u100)
)

;; Update tutor reputation based on session performance
(define-private (update-tutor-reputation (tutor principal) (rating uint))
  (let
    (
      (current-data (default-to 
        { reputation-score: u0, total-sessions: u0, total-earnings: u0, 
          specialties: "", is-active: true, stake-amount: u0 }
        (map-get? tutors tutor)
      ))
      (current-score (get reputation-score current-data))
      (session-count (get total-sessions current-data))
      (new-score (if (> session-count u0)
        (/ (+ (* current-score session-count) rating) (+ session-count u1))
        rating
      ))
    )
    (map-set tutors tutor
      (merge current-data {
        reputation-score: new-score,
        total-sessions: (+ session-count u1)
      })
    )
  )
)

;; Validate session data
(define-private (is-valid-session-data (title (string-ascii 100)) (fee uint) (max-participants uint))
  (and
    (> (len title) u0)
    (>= fee MIN-SESSION-FEE)
    (and (> max-participants u0) (<= max-participants MAX-PARTICIPANTS))
  )
)

;; Check if user can review session
(define-private (can-review-session (session-id uint) (reviewer principal))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) false))
      (is-tutor (is-eq reviewer (get tutor session-data)))
      (already-reviewed (default-to false 
        (map-get? review-participation { session-id: session-id, reviewer: reviewer })
      ))
    )
    (and
      (not is-tutor)
      (not already-reviewed)
      (is-eq (get status session-data) STATUS-COMPLETED)
    )
  )
)

;; Public Functions

;; Register as a tutor with stake
(define-public (register-tutor (specialties (string-ascii 200)) (stake-amount uint))
  (begin
    (asserts! (>= stake-amount MIN-STAKE-AMOUNT) ERR-INSUFFICIENT-STAKE)
    (asserts! (> (len specialties) u0) ERR-INVALID-CONTENT)
    
    ;; Transfer stake to contract
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    
    ;; Register tutor
    (map-set tutors tx-sender {
      reputation-score: u5, ;; Starting reputation
      total-sessions: u0,
      total-earnings: u0,
      specialties: specialties,
      is-active: true,
      stake-amount: stake-amount
    })
    
    (ok true)
  )
)

;; Register as a student
(define-public (register-student (preferred-subjects (string-ascii 200)))
  (begin
    (asserts! (> (len preferred-subjects) u0) ERR-INVALID-CONTENT)
    
    (map-set students tx-sender {
      sessions-attended: u0,
      total-spent: u0,
      preferred-subjects: preferred-subjects,
      completion-rate: u100 ;; Start with perfect rate
    })
    
    (ok true)
  )
)

;; Create a tutoring session
(define-public (create-session 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (subject (string-ascii 50))
  (fee-per-student uint)
  (max-participants uint)
  (duration uint)
)
  (let
    (
      (session-id (var-get next-session-id))
      (tutor-data (unwrap! (map-get? tutors tx-sender) ERR-NOT-AUTHORIZED))
    )
    (asserts! (get is-active tutor-data) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-session-data title fee-per-student max-participants) ERR-INVALID-SESSION)
    (asserts! (> duration u0) ERR-INVALID-SESSION)
    
    ;; Create session
    (map-set tutoring-sessions session-id {
      tutor: tx-sender,
      title: title,
      description: description,
      subject: subject,
      fee-per-student: fee-per-student,
      max-participants: max-participants,
      current-participants: u0,
      session-duration: duration,
      status: STATUS-ACTIVE,
      created-at: burn-block-height,
      completed-at: none,
      total-earned: u0,
      average-rating: u0,
      review-count: u0
    })
    
    ;; Initialize session metrics
    (map-set session-metrics session-id {
      engagement-score: u0,
      completion-rate: u0,
      peer-validation-score: u0,
      content-accuracy: u0
    })
    
    ;; Increment session ID
    (var-set next-session-id (+ session-id u1))
    
    (ok session-id)
  )
)

;; Enroll in a tutoring session
(define-public (enroll-in-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) ERR-INVALID-SESSION))
      (current-participants (get current-participants session-data))
      (max-participants (get max-participants session-data))
      (fee (get fee-per-student session-data))
      (tutor (get tutor session-data))
      (platform-fee (calculate-platform-fee fee))
      (tutor-payment (- fee platform-fee))
    )
    (asserts! (is-eq (get status session-data) STATUS-ACTIVE) ERR-SESSION-CLOSED)
    (asserts! (< current-participants max-participants) ERR-SESSION-FULL)
    (asserts! (not (is-eq tx-sender tutor)) ERR-NOT-AUTHORIZED)
    
    ;; Check if already enrolled
    (asserts! (is-none (map-get? session-participants { session-id: session-id, student: tx-sender }))
      ERR-ALREADY-REVIEWED)
    
    ;; Transfer payment
    (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))
    
    ;; Add to tutor balance
    (map-set tutor-balances tutor 
      (+ (default-to u0 (map-get? tutor-balances tutor)) tutor-payment)
    )
    
    ;; Update platform earnings
    (var-set total-platform-earnings (+ (var-get total-platform-earnings) platform-fee))
    
    ;; Record participation
    (map-set session-participants { session-id: session-id, student: tx-sender } {
      enrolled-at: burn-block-height,
      completed: false,
      payment-status: true,
      attendance-score: u0
    })
    
    ;; Update session
    (map-set tutoring-sessions session-id 
      (merge session-data { current-participants: (+ current-participants u1) })
    )
    
    ;; Update student data
    (match (map-get? students tx-sender)
      student-data (map-set students tx-sender 
        (merge student-data {
          sessions-attended: (+ (get sessions-attended student-data) u1),
          total-spent: (+ (get total-spent student-data) fee)
        })
      )
      ;; Auto-register if not found
      (map-set students tx-sender {
        sessions-attended: u1,
        total-spent: fee,
        preferred-subjects: "",
        completion-rate: u100
      })
    )
    
    (ok true)
  )
)

;; Complete a session (tutor only)
(define-public (complete-session (session-id uint))
  (let
    (
      (session-data (unwrap! (map-get? tutoring-sessions session-id) ERR-INVALID-SESSION))
    )
    (asserts! (is-eq tx-sender (get tutor session-data)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status session-data) STATUS-ACTIVE) ERR-SESSION-CLOSED)
    
    ;; Update session status
    (map-set tutoring-sessions session-id 
      (merge session-data {
        status: STATUS-COMPLETED,
        completed-at: (some burn-block-height),
        total-earned: (* (get current-participants session-data) (get fee-per-student session-data))
      })
    )
    
    (ok true)
  )
)

;; Submit peer review for a completed session
(define-public (submit-review
  (session-id uint)
  (content-quality uint)
  (teaching-effectiveness uint)
  (material-accuracy uint)
  (comments (string-ascii 300))
)
  (let
    (
      (review-id (var-get next-review-id))
      (session-data (unwrap! (map-get? tutoring-sessions session-id) ERR-INVALID-SESSION))
      (overall-rating (/ (+ (+ content-quality teaching-effectiveness) material-accuracy) u3))
      (tutor (get tutor session-data))
    )
    (asserts! (can-review-session session-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= content-quality MIN-RATING) (<= content-quality MAX-RATING)) ERR-INVALID-RATING)
    (asserts! (and (>= teaching-effectiveness MIN-RATING) (<= teaching-effectiveness MAX-RATING)) ERR-INVALID-RATING)
    (asserts! (and (>= material-accuracy MIN-RATING) (<= material-accuracy MAX-RATING)) ERR-INVALID-RATING)
    (asserts! (not (is-eq tx-sender tutor)) ERR-SELF-REVIEW)
    
    ;; Create review
    (map-set session-reviews review-id {
      session-id: session-id,
      reviewer: tx-sender,
      content-quality: content-quality,
      teaching-effectiveness: teaching-effectiveness,
      material-accuracy: material-accuracy,
      overall-rating: overall-rating,
      comments: comments,
      review-date: burn-block-height,
      helpful-votes: u0
    })
    
    ;; Mark as reviewed
    (map-set review-participation { session-id: session-id, reviewer: tx-sender } true)
    
    ;; Update session with new average rating
    (let
      (
        (current-reviews (get review-count session-data))
        (current-avg (get average-rating session-data))
        (new-avg (if (> current-reviews u0)
          (/ (+ (* current-avg current-reviews) overall-rating) (+ current-reviews u1))
          overall-rating
        ))
      )
      (map-set tutoring-sessions session-id 
        (merge session-data {
          average-rating: new-avg,
          review-count: (+ current-reviews u1)
        })
      )
      
      ;; Update tutor reputation
      (update-tutor-reputation tutor overall-rating)
    )
    
    ;; Reward reviewer with tokens
    (try! (as-contract (stx-transfer? REVIEW-REWARD tx-sender tx-sender)))
    
    ;; Increment review ID
    (var-set next-review-id (+ review-id u1))
    
    (ok review-id)
  )
)

;; Withdraw tutor earnings
(define-public (withdraw-earnings)
  (let
    (
      (balance (default-to u0 (map-get? tutor-balances tx-sender)))
    )
    (asserts! (> balance u0) ERR-INSUFFICIENT-BALANCE)
    (asserts! (is-some (map-get? tutors tx-sender)) ERR-NOT-AUTHORIZED)
    
    ;; Transfer earnings
    (try! (as-contract (stx-transfer? balance tx-sender tx-sender)))
    
    ;; Clear balance
    (map-set tutor-balances tx-sender u0)
    
    ;; Update tutor earnings
    (match (map-get? tutors tx-sender)
      tutor-data (begin
        (map-set tutors tx-sender 
          (merge tutor-data { total-earnings: (+ (get total-earnings tutor-data) balance) })
        )
        true
      )
      false
    )
    
    (ok balance)
  )
)

;; Read-only functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (map-get? tutoring-sessions session-id)
)

;; Get tutor profile
(define-read-only (get-tutor (tutor principal))
  (map-get? tutors tutor)
)

;; Get student profile
(define-read-only (get-student (student principal))
  (map-get? students student)
)

;; Get session review
(define-read-only (get-review (review-id uint))
  (map-get? session-reviews review-id)
)

;; Get tutor balance
(define-read-only (get-tutor-balance (tutor principal))
  (default-to u0 (map-get? tutor-balances tutor))
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-sessions: (- (var-get next-session-id) u1),
    total-reviews: (- (var-get next-review-id) u1),
    platform-earnings: (var-get total-platform-earnings),
    fee-percentage: (var-get platform-fee-percentage)
  }
)

;; Check if user is enrolled in session
(define-read-only (is-enrolled (session-id uint) (student principal))
  (is-some (map-get? session-participants { session-id: session-id, student: student }))
)

;; Get session metrics
(define-read-only (get-session-metrics (session-id uint))
  (map-get? session-metrics session-id)
)
