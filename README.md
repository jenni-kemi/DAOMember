# DAOMember

DAOMember is a comprehensive address reputation system smart contract built on the Stacks blockchain. It provides a robust framework for tracking and managing DAO member contributions, participation, and reputation scores.

## Overview

This smart contract enables DAOs to implement a transparent, on-chain reputation system that tracks member contributions and participation in governance activities. The system automatically calculates reputation scores based on verified contributions and participation events, providing a reliable metric for member standing within the organization.

## Features

- **Member Registration**: Allow new members to join the DAO with an initial reputation score
- **Contribution Tracking**: Record and verify member contributions with customizable types and amounts
- **Participation Scoring**: Track participation in DAO activities and events
- **Reputation Management**: Automatic calculation and adjustment of member reputation scores
- **Admin Controls**: Multi-level admin system for managing members and verifying contributions
- **Member Status Management**: Activate/deactivate members and control DAO operations
- **Comprehensive Analytics**: Detailed member rankings and contract statistics
- **Security Features**: Role-based access control with owner and admin privileges

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Core Data Structures

#### Member Profile
```clarity
{
  reputation-score: uint,      // Current reputation score (0-1000)
  contribution-count: uint,    // Total number of contributions
  participation-count: uint,   // Total participation events
  total-rewards: uint,         // Total rewards earned
  join-block: uint,           // Block height when member joined
  last-activity: uint,        // Last activity block height
  is-active: bool             // Member active status
}
```

#### Contribution Record
```clarity
{
  contributor: principal,         // Member who made the contribution
  amount: uint,                  // Contribution amount
  contribution-type: string-ascii 64,  // Type of contribution
  block-height: uint,            // When contribution was recorded
  verified: bool                 // Admin verification status
}
```

#### Participation Event
```clarity
{
  member: principal,             // Participating member
  event-type: string-ascii 64,   // Type of participation event
  score-impact: uint,            // Reputation score impact
  block-height: uint             // When event was recorded
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (v16 or later)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DAOMember
```

2. Navigate to the contract directory:
```bash
cd DAOMember_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize the Contract

```clarity
;; Initialize the contract (owner only)
(contract-call? .DAOMember initialize)
```

### Register as a Member

```clarity
;; Register as a new DAO member
(contract-call? .DAOMember register-member)
```

### Record Contributions (Admin Only)

```clarity
;; Record a member's contribution
(contract-call? .DAOMember record-contribution
  'SP1234567890ABCDEF
  u100
  "code-contribution")
```

### Track Participation (Admin Only)

```clarity
;; Record member participation in an event
(contract-call? .DAOMember record-participation
  'SP1234567890ABCDEF
  "governance-vote"
  u25)
```

### Query Member Information

```clarity
;; Get complete member profile
(contract-call? .DAOMember get-member 'SP1234567890ABCDEF)

;; Get member reputation score only
(contract-call? .DAOMember get-reputation-score 'SP1234567890ABCDEF)

;; Check if address is an active member
(contract-call? .DAOMember is-active-member 'SP1234567890ABCDEF)
```

## Contract Functions Documentation

### Public Functions

#### Member Management
- `initialize()` - Initialize the contract (owner only)
- `register-member()` - Register as a new DAO member
- `deactivate-member(member)` - Deactivate a member (admin only)
- `reactivate-member(member)` - Reactivate a member (admin only)

#### Contribution & Participation
- `record-contribution(contributor, amount, type)` - Record a verified contribution (admin only)
- `record-participation(member, event-type, score-impact)` - Record participation event (admin only)
- `deduct-reputation(member, amount, reason)` - Deduct reputation for negative behavior (admin only)

#### Administration
- `add-admin(new-admin)` - Add a new admin (owner only)
- `remove-admin(admin)` - Remove an admin (owner only)
- `toggle-dao-status()` - Enable/disable DAO operations (owner only)

### Read-Only Functions

#### Member Queries
- `get-member(member)` - Get complete member information
- `get-reputation-score(member)` - Get member's reputation score
- `is-member(address)` - Check if address is a registered member
- `is-active-member(address)` - Check if member is active
- `is-admin(address)` - Check if address has admin privileges
- `get-member-ranking(member)` - Get member ranking information

#### Contract State
- `get-contract-stats()` - Get overall contract statistics
- `is-dao-active()` - Check if DAO operations are active
- `get-contribution(id)` - Get contribution details by ID
- `get-participation-event(id)` - Get participation event details by ID

### Constants

- `MIN_REPUTATION_SCORE`: 0
- `MAX_REPUTATION_SCORE`: 1000
- Initial member reputation score: 100
- Contribution scoring: 1 point per 10 units (max 50 points per contribution)

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .DAOMember initialize)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Thoroughly test on testnet before mainnet deployment
3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Considerations

### Access Control
- **Owner Controls**: Only the contract owner can add/remove admins and toggle DAO status
- **Admin Controls**: Only admins can record contributions, participation, and manage member status
- **Self-Registration**: Anyone can register as a member when DAO is active

### Data Integrity
- All contributions require admin verification
- Reputation scores are capped at maximum values to prevent overflow
- Member deactivation preserves historical data
- Cannot remove the contract owner from admin privileges

### Best Practices
1. **Admin Management**: Carefully manage admin privileges and regularly review admin list
2. **Contribution Verification**: Always verify contributions before recording them
3. **Regular Audits**: Monitor contract statistics and member activities
4. **Backup Procedures**: Maintain off-chain backups of critical member data
5. **Testing**: Thoroughly test all functions on testnet before mainnet deployment

### Known Limitations
- Reputation scores are calculated using simple algorithms and may need customization
- No built-in appeal mechanism for reputation deductions
- Limited to string-ascii 64 for contribution and event types
- No automatic reputation decay over time

## Testing

Run the test suite:
```bash
npm test
```

Generate test coverage report:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions and support, please open an issue in the repository or contact the development team.