;; Emergency Procurement Coordination Contract
;; Rapidly sources medical supplies during health crises

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ORDER-NOT-FOUND (err u201))
(define-constant ERR-INVALID-QUANTITY (err u202))
(define-constant ERR-INVALID-PRICE (err u203))
(define-constant ERR-ORDER-ALREADY-FULFILLED (err u204))
(define-constant ERR-SUPPLIER-NOT-FOUND (err u205))

;; Order Status Constants
(define-constant STATUS-PENDING u1)
(define-constant STATUS-APPROVED u2)
(define-constant STATUS-IN-PROGRESS u3)
(define-constant STATUS-DELIVERED u4)
(define-constant STATUS-CANCELLED u5)

;; Data Variables
(define-data-var next-order-id uint u1)
(define-data-var emergency-mode bool false)

;; Data Maps
(define-map procurement-orders
  { order-id: uint }
  {
    supply-type: (string-ascii 50),
    quantity: uint,
    supplier: (string-ascii 100),
    price-per-unit: uint,
    total-price: uint,
    status: uint,
    priority-level: uint,
    requested-by: principal,
    approved-by: (optional principal),
    created-at: uint,
    delivery-deadline: uint
  }
)

(define-map suppliers
  { supplier-name: (string-ascii 100) }
  {
    contact-info: (string-ascii 200),
    reliability-score: uint,
    total-orders: uint,
    successful-deliveries: uint,
    average-delivery-time: uint,
    is-emergency-approved: bool
  }
)

(define-map emergency-requests
  { request-id: uint }
  {
    supply-type: (string-ascii 50),
    urgency-level: uint,
    requested-quantity: uint,
    requesting-facility: (string-ascii 100),
    justification: (string-ascii 500),
    status: uint,
    created-at: uint
  }
)

;; Authorization map
(define-map authorized-procurement-officers principal bool)
(define-map authorized-approvers principal bool)

;; Private Functions
(define-private (is-procurement-officer (user principal))
  (or
    (is-eq user CONTRACT-OWNER)
    (default-to false (map-get? authorized-procurement-officers user))
  )
)

(define-private (is-approver (user principal))
  (or
    (is-eq user CONTRACT-OWNER)
    (default-to false (map-get? authorized-approvers user))
  )
)

(define-private (calculate-total-price (quantity uint) (price-per-unit uint))
  (* quantity price-per-unit)
)

;; Public Functions

;; Emergency mode controls
(define-public (activate-emergency-mode)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set emergency-mode true)
    (ok true)
  )
)

(define-public (deactivate-emergency-mode)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set emergency-mode false)
    (ok true)
  )
)

;; Add authorized users
(define-public (add-procurement-officer (officer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-procurement-officers officer true))
  )
)

(define-public (add-approver (approver principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-approvers approver true))
  )
)

;; Register supplier
(define-public (register-supplier
  (supplier-name (string-ascii 100))
  (contact-info (string-ascii 200))
  (is-emergency-approved bool))
  (begin
    (asserts! (is-procurement-officer tx-sender) ERR-NOT-AUTHORIZED)
    (map-set suppliers
      { supplier-name: supplier-name }
      {
        contact-info: contact-info,
        reliability-score: u100,
        total-orders: u0,
        successful-deliveries: u0,
        average-delivery-time: u0,
        is-emergency-approved: is-emergency-approved
      }
    )
    (ok true)
  )
)

;; Create procurement order
(define-public (create-procurement-order
  (supply-type (string-ascii 50))
  (quantity uint)
  (supplier (string-ascii 100))
  (price-per-unit uint)
  (priority-level uint)
  (delivery-deadline uint))
  (let
    (
      (order-id (var-get next-order-id))
      (total-price (calculate-total-price quantity price-per-unit))
      (supplier-data (unwrap! (map-get? suppliers { supplier-name: supplier }) ERR-SUPPLIER-NOT-FOUND))
    )
    (asserts! (is-procurement-officer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (> price-per-unit u0) ERR-INVALID-PRICE)
    (asserts! (> delivery-deadline block-height) ERR-INVALID-PRICE)

    ;; In emergency mode, only emergency-approved suppliers allowed
    (asserts! (or (not (var-get emergency-mode)) (get is-emergency-approved supplier-data)) ERR-NOT-AUTHORIZED)

    (map-set procurement-orders
      { order-id: order-id }
      {
        supply-type: supply-type,
        quantity: quantity,
        supplier: supplier,
        price-per-unit: price-per-unit,
        total-price: total-price,
        status: STATUS-PENDING,
        priority-level: priority-level,
        requested-by: tx-sender,
        approved-by: none,
        created-at: block-height,
        delivery-deadline: delivery-deadline
      }
    )

    ;; Update supplier stats
    (map-set suppliers
      { supplier-name: supplier }
      (merge supplier-data { total-orders: (+ (get total-orders supplier-data) u1) })
    )

    (var-set next-order-id (+ order-id u1))
    (ok order-id)
  )
)

;; Approve procurement order
(define-public (approve-order (order-id uint))
  (let
    (
      (order-data (unwrap! (map-get? procurement-orders { order-id: order-id }) ERR-ORDER-NOT-FOUND))
    )
    (asserts! (is-approver tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status order-data) STATUS-PENDING) ERR-ORDER-ALREADY-FULFILLED)

    (map-set procurement-orders
      { order-id: order-id }
      (merge order-data
        {
          status: STATUS-APPROVED,
          approved-by: (some tx-sender)
        })
    )
    (ok true)
  )
)

;; Update order status
(define-public (update-order-status (order-id uint) (new-status uint))
  (let
    (
      (order-data (unwrap! (map-get? procurement-orders { order-id: order-id }) ERR-ORDER-NOT-FOUND))
      (supplier-name (get supplier order-data))
      (supplier-data (unwrap-panic (map-get? suppliers { supplier-name: supplier-name })))
    )
    (asserts! (is-procurement-officer tx-sender) ERR-NOT-AUTHORIZED)

    (map-set procurement-orders
      { order-id: order-id }
      (merge order-data { status: new-status })
    )

    ;; If delivered, update supplier success rate
    (if (is-eq new-status STATUS-DELIVERED)
      (map-set suppliers
        { supplier-name: supplier-name }
        (merge supplier-data
          { successful-deliveries: (+ (get successful-deliveries supplier-data) u1) })
      )
      true
    )

    (ok true)
  )
)

;; Create emergency request
(define-public (create-emergency-request
  (supply-type (string-ascii 50))
  (urgency-level uint)
  (requested-quantity uint)
  (requesting-facility (string-ascii 100))
  (justification (string-ascii 500)))
  (let
    (
      (request-id (var-get next-order-id))
    )
    (asserts! (is-procurement-officer tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> requested-quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (<= urgency-level u5) ERR-INVALID-QUANTITY)

    (map-set emergency-requests
      { request-id: request-id }
      {
        supply-type: supply-type,
        urgency-level: urgency-level,
        requested-quantity: requested-quantity,
        requesting-facility: requesting-facility,
        justification: justification,
        status: STATUS-PENDING,
        created-at: block-height
      }
    )

    (ok request-id)
  )
)

;; Read-only Functions

;; Get order details
(define-read-only (get-order (order-id uint))
  (map-get? procurement-orders { order-id: order-id })
)

;; Get supplier information
(define-read-only (get-supplier (supplier-name (string-ascii 100)))
  (map-get? suppliers { supplier-name: supplier-name })
)

;; Get emergency request
(define-read-only (get-emergency-request (request-id uint))
  (map-get? emergency-requests { request-id: request-id })
)

;; Check if in emergency mode
(define-read-only (is-emergency-mode)
  (var-get emergency-mode)
)

;; Get supplier reliability score
(define-read-only (get-supplier-reliability (supplier-name (string-ascii 100)))
  (match (map-get? suppliers { supplier-name: supplier-name })
    supplier-data (get reliability-score supplier-data)
    u0
  )
)

;; Calculate supplier success rate
(define-read-only (get-supplier-success-rate (supplier-name (string-ascii 100)))
  (match (map-get? suppliers { supplier-name: supplier-name })
    supplier-data
      (if (> (get total-orders supplier-data) u0)
        (/ (* (get successful-deliveries supplier-data) u100) (get total-orders supplier-data))
        u0)
    u0
  )
)
