;; BidVault - Quadratic Bidding Auction House
;; An auction system where bid costs increase quadratically

;; Constants
(define-constant auction-house tx-sender)
(define-constant err-house-only (err u300))
(define-constant err-item-not-found (err u301))
(define-constant err-item-exists (err u302))
(define-constant err-insufficient-funds (err u303))
(define-constant err-auction-ended (err u304))
(define-constant err-invalid-bid-value (err u305))
(define-constant err-already-bidded (err u306))

;; Data Variables
(define-data-var auction-counter uint u0)

;; Data Maps
(define-map auctions
  { auction-id: uint }
  {
    item-name: (string-ascii 128),
    item-description: (string-ascii 512),
    auctioneer: principal,
    closing-block: uint,
    total-bids: uint,
    is-open: bool
  }
)

(define-map bids
  { auction-id: uint, bidder: principal }
  {
    bid-value: uint,
    premium-paid: uint
  }
)

(define-map auction-totals
  { auction-id: uint }
  { bid-sum: uint }
)

;; Private Functions
(define-private (calculate-bid-premium (bid-value uint))
  (* bid-value bid-value)
)

(define-private (is-auction-open (auction-id uint))
  (match (map-get? auctions { auction-id: auction-id })
    auction-data
    (and 
      (get is-open auction-data)
      (< burn-block-height (get closing-block auction-data))
    )
    false
  )
)

;; Public Functions

;; Create a new auction
(define-public (create-auction (item-name (string-ascii 128)) (item-description (string-ascii 512)) (duration-blocks uint))
  (let
    (
      (auction-id (+ (var-get auction-counter) u1))
      (closing-block (+ burn-block-height duration-blocks))
    )
    (asserts! (> (len item-name) u0) err-invalid-bid-value)
    (asserts! (> duration-blocks u0) err-invalid-bid-value)
    
    (map-set auctions
      { auction-id: auction-id }
      {
        item-name: item-name,
        item-description: item-description,
        auctioneer: tx-sender,
        closing-block: closing-block,
        total-bids: u0,
        is-open: true
      }
    )
    
    (map-set auction-totals
      { auction-id: auction-id }
      { bid-sum: u0 }
    )
    
    (var-set auction-counter auction-id)
    (ok auction-id)
  )
)

;; Place a bid on an auction
(define-public (place-bid (auction-id uint) (bid-value uint))
  (let
    (
      (premium (calculate-bid-premium bid-value))
      (existing-bid (map-get? bids { auction-id: auction-id, bidder: tx-sender }))
      (auction-data (unwrap! (map-get? auctions { auction-id: auction-id }) err-item-not-found))
    )
    (asserts! (> bid-value u0) err-invalid-bid-value)
    (asserts! (is-auction-open auction-id) err-auction-ended)
    (asserts! (is-none existing-bid) err-already-bidded)
    (asserts! (>= (stx-get-balance tx-sender) premium) err-insufficient-funds)
    
    ;; Transfer STX as premium for bid
    (try! (stx-transfer? premium tx-sender auction-house))
    
    ;; Record the bid
    (map-set bids
      { auction-id: auction-id, bidder: tx-sender }
      {
        bid-value: bid-value,
        premium-paid: premium
      }
    )
    
    ;; Update auction bid sum
    (match (map-get? auction-totals { auction-id: auction-id })
      current-bids
      (map-set auction-totals
        { auction-id: auction-id }
        { bid-sum: (+ (get bid-sum current-bids) bid-value) }
      )
      (map-set auction-totals
        { auction-id: auction-id }
        { bid-sum: bid-value }
      )
    )
    
    ;; Update total bids count in auction
    (map-set auctions
      { auction-id: auction-id }
      (merge auction-data { total-bids: (+ (get total-bids auction-data) bid-value) })
    )
    
    (ok premium)
  )
)

;; Close an auction (only auctioneer can close)
(define-public (close-auction (auction-id uint))
  (let
    (
      (auction-data (unwrap! (map-get? auctions { auction-id: auction-id }) err-item-not-found))
    )
    (asserts! (is-eq tx-sender (get auctioneer auction-data)) err-house-only)
    (asserts! (get is-open auction-data) err-item-not-found)
    
    (map-set auctions
      { auction-id: auction-id }
      (merge auction-data { is-open: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get auction details
(define-read-only (get-auction (auction-id uint))
  (map-get? auctions { auction-id: auction-id })
)

;; Get bid details for a bidder on an auction
(define-read-only (get-bid (auction-id uint) (bidder principal))
  (map-get? bids { auction-id: auction-id, bidder: bidder })
)

;; Get total bids for an auction
(define-read-only (get-auction-bids (auction-id uint))
  (map-get? auction-totals { auction-id: auction-id })
)

;; Get current auction counter
(define-read-only (get-auction-counter)
  (var-get auction-counter)
)

;; Calculate premium for a given bid value
(define-read-only (get-bid-premium (bid-value uint))
  (calculate-bid-premium bid-value)
)

;; Check if auction is accepting bids
(define-read-only (is-auction-bidding-active (auction-id uint))
  (is-auction-open auction-id)
)

;; Get auction house address
(define-read-only (get-auction-house)
  auction-house
)