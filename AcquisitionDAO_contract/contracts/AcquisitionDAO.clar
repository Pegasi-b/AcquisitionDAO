;; title: AcquisitionDAO
;; version: 1.0.0
;; summary: Acquisition governance contract for provider evaluation and agreement award determinations
;; description: Features transparent bidding, reputation scoring, and multi-sig approval for provider selection

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-approvals (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-already-bid (err u107))
(define-constant err-bid-closed (err u108))
(define-constant err-invalid-reputation (err u109))

;; Status constants
(define-constant STATUS-OPEN u1)
(define-constant STATUS-VOTING u2)
(define-constant STATUS-AWARDED u3)
(define-constant STATUS-CANCELLED u4)

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var required-approvals uint u3)
(define-data-var min-reputation-score uint u50)

;; data maps
;; Governance members with approval rights
(define-map governance-members principal bool)

;; Provider reputation scores (0-100)
(define-map provider-reputation principal uint)

;; Acquisition proposals
(define-map proposals
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        budget: uint,
        creator: principal,
        status: uint,
        created-at: uint,
        awarded-to: (optional principal),
        bid-count: uint
    }
)

;; Bids submitted by providers
(define-map bids
    {proposal-id: uint, provider: principal}
    {
        amount: uint,
        timeline: uint,
        description: (string-ascii 300),
        submitted-at: uint
    }
)

;; Approval votes from governance members
(define-map approvals
    {proposal-id: uint, bid-provider: principal, voter: principal}
    bool
)

;; Approval vote counts
(define-map approval-counts
    {proposal-id: uint, provider: principal}
    uint
)

;; Provider bid participation tracking
(define-map provider-bids
    {proposal-id: uint, provider: principal}
    bool
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get bid details
(define-read-only (get-bid (proposal-id uint) (provider principal))
    (map-get? bids {proposal-id: proposal-id, provider: provider})
)

;; Get provider reputation
(define-read-only (get-reputation (provider principal))
    (default-to u0 (map-get? provider-reputation provider))
)

;; Check if address is governance member
(define-read-only (is-governance-member (address principal))
    (default-to false (map-get? governance-members address))
)

;; Get approval count for a bid
(define-read-only (get-approval-count (proposal-id uint) (provider principal))
    (default-to u0 (map-get? approval-counts {proposal-id: proposal-id, provider: provider}))
)

;; Check if member has approved a bid
(define-read-only (has-approved (proposal-id uint) (provider principal) (voter principal))
    (default-to false (map-get? approvals {proposal-id: proposal-id, bid-provider: provider, voter: voter}))
)

;; Get required approvals threshold
(define-read-only (get-required-approvals)
    (var-get required-approvals)
)

;; Get minimum reputation score
(define-read-only (get-min-reputation)
    (var-get min-reputation-score)
)

;; Check if provider has bid on proposal
(define-read-only (has-bid (proposal-id uint) (provider principal))
    (default-to false (map-get? provider-bids {proposal-id: proposal-id, provider: provider}))
)

;; public functions

;; Initialize governance member (owner only)
(define-public (add-governance-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set governance-members member true))
    )
)

;; Remove governance member (owner only)
(define-public (remove-governance-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete governance-members member))
    )
)

;; Set required approvals threshold (owner only)
(define-public (set-required-approvals (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set required-approvals new-threshold))
    )
)

;; Set minimum reputation score (owner only)
(define-public (set-min-reputation (new-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-score u100) err-invalid-reputation)
        (ok (var-set min-reputation-score new-score))
    )
)

;; Update provider reputation (governance only)
(define-public (update-reputation (provider principal) (new-score uint))
    (begin
        (asserts! (is-governance-member tx-sender) err-unauthorized)
        (asserts! (<= new-score u100) err-invalid-reputation)
        (ok (map-set provider-reputation provider new-score))
    )
)

;; Create a new acquisition proposal (governance only)
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (budget uint))
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
        )
        (asserts! (is-governance-member tx-sender) err-unauthorized)
        (map-set proposals proposal-id
            {
                title: title,
                description: description,
                budget: budget,
                creator: tx-sender,
                status: STATUS-OPEN,
                created-at: stacks-block-height,
                awarded-to: none,
                bid-count: u0
            }
        )
        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Submit a bid for a proposal
(define-public (submit-bid
    (proposal-id uint)
    (amount uint)
    (timeline uint)
    (description (string-ascii 300)))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (reputation (get-reputation tx-sender))
        )
        (asserts! (is-eq (get status proposal) STATUS-OPEN) err-bid-closed)
        (asserts! (>= reputation (var-get min-reputation-score)) err-invalid-reputation)
        (asserts! (not (has-bid proposal-id tx-sender)) err-already-bid)

        (map-set bids
            {proposal-id: proposal-id, provider: tx-sender}
            {
                amount: amount,
                timeline: timeline,
                description: description,
                submitted-at: stacks-block-height
            }
        )
        (map-set provider-bids
            {proposal-id: proposal-id, provider: tx-sender}
            true
        )
        (map-set proposals proposal-id
            (merge proposal {bid-count: (+ (get bid-count proposal) u1)})
        )
        (ok true)
    )
)

;; Move proposal to voting status (governance only)
(define-public (close-bidding (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (asserts! (is-governance-member tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) STATUS-OPEN) err-invalid-status)

        (ok (map-set proposals proposal-id
            (merge proposal {status: STATUS-VOTING})
        ))
    )
)

;; Approve a bid (governance only)
(define-public (approve-bid (proposal-id uint) (provider principal))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (bid (unwrap! (map-get? bids {proposal-id: proposal-id, provider: provider}) err-not-found))
            (current-approvals (get-approval-count proposal-id provider))
        )
        (asserts! (is-governance-member tx-sender) err-unauthorized)
        (asserts! (is-eq (get status proposal) STATUS-VOTING) err-invalid-status)
        (asserts! (not (has-approved proposal-id provider tx-sender)) err-already-voted)

        (map-set approvals
            {proposal-id: proposal-id, bid-provider: provider, voter: tx-sender}
            true
        )
        (map-set approval-counts
            {proposal-id: proposal-id, provider: provider}
            (+ current-approvals u1)
        )

        ;; If threshold reached, award the contract
        (if (>= (+ current-approvals u1) (var-get required-approvals))
            (begin
                (map-set proposals proposal-id
                    (merge proposal {status: STATUS-AWARDED, awarded-to: (some provider)})
                )
                (ok {awarded: true})
            )
            (ok {awarded: false})
        )
    )
)

;; Cancel a proposal (creator or governance only)
(define-public (cancel-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        )
        (asserts!
            (or
                (is-eq tx-sender (get creator proposal))
                (is-governance-member tx-sender)
            )
            err-unauthorized
        )
        (asserts!
            (or
                (is-eq (get status proposal) STATUS-OPEN)
                (is-eq (get status proposal) STATUS-VOTING)
            )
            err-invalid-status
        )

        (ok (map-set proposals proposal-id
            (merge proposal {status: STATUS-CANCELLED})
        ))
    )
)

;; Initialize contract owner as first governance member
(map-set governance-members contract-owner true)
