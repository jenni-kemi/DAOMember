
;; title: DAOMember
;; version: 1.0.0
;; summary: Address reputation system for DAO member contribution and participation scoring
;; description: This contract manages DAO member reputation scores based on their contributions and participation

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))
(define-constant ERR_INVALID_AMOUNT (err u400))
(define-constant ERR_INSUFFICIENT_BALANCE (err u402))

;; Minimum scores
(define-constant MIN_REPUTATION_SCORE u0)
(define-constant MAX_REPUTATION_SCORE u1000)

;; data vars
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-members uint u0)
(define-data-var dao-active bool true)

;; data maps
;; Member information
(define-map members
  principal
  {
    reputation-score: uint,
    contribution-count: uint,
    participation-count: uint,
    total-rewards: uint,
    join-block: uint,
    last-activity: uint,
    is-active: bool
  }
)

;; Admin privileges
(define-map admins principal bool)

;; Contribution tracking
(define-map contributions
  uint
  {
    contributor: principal,
    amount: uint,
    contribution-type: (string-ascii 64),
    block-height: uint,
    verified: bool
  }
)

(define-data-var next-contribution-id uint u1)

;; Participation events
(define-map participation-events
  uint
  {
    member: principal,
    event-type: (string-ascii 64),
    score-impact: uint,
    block-height: uint
  }
)

(define-data-var next-participation-id uint u1)

;; public functions

;; Initialize the contract (can only be called once by owner)
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (map-set admins (var-get contract-owner) true)
    (ok true)
  )
)

;; Register as a DAO member
(define-public (register-member)
  (let
    (
      (existing-member (map-get? members tx-sender))
    )
    (asserts! (var-get dao-active) ERR_UNAUTHORIZED)
    (asserts! (is-none existing-member) ERR_ALREADY_EXISTS)
    (map-set members tx-sender {
      reputation-score: u100, ;; Starting reputation score
      contribution-count: u0,
      participation-count: u0,
      total-rewards: u0,
      join-block: block-height,
      last-activity: block-height,
      is-active: true
    })
    (var-set total-members (+ (var-get total-members) u1))
    (ok true)
  )
)

;; Record a contribution (only admins can verify contributions)
(define-public (record-contribution (contributor principal) (amount uint) (contribution-type (string-ascii 64)))
  (let
    (
      (member-data (unwrap! (map-get? members contributor) ERR_NOT_FOUND))
      (contribution-id (var-get next-contribution-id))
    )
    (asserts! (default-to false (map-get? admins tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (var-get dao-active) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)

    ;; Record the contribution
    (map-set contributions contribution-id {
      contributor: contributor,
      amount: amount,
      contribution-type: contribution-type,
      block-height: block-height,
      verified: true
    })

    ;; Update member data
    (map-set members contributor (merge member-data {
      contribution-count: (+ (get contribution-count member-data) u1),
      reputation-score: (min-uint (+ (get reputation-score member-data) (calculate-contribution-score amount)) MAX_REPUTATION_SCORE),
      last-activity: block-height
    }))

    (var-set next-contribution-id (+ contribution-id u1))
    (ok contribution-id)
  )
)

;; Record participation in DAO activities
(define-public (record-participation (member principal) (event-type (string-ascii 64)) (score-impact uint))
  (let
    (
      (member-data (unwrap! (map-get? members member) ERR_NOT_FOUND))
      (participation-id (var-get next-participation-id))
    )
    (asserts! (default-to false (map-get? admins tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (var-get dao-active) ERR_UNAUTHORIZED)

    ;; Record the participation event
    (map-set participation-events participation-id {
      member: member,
      event-type: event-type,
      score-impact: score-impact,
      block-height: block-height
    })

    ;; Update member data
    (map-set members member (merge member-data {
      participation-count: (+ (get participation-count member-data) u1),
      reputation-score: (min-uint (+ (get reputation-score member-data) score-impact) MAX_REPUTATION_SCORE),
      last-activity: block-height
    }))

    (var-set next-participation-id (+ participation-id u1))
    (ok participation-id)
  )
)

;; Deduct reputation score (for negative behavior)
(define-public (deduct-reputation (member principal) (amount uint) (reason (string-ascii 64)))
  (let
    (
      (member-data (unwrap! (map-get? members member) ERR_NOT_FOUND))
      (current-score (get reputation-score member-data))
      (new-score (if (>= current-score amount) (- current-score amount) MIN_REPUTATION_SCORE))
    )
    (asserts! (default-to false (map-get? admins tx-sender)) ERR_UNAUTHORIZED)
    (asserts! (var-get dao-active) ERR_UNAUTHORIZED)

    (map-set members member (merge member-data {
      reputation-score: new-score,
      last-activity: block-height
    }))

    (ok new-score)
  )
)

;; Admin functions
(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (map-set admins new-admin true)
    (ok true)
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq admin (var-get contract-owner))) ERR_UNAUTHORIZED) ;; Cannot remove contract owner
    (map-delete admins admin)
    (ok true)
  )
)

(define-public (toggle-dao-status)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (var-set dao-active (not (var-get dao-active)))
    (ok (var-get dao-active))
  )
)

(define-public (deactivate-member (member principal))
  (let
    (
      (member-data (unwrap! (map-get? members member) ERR_NOT_FOUND))
    )
    (asserts! (default-to false (map-get? admins tx-sender)) ERR_UNAUTHORIZED)
    (map-set members member (merge member-data { is-active: false }))
    (ok true)
  )
)

(define-public (reactivate-member (member principal))
  (let
    (
      (member-data (unwrap! (map-get? members member) ERR_NOT_FOUND))
    )
    (asserts! (default-to false (map-get? admins tx-sender)) ERR_UNAUTHORIZED)
    (map-set members member (merge member-data { is-active: true }))
    (ok true)
  )
)

;; read only functions

;; Get member information
(define-read-only (get-member (member principal))
  (map-get? members member)
)

;; Get member reputation score
(define-read-only (get-reputation-score (member principal))
  (match (map-get? members member)
    member-data (ok (get reputation-score member-data))
    ERR_NOT_FOUND
  )
)

;; Check if address is a member
(define-read-only (is-member (address principal))
  (is-some (map-get? members address))
)

;; Check if address is active member
(define-read-only (is-active-member (address principal))
  (match (map-get? members address)
    member-data (get is-active member-data)
    false
  )
)

;; Check if address is admin
(define-read-only (is-admin (address principal))
  (default-to false (map-get? admins address))
)

;; Get contribution details
(define-read-only (get-contribution (contribution-id uint))
  (map-get? contributions contribution-id)
)

;; Get participation event details
(define-read-only (get-participation-event (event-id uint))
  (map-get? participation-events event-id)
)

;; Get contract stats
(define-read-only (get-contract-stats)
  {
    total-members: (var-get total-members),
    dao-active: (var-get dao-active),
    contract-owner: (var-get contract-owner),
    next-contribution-id: (var-get next-contribution-id),
    next-participation-id: (var-get next-participation-id)
  }
)

;; Get member ranking (simplified - returns score and counts)
(define-read-only (get-member-ranking (member principal))
  (match (map-get? members member)
    member-data {
      reputation-score: (get reputation-score member-data),
      contribution-count: (get contribution-count member-data),
      participation-count: (get participation-count member-data),
      member-since: (get join-block member-data)
    }
    { reputation-score: u0, contribution-count: u0, participation-count: u0, member-since: u0 }
  )
)

;; Check if DAO is active
(define-read-only (is-dao-active)
  (var-get dao-active)
)

;; private functions

;; Helper function to get minimum of two numbers
(define-private (min-uint (a uint) (b uint))
  (if (<= a b) a b)
)

;; Calculate contribution score based on amount
(define-private (calculate-contribution-score (amount uint))
  (begin
    ;; Simple scoring: every 10 units of contribution = 1 reputation point
    ;; Maximum 50 points per contribution
    (min-uint (/ amount u10) u50)
  )
)
