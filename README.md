# AcquisitionDAO

A decentralized autonomous organization (DAO) smart contract for managing acquisition governance on the Stacks blockchain. This contract enables transparent provider evaluation, competitive bidding, reputation-based qualification, and multi-signature approval for contract awards.

## Overview

AcquisitionDAO provides a complete framework for organizations to manage procurement and service provider selection through on-chain governance. The system combines transparent bidding processes with reputation scoring and multi-signature approval mechanisms to ensure fair and accountable contract awards.

## Features

### Core Capabilities

- **Proposal Management**: Create and manage acquisition proposals with defined budgets and requirements
- **Transparent Bidding**: Open bidding process allowing qualified providers to submit competitive proposals
- **Reputation System**: Track and enforce provider reputation scores (0-100 scale) for quality assurance
- **Multi-Signature Approval**: Configurable approval threshold requiring multiple governance members to approve contract awards
- **Status Tracking**: Clear proposal lifecycle management (Open, Voting, Awarded, Cancelled)
- **Governance Control**: Role-based access control for proposal creation and voting rights
- **Bid Validation**: Automatic enforcement of reputation requirements and duplicate bid prevention

### Security Features

- Owner-only administrative functions
- Governance member authorization checks
- Duplicate vote prevention
- Status transition validation
- Reputation threshold enforcement

## Technical Specifications

### Blockchain Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest

### Contract Architecture

#### Data Structures

**Proposals**
```clarity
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
```

**Bids**
```clarity
{
    amount: uint,
    timeline: uint,
    description: (string-ascii 300),
    submitted-at: uint
}
```

#### Status Values

- `STATUS-OPEN (u1)`: Proposal accepting bids
- `STATUS-VOTING (u2)`: Bidding closed, governance voting on bids
- `STATUS-AWARDED (u3)`: Contract awarded to winning provider
- `STATUS-CANCELLED (u4)`: Proposal cancelled

#### Configuration Parameters

- **Required Approvals**: Default 3 (configurable)
- **Minimum Reputation Score**: Default 50 (configurable, max 100)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for testing and deployment scripts)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AcquisitionDAO
```

2. Install Clarinet (if not already installed):
```bash
curl -L https://github.com/hirosystems/clarinet/releases/latest/download/clarinet-linux-x64.tar.gz | tar xz
```

3. Navigate to the contract directory:
```bash
cd AcquisitionDAO_contract
```

4. Check the project configuration:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### For Contract Administrators

#### 1. Add Governance Members

```clarity
;; Add a new governance member (owner only)
(contract-call? .AcquisitionDAO add-governance-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 2. Configure Approval Threshold

```clarity
;; Set required approvals to 5 (owner only)
(contract-call? .AcquisitionDAO set-required-approvals u5)
```

#### 3. Set Minimum Reputation

```clarity
;; Set minimum reputation score to 60 (owner only)
(contract-call? .AcquisitionDAO set-min-reputation u60)
```

### For Governance Members

#### 1. Update Provider Reputation

```clarity
;; Update a provider's reputation score (governance only)
(contract-call? .AcquisitionDAO update-reputation
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u85)
```

#### 2. Create Acquisition Proposal

```clarity
;; Create a new acquisition proposal (governance only)
(contract-call? .AcquisitionDAO create-proposal
    "Website Redesign Project"
    "Looking for experienced web development team to redesign company website with modern UI/UX"
    u50000)
```

#### 3. Close Bidding Period

```clarity
;; Move proposal to voting status (governance only)
(contract-call? .AcquisitionDAO close-bidding u1)
```

#### 4. Approve a Bid

```clarity
;; Approve a specific provider's bid (governance only)
(contract-call? .AcquisitionDAO approve-bid
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 5. Cancel a Proposal

```clarity
;; Cancel an active proposal (creator or governance)
(contract-call? .AcquisitionDAO cancel-proposal u1)
```

### For Service Providers

#### 1. Submit a Bid

```clarity
;; Submit bid for proposal (requires minimum reputation)
(contract-call? .AcquisitionDAO submit-bid
    u1                                          ;; proposal-id
    u45000                                      ;; amount
    u90                                         ;; timeline (days)
    "Experienced team with 5+ years in web development")
```

### Read-Only Functions (Queries)

#### 1. Get Proposal Details

```clarity
;; View proposal information
(contract-call? .AcquisitionDAO get-proposal u1)
```

#### 2. Check Provider Reputation

```clarity
;; Check a provider's reputation score
(contract-call? .AcquisitionDAO get-reputation 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 3. View Bid Details

```clarity
;; Get bid information for a specific provider and proposal
(contract-call? .AcquisitionDAO get-bid
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 4. Check Approval Count

```clarity
;; Get number of approvals for a bid
(contract-call? .AcquisitionDAO get-approval-count
    u1
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 5. Verify Governance Membership

```clarity
;; Check if address is a governance member
(contract-call? .AcquisitionDAO is-governance-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Administrative Functions (Owner Only)

#### `add-governance-member`
Adds a new governance member with voting and proposal creation rights.

**Parameters:**
- `member` (principal): Address to add as governance member

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not contract owner

---

#### `remove-governance-member`
Removes a governance member's voting and proposal creation rights.

**Parameters:**
- `member` (principal): Address to remove from governance

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not contract owner

---

#### `set-required-approvals`
Updates the number of governance approvals required to award a contract.

**Parameters:**
- `new-threshold` (uint): New approval threshold

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not contract owner

---

#### `set-min-reputation`
Updates the minimum reputation score required for providers to submit bids.

**Parameters:**
- `new-score` (uint): New minimum score (0-100)

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Caller is not contract owner
- `err-invalid-reputation (u109)`: Score exceeds 100

---

### Governance Functions

#### `update-reputation`
Updates a provider's reputation score.

**Parameters:**
- `provider` (principal): Provider address
- `new-score` (uint): New reputation score (0-100)

**Returns:** `(response bool uint)`

**Errors:**
- `err-unauthorized (u102)`: Caller is not governance member
- `err-invalid-reputation (u109)`: Score exceeds 100

---

#### `create-proposal`
Creates a new acquisition proposal open for bidding.

**Parameters:**
- `title` (string-ascii 100): Proposal title
- `description` (string-ascii 500): Detailed description
- `budget` (uint): Budget allocation

**Returns:** `(response uint uint)` - Returns proposal ID

**Errors:**
- `err-unauthorized (u102)`: Caller is not governance member

---

#### `close-bidding`
Closes the bidding period and moves proposal to voting status.

**Parameters:**
- `proposal-id` (uint): ID of proposal to close

**Returns:** `(response bool uint)`

**Errors:**
- `err-unauthorized (u102)`: Caller is not governance member
- `err-not-found (u101)`: Proposal does not exist
- `err-invalid-status (u104)`: Proposal not in OPEN status

---

#### `approve-bid`
Casts an approval vote for a provider's bid. Automatically awards contract if approval threshold is reached.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `provider` (principal): Provider address

**Returns:** `(response {awarded: bool} uint)`

**Errors:**
- `err-unauthorized (u102)`: Caller is not governance member
- `err-not-found (u101)`: Proposal or bid does not exist
- `err-invalid-status (u104)`: Proposal not in VOTING status
- `err-already-voted (u106)`: Caller has already voted for this bid

---

#### `cancel-proposal`
Cancels an active proposal. Can be called by proposal creator or any governance member.

**Parameters:**
- `proposal-id` (uint): ID of proposal to cancel

**Returns:** `(response bool uint)`

**Errors:**
- `err-unauthorized (u102)`: Caller is not creator or governance member
- `err-not-found (u101)`: Proposal does not exist
- `err-invalid-status (u104)`: Proposal already awarded or cancelled

---

### Provider Functions

#### `submit-bid`
Submits a bid for an open proposal. Requires minimum reputation score.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `amount` (uint): Bid amount
- `timeline` (uint): Estimated completion timeline
- `description` (string-ascii 300): Bid description

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Proposal does not exist
- `err-bid-closed (u108)`: Proposal not accepting bids
- `err-invalid-reputation (u109)`: Provider reputation below minimum
- `err-already-bid (u107)`: Provider already submitted bid for this proposal

---

### Read-Only Functions

#### `get-proposal`
Retrieves proposal details.

**Parameters:**
- `proposal-id` (uint): Proposal ID

**Returns:** `(optional {proposal-data})`

---

#### `get-bid`
Retrieves bid details for a specific provider and proposal.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `provider` (principal): Provider address

**Returns:** `(optional {bid-data})`

---

#### `get-reputation`
Returns provider's reputation score.

**Parameters:**
- `provider` (principal): Provider address

**Returns:** `uint` - Reputation score (0 if not set)

---

#### `is-governance-member`
Checks if an address has governance membership.

**Parameters:**
- `address` (principal): Address to check

**Returns:** `bool`

---

#### `get-approval-count`
Returns number of approvals received for a specific bid.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `provider` (principal): Provider address

**Returns:** `uint` - Number of approvals

---

#### `has-approved`
Checks if a governance member has approved a specific bid.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `provider` (principal): Provider address
- `voter` (principal): Governance member address

**Returns:** `bool`

---

#### `get-required-approvals`
Returns the current approval threshold.

**Returns:** `uint`

---

#### `get-min-reputation`
Returns the current minimum reputation score required for bidding.

**Returns:** `uint`

---

#### `has-bid`
Checks if a provider has submitted a bid for a proposal.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `provider` (principal): Provider address

**Returns:** `bool`

---

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .AcquisitionDAO add-governance-member tx-sender)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p testnet
```

3. Verify deployment:
```bash
clarinet deployments check -p testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Initialize governance:
```bash
# Add initial governance members
# Configure approval threshold
# Set minimum reputation requirements
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Requested resource does not exist |
| u102 | err-unauthorized | Caller lacks required permissions |
| u103 | err-already-exists | Resource already exists |
| u104 | err-invalid-status | Invalid status for requested operation |
| u105 | err-insufficient-approvals | Not enough approvals to complete action |
| u106 | err-already-voted | Governance member already voted |
| u107 | err-already-bid | Provider already submitted bid |
| u108 | err-bid-closed | Proposal not accepting bids |
| u109 | err-invalid-reputation | Invalid reputation score (must be 0-100) |

## Workflow Example

### Complete Acquisition Process

1. **Initialization** (Contract Owner)
   - Add governance members
   - Set approval threshold (e.g., 3)
   - Set minimum reputation (e.g., 50)

2. **Provider Registration** (Governance)
   - Update reputation scores for qualified providers

3. **Proposal Creation** (Governance Member)
   - Create acquisition proposal with budget and requirements
   - Proposal enters OPEN status

4. **Bidding Phase** (Service Providers)
   - Qualified providers (reputation >= minimum) submit bids
   - Each provider can submit one bid per proposal

5. **Close Bidding** (Governance Member)
   - Close bidding period
   - Proposal moves to VOTING status

6. **Evaluation and Approval** (Governance Members)
   - Review submitted bids
   - Cast approval votes for preferred providers
   - Contract automatically awarded when threshold reached

7. **Award Execution**
   - Proposal status updates to AWARDED
   - Winning provider recorded on-chain
   - Off-chain execution begins based on smart contract record

## Security Notes

### Access Control

- **Owner Privileges**: Only contract deployer can manage governance membership and system parameters
- **Governance Privileges**: Only governance members can create proposals, update reputations, and vote
- **Provider Restrictions**: Reputation requirements prevent unqualified bidders

### Best Practices

1. **Multi-Signature Security**: Set approval threshold based on governance size (recommend 50-60% of members)
2. **Reputation Management**: Regularly update provider reputations based on performance
3. **Proposal Review**: Thoroughly review all proposals before closing bidding
4. **Vote Independence**: Governance members should evaluate bids independently
5. **Audit Trail**: All actions are recorded on-chain for transparency and accountability

### Known Limitations

- No built-in dispute resolution mechanism
- Reputation updates are manual and require governance action
- No automatic reputation decay or time-based adjustments
- Bid amendments not supported after submission
- No partial approvals or conditional awards

### Auditing

This contract has not undergone a formal security audit. Users should:
- Review all code thoroughly before mainnet deployment
- Test extensively on devnet and testnet
- Consider engaging professional audit services for production use
- Monitor contract interactions and governance activities

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project is provided as-is for educational and development purposes. Review and modify according to your specific requirements and legal considerations.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation and contract code
- Test thoroughly in development environments before production use

## Version History

- **v1.0.0**: Initial release with core acquisition governance functionality
  - Proposal management
  - Transparent bidding
  - Reputation system
  - Multi-signature approval
  - Status tracking
