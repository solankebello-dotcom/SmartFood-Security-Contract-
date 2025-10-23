(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-food-not-found (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-distribution-not-found (err u107))
(define-constant err-already-distributed (err u108))
(define-constant err-invalid-status (err u109))
(define-constant err-request-not-found (err u110))
(define-constant err-already-approved (err u111))
(define-constant err-expired-food (err u112))

(define-data-var next-participant-id uint u1)
(define-data-var next-food-item-id uint u1)
(define-data-var next-distribution-id uint u1)
(define-data-var next-request-id uint u1)
(define-data-var total-participants uint u0)
(define-data-var total-food-items uint u0)
(define-data-var registration-fee uint u5000)
(define-data-var emergency-threshold uint u100)

(define-map food-participants principal {
    id: uint,
    name: (string-ascii 256),
    participant-type: (string-ascii 32),
    location: (string-ascii 128),
    contact-info: (string-ascii 128),
    verified: bool,
    reputation: uint,
    join-block: uint,
    active: bool,
    donations-made: uint,
    distributions-completed: uint
})

(define-map food-inventory uint {
    id: uint,
    name: (string-ascii 256),
    category: (string-ascii 64),
    quantity: uint,
    unit: (string-ascii 32),
    expiry-block: uint,
    supplier: principal,
    location: (string-ascii 128),
    nutritional-value: uint,
    price-per-unit: uint,
    available: bool,
    donated: bool
})

(define-map food-distributions uint {
    id: uint,
    title: (string-ascii 256),
    description: (string-ascii 512),
    location: (string-ascii 128),
    organizer: principal,
    target-beneficiaries: uint,
    start-block: uint,
    end-block: uint,
    status: (string-ascii 32),
    total-food-distributed: uint,
    beneficiaries-served: uint,
    emergency-distribution: bool
})

(define-map food-requests uint {
    id: uint,
    requester: principal,
    food-category: (string-ascii 64),
    quantity-needed: uint,
    urgency-level: uint,
    reason: (string-ascii 512),
    location: (string-ascii 128),
    request-block: uint,
    approved: bool,
    fulfilled: bool,
    approved-by: (optional principal)
})

(define-map distribution-assignments {distribution-id: uint, food-id: uint} {
    quantity-assigned: uint,
    assigned-block: uint,
    distributed: bool
})

(define-map beneficiary-records {beneficiary: principal, distribution-id: uint} {
    quantity-received: uint,
    food-items: (list 10 uint),
    received-block: uint,
    satisfaction-rating: uint
})

(define-map food-donations uint {
    donor: principal,
    food-id: uint,
    quantity-donated: uint,
    donation-value: uint,
    donation-block: uint,
    tax-deductible: bool
})

(define-data-var next-donation-id uint u1)

(define-public (register-participant 
    (name (string-ascii 256))
    (participant-type (string-ascii 32))
    (location (string-ascii 128))
    (contact-info (string-ascii 128))
)
    (let ((participant-id (var-get next-participant-id)))
        (asserts! (is-none (map-get? food-participants tx-sender)) err-already-registered)
        (try! (stx-transfer? (var-get registration-fee) tx-sender (as-contract tx-sender)))
        (map-set food-participants tx-sender {
            id: participant-id,
            name: name,
            participant-type: participant-type,
            location: location,
            contact-info: contact-info,
            verified: false,
            reputation: u100,
            join-block: stacks-block-height,
            active: true,
            donations-made: u0,
            distributions-completed: u0
        })
        (var-set next-participant-id (+ participant-id u1))
        (var-set total-participants (+ (var-get total-participants) u1))
        (ok participant-id)
    )
)

(define-public (add-food-item 
    (name (string-ascii 256))
    (category (string-ascii 64))
    (quantity uint)
    (unit (string-ascii 32))
    (expiry-blocks uint)
    (location (string-ascii 128))
    (nutritional-value uint)
    (price-per-unit uint)
)
    (let ((food-id (var-get next-food-item-id)))
        (asserts! (is-some (map-get? food-participants tx-sender)) err-not-registered)
        (asserts! (> quantity u0) err-invalid-amount)
        (map-set food-inventory food-id {
            id: food-id,
            name: name,
            category: category,
            quantity: quantity,
            unit: unit,
            expiry-block: (+ stacks-block-height expiry-blocks),
            supplier: tx-sender,
            location: location,
            nutritional-value: nutritional-value,
            price-per-unit: price-per-unit,
            available: true,
            donated: false
        })
        (var-set next-food-item-id (+ food-id u1))
        (var-set total-food-items (+ (var-get total-food-items) u1))
        (ok food-id)
    )
)

(define-public (create-food-distribution 
    (title (string-ascii 256))
    (description (string-ascii 512))
    (location (string-ascii 128))
    (target-beneficiaries uint)
    (duration-blocks uint)
    (emergency-distribution bool)
)
    (let ((distribution-id (var-get next-distribution-id)))
        (asserts! (is-some (map-get? food-participants tx-sender)) err-not-registered)
        (asserts! (> target-beneficiaries u0) err-invalid-amount)
        (map-set food-distributions distribution-id {
            id: distribution-id,
            title: title,
            description: description,
            location: location,
            organizer: tx-sender,
            target-beneficiaries: target-beneficiaries,
            start-block: stacks-block-height,
            end-block: (+ stacks-block-height duration-blocks),
            status: "active",
            total-food-distributed: u0,
            beneficiaries-served: u0,
            emergency-distribution: emergency-distribution
        })
        (var-set next-distribution-id (+ distribution-id u1))
        (ok distribution-id)
    )
)

(define-public (assign-food-to-distribution (distribution-id uint) (food-id uint) (quantity-assigned uint))
    (let ((distribution (unwrap! (map-get? food-distributions distribution-id) err-distribution-not-found))
          (food-item (unwrap! (map-get? food-inventory food-id) err-food-not-found))
          (participant (unwrap! (map-get? food-participants tx-sender) err-not-registered)))
        (asserts! (is-eq tx-sender (get organizer distribution)) err-unauthorized)
        (asserts! (get available food-item) err-food-not-found)
        (asserts! (<= quantity-assigned (get quantity food-item)) err-invalid-amount)
        (asserts! (> (get expiry-block food-item) stacks-block-height) err-expired-food)
        (map-set distribution-assignments {distribution-id: distribution-id, food-id: food-id} {
            quantity-assigned: quantity-assigned,
            assigned-block: stacks-block-height,
            distributed: false
        })
        (map-set food-inventory food-id (merge food-item {
            quantity: (- (get quantity food-item) quantity-assigned)
        }))
        (ok true)
    )
)

(define-public (distribute-food-to-beneficiary 
    (distribution-id uint) 
    (beneficiary principal) 
    (food-items (list 10 uint))
    (total-quantity uint)
)
    (let ((distribution (unwrap! (map-get? food-distributions distribution-id) err-distribution-not-found))
          (participant (unwrap! (map-get? food-participants tx-sender) err-not-registered)))
        (asserts! (is-eq tx-sender (get organizer distribution)) err-unauthorized)
        (asserts! (is-eq (get status distribution) "active") err-invalid-status)
        (asserts! (is-some (map-get? food-participants beneficiary)) err-not-registered)
        (map-set beneficiary-records {beneficiary: beneficiary, distribution-id: distribution-id} {
            quantity-received: total-quantity,
            food-items: food-items,
            received-block: stacks-block-height,
            satisfaction-rating: u0
        })
        (map-set food-distributions distribution-id (merge distribution {
            total-food-distributed: (+ (get total-food-distributed distribution) total-quantity),
            beneficiaries-served: (+ (get beneficiaries-served distribution) u1)
        }))
        (let ((organizer (unwrap! (map-get? food-participants tx-sender) err-not-registered)))
            (map-set food-participants tx-sender (merge organizer {
                distributions-completed: (+ (get distributions-completed organizer) u1),
                reputation: (+ (get reputation organizer) u10)
            }))
        )
        (ok true)
    )
)

(define-public (create-food-request 
    (food-category (string-ascii 64))
    (quantity-needed uint)
    (urgency-level uint)
    (reason (string-ascii 512))
    (location (string-ascii 128))
)
    (let ((request-id (var-get next-request-id)))
        (asserts! (is-some (map-get? food-participants tx-sender)) err-not-registered)
        (asserts! (> quantity-needed u0) err-invalid-amount)
        (asserts! (<= urgency-level u5) err-invalid-status)
        (map-set food-requests request-id {
            id: request-id,
            requester: tx-sender,
            food-category: food-category,
            quantity-needed: quantity-needed,
            urgency-level: urgency-level,
            reason: reason,
            location: location,
            request-block: stacks-block-height,
            approved: false,
            fulfilled: false,
            approved-by: none
        })
        (var-set next-request-id (+ request-id u1))
        (ok request-id)
    )
)

(define-public (approve-food-request (request-id uint))
    (let ((request (unwrap! (map-get? food-requests request-id) err-request-not-found)))
        (asserts! (is-some (map-get? food-participants tx-sender)) err-not-registered)
        (asserts! (not (get approved request)) err-already-approved)
        (map-set food-requests request-id (merge request {
            approved: true,
            approved-by: (some tx-sender)
        }))
        (ok request-id)
    )
)

(define-public (donate-food (food-id uint) (quantity-donated uint) (tax-deductible bool))
    (let ((food-item (unwrap! (map-get? food-inventory food-id) err-food-not-found))
          (donor (unwrap! (map-get? food-participants tx-sender) err-not-registered))
          (donation-id (var-get next-donation-id)))
        (asserts! (is-eq tx-sender (get supplier food-item)) err-unauthorized)
        (asserts! (<= quantity-donated (get quantity food-item)) err-invalid-amount)
        (map-set food-donations donation-id {
            donor: tx-sender,
            food-id: food-id,
            quantity-donated: quantity-donated,
            donation-value: (* quantity-donated (get price-per-unit food-item)),
            donation-block: stacks-block-height,
            tax-deductible: tax-deductible
        })
        (map-set food-inventory food-id (merge food-item {
            donated: true,
            available: true
        }))
        (map-set food-participants tx-sender (merge donor {
            donations-made: (+ (get donations-made donor) u1),
            reputation: (+ (get reputation donor) u20)
        }))
        (var-set next-donation-id (+ donation-id u1))
        (ok donation-id)
    )
)

(define-public (rate-distribution (distribution-id uint) (rating uint))
    (let ((distribution (unwrap! (map-get? food-distributions distribution-id) err-distribution-not-found))
          (beneficiary-record (unwrap! (map-get? beneficiary-records {beneficiary: tx-sender, distribution-id: distribution-id}) err-distribution-not-found)))
        (asserts! (<= rating u10) err-invalid-status)
        (map-set beneficiary-records {beneficiary: tx-sender, distribution-id: distribution-id} (merge beneficiary-record {
            satisfaction-rating: rating
        }))
        (ok rating)
    )
)

(define-public (complete-distribution (distribution-id uint))
    (let ((distribution (unwrap! (map-get? food-distributions distribution-id) err-distribution-not-found)))
        (asserts! (is-eq tx-sender (get organizer distribution)) err-unauthorized)
        (asserts! (is-eq (get status distribution) "active") err-invalid-status)
        (map-set food-distributions distribution-id (merge distribution {
            status: "completed"
        }))
        (ok distribution-id)
    )
)

(define-public (verify-participant (participant-principal principal))
    (let ((participant (unwrap! (map-get? food-participants participant-principal) err-not-registered)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set food-participants participant-principal (merge participant {
            verified: true,
            reputation: (+ (get reputation participant) u50)
        }))
        (ok true)
    )
)

(define-public (deactivate-participant (participant-principal principal))
    (let ((participant (unwrap! (map-get? food-participants participant-principal) err-not-registered)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set food-participants participant-principal (merge participant {active: false}))
        (ok true)
    )
)

(define-read-only (get-participant (participant-principal principal))
    (map-get? food-participants participant-principal)
)

(define-read-only (get-food-item (food-id uint))
    (map-get? food-inventory food-id)
)

(define-read-only (get-distribution (distribution-id uint))
    (map-get? food-distributions distribution-id)
)

(define-read-only (get-food-request (request-id uint))
    (map-get? food-requests request-id)
)

(define-read-only (get-beneficiary-record (beneficiary principal) (distribution-id uint))
    (map-get? beneficiary-records {beneficiary: beneficiary, distribution-id: distribution-id})
)

(define-read-only (get-food-donation (donation-id uint))
    (map-get? food-donations donation-id)
)

(define-read-only (get-platform-stats)
    (ok {
        total-participants: (var-get total-participants),
        total-food-items: (var-get total-food-items),
        registration-fee: (var-get registration-fee),
        emergency-threshold: (var-get emergency-threshold),
        total-distributions: (- (var-get next-distribution-id) u1),
        total-requests: (- (var-get next-request-id) u1),
        total-donations: (- (var-get next-donation-id) u1)
    })
)

(define-read-only (check-food-expiry (food-id uint))
    (match (map-get? food-inventory food-id)
        food-item 
            (if (> stacks-block-height (get expiry-block food-item))
                (ok false)
                (ok true)
            )
        err-food-not-found
    )
)

(define-read-only (get-available-food-by-category (category (string-ascii 64)))
    (ok category)
)