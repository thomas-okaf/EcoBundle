# EcoBundle

A Clarity smart contract for creating and managing diversified carbon credit portfolios on the Stacks blockchain. EcoBundle enables users to create eco-bundles from multiple carbon offset projects, providing a streamlined way to invest in and retire carbon credits across diverse project types.

## Overview

EcoBundle allows carbon offset project owners to register their projects on-chain, and enables users to create diversified portfolios (bundles) that combine credits from multiple verified projects. This approach promotes diversification in carbon offsetting strategies and simplifies the process of supporting multiple environmental initiatives simultaneously.

## Features

- **Project Registration**: Register carbon offset projects with comprehensive metadata including project type, location, available credits, and pricing
- **Project Verification**: Contract owner verification system to ensure project legitimacy
- **Bundle Creation**: Create diversified carbon credit portfolios from up to 10 different projects with custom percentage allocations
- **Credit Purchase**: Purchase credits directly from individual verified projects
- **Credit Transfer**: Transfer bundle credits between users for secondary market functionality
- **Credit Retirement**: Permanently retire credits to offset carbon footprints with on-chain proof
- **Transparent Tracking**: Track ownership of both bundle credits and individual project credits
- **Automated Allocation**: Automatic calculation of credit distribution across projects based on specified percentages

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity v3
- **Contract Version**: 1.0.0

### Data Structures

#### Offset Projects
Stores information about registered carbon offset projects:
- Project ID (unique identifier)
- Name (max 50 characters)
- Project Type (max 30 characters, e.g., "Reforestation", "Renewable Energy")
- Location (max 50 characters)
- Credits Available (uint)
- Price Per Credit (uint)
- Verified Status (boolean)
- Owner (principal)

#### Eco-Bundles
Stores metadata for created bundles:
- Bundle ID (unique identifier)
- Name (max 50 characters)
- Creator (principal)
- Total Credits (uint)
- Created At (block height)
- Active Status (boolean)

#### Bundle Composition
Tracks project allocation within bundles:
- Bundle ID + Project ID (composite key)
- Percentage allocation (uint, must total 100%)
- Credits Allocated (uint)

#### User Ownership
Tracks user holdings:
- User Bundle Credits (owner + bundle-id -> credits)
- User Project Credits (owner + project-id -> credits)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Resource not found |
| u102 | err-unauthorized | Unauthorized operation (e.g., unverified project) |
| u103 | err-invalid-amount | Invalid amount provided (must be > 0) |
| u104 | err-insufficient-balance | Insufficient credits for operation |
| u105 | err-bundle-not-found | Bundle does not exist |
| u106 | err-project-not-found | Project does not exist |
| u107 | err-already-exists | Resource already exists |
| u108 | err-invalid-percentage | Percentage allocations must total 100% |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0
- Node.js >= 18.x
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EcoBundle
```

2. Install dependencies:
```bash
cd EcoBundle_contract
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage:
```bash
npm run test:report
```

## Usage Examples

### Register a Carbon Offset Project

```clarity
(contract-call? .EcoBundle register-project
    "Amazon Rainforest Conservation"
    "Reforestation"
    "Brazil"
    u10000  ;; 10,000 credits available
    u50     ;; 50 microSTX per credit
)
;; Returns: (ok u0) - Project ID
```

### Verify a Project (Contract Owner Only)

```clarity
(contract-call? .EcoBundle verify-project u0)
;; Returns: (ok true)
```

### Create an Eco-Bundle

Create a diversified bundle with three projects:
- 40% from Project 0 (Reforestation)
- 35% from Project 1 (Wind Energy)
- 25% from Project 2 (Direct Air Capture)

```clarity
(contract-call? .EcoBundle create-bundle
    "Diversified Carbon Portfolio"
    (list u0 u1 u2)           ;; Project IDs
    (list u40 u35 u25)        ;; Percentage allocations (must total 100)
    u1000                     ;; Total credits in bundle
)
;; Returns: (ok u0) - Bundle ID
```

### Purchase Credits from a Project

```clarity
(contract-call? .EcoBundle purchase-project-credits
    u0      ;; Project ID
    u100    ;; Amount of credits
)
;; Returns: (ok true)
```

### Transfer Bundle Credits

```clarity
(contract-call? .EcoBundle transfer-bundle-credits
    u0                                      ;; Bundle ID
    u50                                     ;; Amount to transfer
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; Recipient
)
;; Returns: (ok true)
```

### Retire Carbon Credits

Permanently retire credits to offset your carbon footprint:

```clarity
(contract-call? .EcoBundle retire-bundle-credits
    u0      ;; Bundle ID
    u100    ;; Amount to retire
)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

#### Project Management

**`register-project`**
```clarity
(define-public (register-project
    (name (string-ascii 50))
    (project-type (string-ascii 30))
    (location (string-ascii 50))
    (credits-available uint)
    (price-per-credit uint)))
```
Registers a new carbon offset project. Returns the project ID.

**`verify-project`**
```clarity
(define-public (verify-project (project-id uint)))
```
Verifies a project (contract owner only). Only verified projects can sell credits.

**`purchase-project-credits`**
```clarity
(define-public (purchase-project-credits (project-id uint) (amount uint)))
```
Purchases credits from a verified project. Updates both project availability and user holdings.

#### Bundle Management

**`create-bundle`**
```clarity
(define-public (create-bundle
    (name (string-ascii 50))
    (project-ids (list 10 uint))
    (percentages (list 10 uint))
    (total-credits uint)))
```
Creates a new eco-bundle with specified project allocations. Percentages must sum to 100.

**`transfer-bundle-credits`**
```clarity
(define-public (transfer-bundle-credits
    (bundle-id uint)
    (amount uint)
    (recipient principal)))
```
Transfers bundle credits from sender to recipient.

**`retire-bundle-credits`**
```clarity
(define-public (retire-bundle-credits (bundle-id uint) (amount uint)))
```
Permanently retires (burns) credits from a bundle. This action is irreversible.

### Read-Only Functions

**`get-project`**
```clarity
(define-read-only (get-project (project-id uint)))
```
Returns project details or none if not found.

**`get-bundle`**
```clarity
(define-read-only (get-bundle (bundle-id uint)))
```
Returns bundle details or none if not found.

**`get-bundle-composition`**
```clarity
(define-read-only (get-bundle-composition (bundle-id uint) (project-id uint)))
```
Returns the allocation details for a specific project within a bundle.

**`get-user-bundle-credits`**
```clarity
(define-read-only (get-user-bundle-credits (owner principal) (bundle-id uint)))
```
Returns the number of credits a user owns in a specific bundle.

**`get-user-project-credits`**
```clarity
(define-read-only (get-user-project-credits (owner principal) (project-id uint)))
```
Returns the number of credits a user owns from a specific project.

**`get-bundle-nonce`**
```clarity
(define-read-only (get-bundle-nonce))
```
Returns the next bundle ID to be assigned.

**`get-project-nonce`**
```clarity
(define-read-only (get-project-nonce))
```
Returns the next project ID to be assigned.

## Deployment Guide

### Local Development (Devnet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy the contract in the console:
```clarity
::deploy_contract EcoBundle contracts/EcoBundle.clar
```

3. Interact with the contract using the Clarinet console or web interface.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Note the deployed contract address for frontend integration.

### Mainnet Deployment

1. Thoroughly test on testnet before mainnet deployment
2. Audit the contract code for security issues
3. Configure mainnet settings in `settings/Mainnet.toml`
4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

5. Verify the contract on a Stacks explorer

### Configuration Files

The contract includes environment-specific configuration:
- `settings/Devnet.toml` - Local development
- `settings/Testnet.toml` - Testnet deployment
- `settings/Mainnet.toml` - Production deployment

## Testing

### Run Unit Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode
```bash
npm run test:watch
```

Tests are implemented using Vitest and the Clarinet SDK, covering:
- Project registration and verification
- Bundle creation with various allocations
- Credit purchasing and transfers
- Credit retirement functionality
- Edge cases and error conditions

## Security Considerations

### Access Control
- Only the contract owner can verify projects
- Only verified projects can sell credits
- Users can only transfer or retire credits they own

### Input Validation
- All amounts must be greater than zero
- Percentages must sum exactly to 100 when creating bundles
- Project and bundle IDs must exist for operations
- Sufficient balance checks before transfers and retirements

### Best Practices
1. **Project Verification**: Always verify the legitimacy of projects before verification
2. **Due Diligence**: Users should research projects before purchasing credits
3. **Immutability**: Credit retirement is permanent and irreversible
4. **Testing**: Thoroughly test bundle compositions on devnet before mainnet deployment

### Known Limitations
- Maximum of 10 projects per bundle (list size limitation)
- No built-in payment mechanism (STX transfers must be implemented separately)
- No fractional percentages (uses integer math)
- Project details are immutable after creation (except verification status and available credits)

### Recommended Security Audits
Before mainnet deployment:
1. Complete formal security audit by reputable Clarity auditors
2. Penetration testing for edge cases
3. Economic analysis of potential attack vectors
4. Review of percentage calculation rounding behavior

## Future Enhancements

Potential improvements for future versions:
- STX payment integration for credit purchases
- Secondary marketplace for bundle trading
- Project verification NFTs
- Retirement certificates as NFTs
- Oracle integration for real-world carbon credit verification
- Multi-signature project verification
- Time-locked bundle vesting
- Governance token for protocol decisions
- Fee mechanism for platform sustainability
- Batch operations for gas optimization

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

This project is available under the MIT License. See LICENSE file for details.

## Support

For questions, issues, or contributions:
- Open an issue on GitHub
- Review existing documentation
- Check the Stacks documentation for Clarity language details

## Acknowledgments

Built with:
- Clarinet - Clarity development environment
- Stacks Blockchain - Layer 1 blockchain for Bitcoin
- Vitest - Testing framework

## Disclaimer

This smart contract is provided as-is for educational and development purposes. Users should conduct their own security audits and due diligence before deploying to mainnet or using with real assets. The authors are not responsible for any losses incurred through the use of this contract.
