;; title: EcoBundle
;; version: 1.0.0
;; summary: A smart contract for creating and managing diversified carbon credit portfolios
;; description: Creates diversified carbon credit portfolios (eco-bundles) from multiple offset project types

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-bundle-not-found (err u105))
(define-constant err-project-not-found (err u106))
(define-constant err-already-exists (err u107))
(define-constant err-invalid-percentage (err u108))

;; data vars
;;
(define-data-var bundle-nonce uint u0)
(define-data-var project-nonce uint u0)

;; data maps
;;

;; Map to store offset project information
(define-map offset-projects
    { project-id: uint }
    {
        name: (string-ascii 50),
        project-type: (string-ascii 30),
        location: (string-ascii 50),
        credits-available: uint,
        price-per-credit: uint,
        verified: bool,
        owner: principal
    }
)

;; Map to store eco-bundle information
(define-map eco-bundles
    { bundle-id: uint }
    {
        name: (string-ascii 50),
        creator: principal,
        total-credits: uint,
        created-at: uint,
        active: bool
    }
)

;; Map to store the composition of each bundle (which projects and percentages)
(define-map bundle-composition
    { bundle-id: uint, project-id: uint }
    {
        percentage: uint,
        credits-allocated: uint
    }
)

;; Map to track user bundle ownership
(define-map user-bundles
    { owner: principal, bundle-id: uint }
    { credits-owned: uint }
)

;; Map to track user credits per project
(define-map user-project-credits
    { owner: principal, project-id: uint }
    { credits: uint }
)

;; public functions
;;

;; Register a new offset project
(define-public (register-project
    (name (string-ascii 50))
    (project-type (string-ascii 30))
    (location (string-ascii 50))
    (credits-available uint)
    (price-per-credit uint))
    (let
        (
            (project-id (var-get project-nonce))
        )
        (asserts! (> credits-available u0) err-invalid-amount)
        (asserts! (> price-per-credit u0) err-invalid-amount)

        (map-set offset-projects
            { project-id: project-id }
            {
                name: name,
                project-type: project-type,
                location: location,
                credits-available: credits-available,
                price-per-credit: price-per-credit,
                verified: false,
                owner: tx-sender
            }
        )

        (var-set project-nonce (+ project-id u1))
        (ok project-id)
    )
)

;; Verify a project (owner only)
(define-public (verify-project (project-id uint))
    (let
        (
            (project (unwrap! (map-get? offset-projects { project-id: project-id }) err-project-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set offset-projects
            { project-id: project-id }
            (merge project { verified: true })
        )
        (ok true)
    )
)

;; Create a new eco-bundle with multiple projects
(define-public (create-bundle
    (name (string-ascii 50))
    (project-ids (list 10 uint))
    (percentages (list 10 uint))
    (total-credits uint))
    (let
        (
            (bundle-id (var-get bundle-nonce))
            (total-percentage (fold + percentages u0))
        )
        (asserts! (> total-credits u0) err-invalid-amount)
        (asserts! (is-eq total-percentage u100) err-invalid-percentage)
        (asserts! (is-eq (len project-ids) (len percentages)) err-invalid-amount)

        ;; Create the bundle
        (map-set eco-bundles
            { bundle-id: bundle-id }
            {
                name: name,
                creator: tx-sender,
                total-credits: total-credits,
                created-at: stacks-block-height,
                active: true
            }
        )

        ;; Store bundle composition using fold
        (fold store-bundle-allocation
            (zip project-ids percentages)
            { bundle-id: bundle-id, total-credits: total-credits }
        )

        ;; Track user ownership
        (map-set user-bundles
            { owner: tx-sender, bundle-id: bundle-id }
            { credits-owned: total-credits }
        )

        (var-set bundle-nonce (+ bundle-id u1))
        (ok bundle-id)
    )
)

;; Purchase credits from a specific project
(define-public (purchase-project-credits (project-id uint) (amount uint))
    (let
        (
            (project (unwrap! (map-get? offset-projects { project-id: project-id }) err-project-not-found))
            (current-credits (default-to { credits: u0 }
                (map-get? user-project-credits { owner: tx-sender, project-id: project-id })))
        )
        (asserts! (get verified project) err-unauthorized)
        (asserts! (>= (get credits-available project) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update project credits available
        (map-set offset-projects
            { project-id: project-id }
            (merge project {
                credits-available: (- (get credits-available project) amount)
            })
        )

        ;; Update user credits
        (map-set user-project-credits
            { owner: tx-sender, project-id: project-id }
            { credits: (+ (get credits current-credits) amount) }
        )

        (ok true)
    )
)

;; Transfer bundle credits to another user
(define-public (transfer-bundle-credits
    (bundle-id uint)
    (amount uint)
    (recipient principal))
    (let
        (
            (sender-credits (unwrap! (map-get? user-bundles { owner: tx-sender, bundle-id: bundle-id })
                err-insufficient-balance))
            (recipient-credits (default-to { credits-owned: u0 }
                (map-get? user-bundles { owner: recipient, bundle-id: bundle-id })))
        )
        (asserts! (>= (get credits-owned sender-credits) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update sender balance
        (map-set user-bundles
            { owner: tx-sender, bundle-id: bundle-id }
            { credits-owned: (- (get credits-owned sender-credits) amount) }
        )

        ;; Update recipient balance
        (map-set user-bundles
            { owner: recipient, bundle-id: bundle-id }
            { credits-owned: (+ (get credits-owned recipient-credits) amount) }
        )

        (ok true)
    )
)

;; Retire credits from a bundle (burn them permanently)
(define-public (retire-bundle-credits (bundle-id uint) (amount uint))
    (let
        (
            (user-credits (unwrap! (map-get? user-bundles { owner: tx-sender, bundle-id: bundle-id })
                err-insufficient-balance))
            (bundle (unwrap! (map-get? eco-bundles { bundle-id: bundle-id }) err-bundle-not-found))
        )
        (asserts! (>= (get credits-owned user-credits) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update user balance
        (map-set user-bundles
            { owner: tx-sender, bundle-id: bundle-id }
            { credits-owned: (- (get credits-owned user-credits) amount) }
        )

        ;; Update bundle total
        (map-set eco-bundles
            { bundle-id: bundle-id }
            (merge bundle { total-credits: (- (get total-credits bundle) amount) })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? offset-projects { project-id: project-id })
)

;; Get bundle details
(define-read-only (get-bundle (bundle-id uint))
    (map-get? eco-bundles { bundle-id: bundle-id })
)

;; Get bundle composition for a specific project
(define-read-only (get-bundle-composition (bundle-id uint) (project-id uint))
    (map-get? bundle-composition { bundle-id: bundle-id, project-id: project-id })
)

;; Get user's bundle credits
(define-read-only (get-user-bundle-credits (owner principal) (bundle-id uint))
    (map-get? user-bundles { owner: owner, bundle-id: bundle-id })
)

;; Get user's project credits
(define-read-only (get-user-project-credits (owner principal) (project-id uint))
    (map-get? user-project-credits { owner: owner, project-id: project-id })
)

;; Get current bundle nonce
(define-read-only (get-bundle-nonce)
    (ok (var-get bundle-nonce))
)

;; Get current project nonce
(define-read-only (get-project-nonce)
    (ok (var-get project-nonce))
)

;; private functions
;;

;; Helper function to store bundle allocation for a single project-percentage pair
(define-private (store-bundle-allocation
    (pair { project-id: uint, percentage: uint })
    (context { bundle-id: uint, total-credits: uint }))
    (let
        (
            (project-id (get project-id pair))
            (percentage (get percentage pair))
            (bundle-id (get bundle-id context))
            (total-credits (get total-credits context))
            (credits-allocated (/ (* total-credits percentage) u100))
        )
        (begin
            (map-set bundle-composition
                { bundle-id: bundle-id, project-id: project-id }
                {
                    percentage: percentage,
                    credits-allocated: credits-allocated
                }
            )
            context
        )
    )
)

;; Helper function to zip two lists into a list of tuples
(define-private (zip-helper
    (item uint)
    (state { list1: (list 10 uint), list2: (list 10 uint), index: uint, result: (list 10 { project-id: uint, percentage: uint }) }))
    (let
        (
            (item2 (default-to u0 (element-at (get list2 state) (get index state))))
        )
        {
            list1: (get list1 state),
            list2: (get list2 state),
            index: (+ (get index state) u1),
            result: (unwrap-panic (as-max-len?
                (append (get result state) { project-id: item, percentage: item2 })
                u10))
        }
    )
)

;; Zip function to combine project-ids and percentages
(define-private (zip
    (list1 (list 10 uint))
    (list2 (list 10 uint)))
    (get result (fold zip-helper list1 { list1: list1, list2: list2, index: u0, result: (list) }))
)
