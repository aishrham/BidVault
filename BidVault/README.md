# BidVault - Quadratic Bidding Auction House

BidVault is a revolutionary smart contract-based auction system built on Stacks that implements quadratic bidding mechanics. Unlike traditional auctions where bidders only pay their bid amount, BidVault requires bidders to pay a premium calculated as the square of their bid value, creating a more strategic and fair bidding environment.

## 🚀 Key Features

- **Quadratic Bidding System**: Premium cost = bid² STX
- **Decentralized Auctions**: Anyone can create and manage auctions
- **Block-based Duration**: Auctions run for a specified number of blocks
- **One Bid Per Participant**: Each address can only bid once per auction
- **Transparent Tracking**: All bids and auction data are publicly viewable
- **Secure Fund Handling**: Premium payments are automatically transferred to the auction house

## 🔧 How It Works

### The Quadratic Premium Model

When you place a bid of `X STX`, you must pay `X² STX` as a premium to the auction house. This creates several interesting dynamics:

- **Strategic Bidding**: High bids become exponentially expensive
- **Fair Competition**: Wealthy participants can't easily dominate through brute force
- **Value Discovery**: True valuation is revealed through willingness to pay the premium
- **Revenue Generation**: The auction house collects premiums regardless of who wins

### Example Scenarios

| Bid Value | Premium Required | Total Cost |
|-----------|------------------|------------|
| 1 STX     | 1 STX           | 1 STX      |
| 5 STX     | 25 STX          | 25 STX     |
| 10 STX    | 100 STX         | 100 STX    |
| 20 STX    | 400 STX         | 400 STX    |

## 📋 Contract Functions

### Public Functions

#### `create-auction`
Creates a new auction with specified parameters.

```clarity
(create-auction (item-name (string-ascii 128)) (item-description (string-ascii 512)) (duration-blocks uint))
```

**Parameters:**
- `item-name`: Name of the item being auctioned (max 128 characters)
- `item-description`: Detailed description (max 512 characters)  
- `duration-blocks`: Number of blocks the auction will remain open

**Returns:** `(ok auction-id)` on success

**Requirements:**
- Item name must not be empty
- Duration must be greater than 0

#### `place-bid`
Places a bid on an active auction.

```clarity
(place-bid (auction-id uint) (bid-value uint))
```

**Parameters:**
- `auction-id`: ID of the auction to bid on
- `bid-value`: Your bid amount in STX

**Returns:** `(ok premium-paid)` on success

**Requirements:**
- Auction must exist and be open
- Bid value must be greater than 0
- You haven't already bid on this auction
- You must have sufficient STX balance for the premium (bid-value²)

#### `close-auction`
Closes an auction (only callable by the auctioneer).

```clarity
(close-auction (auction-id uint))
```

**Parameters:**
- `auction-id`: ID of the auction to close

**Returns:** `(ok true)` on success

**Requirements:**
- Must be called by the auction creator
- Auction must be currently open

### Read-Only Functions

#### `get-auction`
Retrieves complete auction information.

```clarity
(get-auction (auction-id uint))
```

**Returns:** Auction details including name, description, auctioneer, closing block, total bids, and status.

#### `get-bid`
Gets bid information for a specific bidder on an auction.

```clarity
(get-bid (auction-id uint) (bidder principal))
```

**Returns:** Bid details including bid value and premium paid.

#### `get-auction-bids`
Retrieves the total sum of all bid values for an auction.

```clarity
(get-auction-bids (auction-id uint))
```

#### `get-bid-premium`
Calculates the premium required for a given bid value.

```clarity
(get-bid-premium (bid-value uint))
```

**Returns:** `bid-value²`

#### `is-auction-bidding-active`
Checks if an auction is currently accepting bids.

```clarity
(is-auction-bidding-active (auction-id uint))
```

#### `get-auction-counter`
Returns the total number of auctions created.

#### `get-auction-house`
Returns the auction house address (contract deployer).

## 🔍 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u300 | `err-house-only` | Operation restricted to auction house |
| u301 | `err-item-not-found` | Auction does not exist |
| u302 | `err-item-exists` | Item already exists |
| u303 | `err-insufficient-funds` | Not enough STX for premium |
| u304 | `err-auction-ended` | Auction is closed or expired |
| u305 | `err-invalid-bid-value` | Bid value must be greater than 0 |
| u306 | `err-already-bidded` | Address has already bid on this auction |

## 🎯 Usage Examples

### Creating an Auction

```clarity
(contract-call? .bidvault create-auction 
  "Rare NFT Collection" 
  "Limited edition digital art piece with certificate of authenticity" 
  u1000) ;; Open for 1000 blocks
```

### Placing a Bid

```clarity
;; To bid 10 STX, you need 100 STX available for the premium
(contract-call? .bidvault place-bid u1 u10)
```

### Checking Auction Status

```clarity
(contract-call? .bidvault get-auction u1)
(contract-call? .bidvault is-auction-bidding-active u1)
```

## 🏗️ Architecture Overview

### Data Structures

**Auctions Map:**
- Key: `{ auction-id: uint }`
- Value: Complete auction metadata and status

**Bids Map:**
- Key: `{ auction-id: uint, bidder: principal }`
- Value: Individual bid details and premium paid

**Auction Totals Map:**
- Key: `{ auction-id: uint }`
- Value: Sum of all bid values for the auction

### Security Features

- **Single Bid Restriction**: Prevents spam and manipulation
- **Block Height Validation**: Ensures auctions close automatically
- **Balance Verification**: Confirms sufficient funds before accepting bids
- **Ownership Checks**: Only auctioneers can close their auctions
- **Immutable Records**: All bid and auction data is permanently stored

## 🚀 Getting Started

### Prerequisites

- Stacks wallet with STX balance
- Access to Stacks blockchain (mainnet/testnet)
- Clarity development environment (optional, for development)

### Deployment

1. Deploy the contract to Stacks blockchain
2. Note the contract address for interactions
3. Fund your wallet with sufficient STX for bidding

### Integration

```javascript
// Example using @stacks/transactions
import { makeContractCall, broadcastTransaction } from '@stacks/transactions';

const txOptions = {
  contractAddress: 'YOUR_CONTRACT_ADDRESS',
  contractName: 'bidvault',
  functionName: 'place-bid',
  functionArgs: [uintCV(1), uintCV(10)], // auction-id: 1, bid: 10 STX
  senderKey: 'YOUR_PRIVATE_KEY',
  network: 'testnet' // or 'mainnet'
};

const transaction = await makeContractCall(txOptions);
const broadcastResponse = await broadcastTransaction(transaction);
```

## 💡 Strategic Considerations

### For Bidders

- **Calculate Total Cost**: Remember you pay the premium (bid²), not just the bid
- **Strategic Timing**: Consider bidding patterns and auction duration
- **Value Assessment**: Ensure the item value justifies the premium cost
- **Competition Analysis**: Use read-only functions to analyze other bids

### For Auctioneers

- **Set Appropriate Duration**: Balance discovery time with urgency
- **Clear Descriptions**: Better descriptions attract more serious bidders
- **Premium Revenue**: You don't receive premiums - they go to the auction house
- **Closing Strategy**: You control when to close your auction

## 🔮 Future Enhancements

Potential improvements and extensions:

- **Multi-tier Bidding**: Different premium structures for different auction types
- **Bid Withdrawal**: Mechanism for withdrawing bids with penalties
- **Auction Extensions**: Automatic extensions when bids are placed near closing
- **Reserve Prices**: Minimum bid thresholds
- **Escrow System**: Automated winner determination and item transfer
- **Reputation System**: Track auctioneer and bidder history