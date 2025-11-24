# Ledgr

**Decentralized billing protocol secured by Bitcoin**

Ledgr is a smart contract platform for managing bills, payments, and accounts receivable on the Stacks blockchain. Create entries, track settlements, and maintain transparent financial records—all secured by Bitcoin's immutable ledger.

## 🚀 Features

- **Create Entries**: Generate billing entries with amounts, descriptions, and expiration dates
- **Bitcoin Security**: Leverage Bitcoin's security through Stacks Layer 2
- **Instant Settlement**: Fast transaction finality with smart contract automation
- **Debtor Assignment**: Optional debtor specification for targeted billing
- **Entry Tracking**: Monitor open, settled, and voided entries in real-time
- **Expiry Management**: Automatic expiration enforcement with extension capabilities
- **Void Control**: Creditors can void outstanding entries when needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract toolkit
- [Node.js](https://nodejs.org/) (v16 or later)
- [Stacks Wallet](https://www.hiro.so/wallet) for blockchain interactions

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/GiftONUG/ledgr.git
cd ledgr

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Execute test suite
clarinet test

# Validate contract syntax
clarinet check

# Launch interactive console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `create-entry`
Create a new billing entry with specified parameters.

```clarity
(contract-call? .ledgr create-entry 
  u3000000  ;; balance in microSTX (3 STX = 3,000,000 microSTX)
  "Design services - Q4 2024"  ;; description
  u1500  ;; expires (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional debtor
```

#### `settle-entry`
Settle an open entry by transferring STX to the creditor.

```clarity
(contract-call? .ledgr settle-entry u1)  ;; entry-id
```

#### `void-entry`
Void an open entry (creditor only).

```clarity
(contract-call? .ledgr void-entry u1)  ;; entry-id
```

#### `extend-expiry`
Update the expiration date of an open entry (creditor only).

```clarity
(contract-call? .ledgr extend-expiry u1 u2000)  ;; entry-id, new-expires
```

### Read-Only Functions

#### `get-entry`
Retrieve complete entry information by ID.

```clarity
(contract-call? .ledgr get-entry u1)
```

#### `is-settled`
Check settlement status of an entry.

```clarity
(contract-call? .ledgr is-settled u1)
```

#### `is-expired`
Verify if an entry has passed its expiration date.

```clarity
(contract-call? .ledgr is-expired u1)
```

## 🏗️ Architecture

Ledgr is built on three foundational layers:

1. **Smart Contract Core** (`ledgr.clar`) - On-chain billing logic and state management
2. **Web Interface** (Coming Soon) - React-based dashboard for entry management
3. **Backend Infrastructure** (Coming Soon) - Notification services and analytics engine

### Data Structure

Each entry contains:
- Creditor address (principal)
- Optional debtor address (principal)
- Balance in microSTX (uint)
- Description (string)
- Status (open/settled/voided)
- Creation block height
- Expiration block height
- Settlement timestamp and settler details

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet configuration
clarinet deployments generate --testnet

# Deploy to testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet configuration
clarinet deployments generate --mainnet

# Deploy to mainnet (ensure adequate STX balance)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Freelance Billing**: Independent contractors can bill clients with blockchain records
- **SaaS Subscriptions**: Software companies can issue recurring billing entries
- **Professional Services**: Consultants and agencies can manage accounts receivable
- **Small Business**: Retailers and service providers can track customer payments
- **International Transactions**: Accept cross-border payments without intermediaries
- **Rental Management**: Property owners can issue monthly rent entries
- **B2B Payments**: Business transactions with transparent payment histories

## 🔐 Security

- Smart contract-enforced payment processing eliminates counterparty risk
- Atomic STX transfers ensure secure on-chain fund movement
- Role-based access controls limit entry modifications to authorized parties
- Expiration logic prevents acceptance of outdated entries
- All transactions permanently recorded on Bitcoin-secured blockchain
- No custodial risk—funds transfer directly between parties

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] Web-based dashboard for entry management
- [ ] Email and webhook notifications
- [ ] Customizable entry templates with branding
- [ ] Multi-currency conversion and display
- [ ] sBTC integration for native Bitcoin settlements
- [ ] Mobile applications (iOS and Android)
- [ ] RESTful API for third-party integrations
- [ ] Recurring billing automation
- [ ] Comprehensive analytics and reporting dashboard
- [ ] Bulk entry creation and batch operations
- [ ] Payment plan support with installments
- [ ] Multi-signature approval workflows
- [ ] Late fee calculation and enforcement
