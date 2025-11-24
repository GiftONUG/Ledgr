;; Ledgr - Decentralized Billing Protocol
;; A smart contract system for managing bills and payments on Stacks

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-entry-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-entry-closed (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-entry-expired (err u105))

;; Data Variables
(define-data-var entry-counter uint u0)

;; Entry Status Types
(define-constant status-open u0)
(define-constant status-settled u1)
(define-constant status-voided u2)

;; Data Maps
(define-map entries
  { entry-id: uint }
  {
    creditor: principal,
    debtor: (optional principal),
    balance: uint,
    description: (string-ascii 256),
    status: uint,
    created: uint,
    expires: uint,
    settled: (optional uint),
    settler: (optional principal)
  }
)

(define-map creditor-entries
  { creditor: principal, entry-id: uint }
  { active: bool }
)

(define-map debtor-entries
  { debtor: principal, entry-id: uint }
  { active: bool }
)

;; Read-only functions

(define-read-only (get-entry (entry-id uint))
  (map-get? entries { entry-id: entry-id })
)

(define-read-only (get-entry-counter)
  (var-get entry-counter)
)

(define-read-only (is-settled (entry-id uint))
  (match (map-get? entries { entry-id: entry-id })
    entry (is-eq (get status entry) status-settled)
    false
  )
)

(define-read-only (is-expired (entry-id uint))
  (match (map-get? entries { entry-id: entry-id })
    entry (> stacks-block-height (get expires entry))
    false
  )
)

;; Public functions

(define-public (create-entry 
  (balance uint)
  (description (string-ascii 256))
  (expires uint)
  (debtor (optional principal))
)
  (let
    (
      (entry-id (+ (var-get entry-counter) u1))
    )
    (asserts! (> balance u0) err-invalid-input)
    (asserts! (> expires stacks-block-height) err-invalid-input)
    
    (map-set entries
      { entry-id: entry-id }
      {
        creditor: tx-sender,
        debtor: debtor,
        balance: balance,
        description: description,
        status: status-open,
        created: stacks-block-height,
        expires: expires,
        settled: none,
        settler: none
      }
    )
    
    (map-set creditor-entries
      { creditor: tx-sender, entry-id: entry-id }
      { active: true }
    )
    
    ;; If debtor is specified, add to their entry list
    (match debtor
      assigned-debtor (map-set debtor-entries
        { debtor: assigned-debtor, entry-id: entry-id }
        { active: true }
      )
      true
    )
    
    (var-set entry-counter entry-id)
    (ok entry-id)
  )
)

(define-public (settle-entry (entry-id uint))
  (let
    (
      (entry (unwrap! (map-get? entries { entry-id: entry-id }) err-entry-not-found))
      (balance (get balance entry))
    )
    ;; Check entry is not already settled
    (asserts! (is-eq (get status entry) status-open) err-entry-closed)
    
    ;; Check entry is not expired
    (asserts! (<= stacks-block-height (get expires entry)) err-entry-expired)
    
    ;; If debtor is specified, ensure only they can settle
    (match (get debtor entry)
      assigned-debtor (asserts! (is-eq tx-sender assigned-debtor) err-access-denied)
      true
    )
    
    ;; Transfer STX from payer to creditor
    (try! (stx-transfer? balance tx-sender (get creditor entry)))
    
    ;; Update entry status
    (map-set entries
      { entry-id: entry-id }
      (merge entry {
        status: status-settled,
        settled: (some stacks-block-height),
        settler: (some tx-sender)
      })
    )
    
    ;; Add to debtor's settled entries if not already tracked
    (map-set debtor-entries
      { debtor: tx-sender, entry-id: entry-id }
      { active: true }
    )
    
    (ok true)
  )
)

(define-public (void-entry (entry-id uint))
  (let
    (
      (entry (unwrap! (map-get? entries { entry-id: entry-id }) err-entry-not-found))
    )
    ;; Only creditor can void
    (asserts! (is-eq tx-sender (get creditor entry)) err-access-denied)
    
    ;; Can only void open entries
    (asserts! (is-eq (get status entry) status-open) err-entry-closed)
    
    ;; Update entry status
    (map-set entries
      { entry-id: entry-id }
      (merge entry { status: status-voided })
    )
    
    (ok true)
  )
)

(define-public (extend-expiry (entry-id uint) (new-expires uint))
  (let
    (
      (entry (unwrap! (map-get? entries { entry-id: entry-id }) err-entry-not-found))
    )
    ;; Only creditor can extend
    (asserts! (is-eq tx-sender (get creditor entry)) err-access-denied)
    
    ;; Can only extend open entries
    (asserts! (is-eq (get status entry) status-open) err-entry-closed)
    
    ;; New expiry must be in the future
    (asserts! (> new-expires stacks-block-height) err-invalid-input)
    
    ;; Update expiry
    (map-set entries
      { entry-id: entry-id }
      (merge entry { expires: new-expires })
    )
    
    (ok true)
  )
)