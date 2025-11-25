# EcoBundle Smart Contract

## Overview
The EcoBundle smart contract enables the creation and management of diversified carbon credit portfolios on the Stacks blockchain. Users can register carbon offset projects, create bundles combining multiple projects, and manage their carbon credit holdings.

## Key Features

### 1. **Offset Project Management**
- Register carbon offset projects with details (name, type, location, credits)
- Each project has a price per credit and must be verified by the contract owner
- Track available credits per project

### 2. **Eco-Bundle Creation**
- Create diversified portfolios from multiple offset projects
- Define percentage allocation for each project (must total 100%)
- Automatically calculate credit distribution across projects
- Support up to 10 projects per bundle

### 3. **Credit Management**
- Purchase credits from individual verified projects
- Transfer bundle credits between users
- Retire (burn) credits permanently to offset carbon footprint
- Track user ownership of both bundles and individual project credits

## Public Functions

### Project Functions
- `register-project` - Register a new carbon offset project
- `verify-project` - Verify a project (contract owner only)
- `purchase-project-credits` - Buy credits from a specific project

### Bundle Functions
- `create-bundle` - Create a new eco-bundle with multiple projects
- `transfer-bundle-credits` - Transfer bundle credits to another user
- `retire-bundle-credits` - Permanently retire credits

## Read-Only Functions
- `get-project` - Get project details
- `get-bundle` - Get bundle details
- `get-bundle-composition` - Get project allocation within a bundle
- `get-user-bundle-credits` - Get user's bundle holdings
- `get-user-project-credits` - Get user's individual project credits
- `get-bundle-nonce` - Get next bundle ID
- `get-project-nonce` - Get next project ID

## Data Structures

### Maps
- `offset-projects` - Stores project information
- `eco-bundles` - Stores bundle metadata
- `bundle-composition` - Tracks project percentages in bundles
- `user-bundles` - Tracks user bundle ownership
- `user-project-credits` - Tracks individual project credit ownership

## Error Codes
- `u100` - Owner only operation
- `u101` - Not found
- `u102` - Unauthorized
- `u103` - Invalid amount
- `u104` - Insufficient balance
- `u105` - Bundle not found
- `u106` - Project not found
- `u107` - Already exists
- `u108` - Invalid percentage (must total 100%)

## Example Usage Flow

1. **Register Projects**: Multiple project owners register their carbon offset projects
2. **Verify Projects**: Contract owner verifies legitimate projects
3. **Create Bundle**: User creates a diversified bundle (e.g., 40% forest, 30% renewable, 30% direct capture)
4. **Purchase Credits**: Users buy credits from individual projects or bundles
5. **Transfer Credits**: Users can trade bundle credits
6. **Retire Credits**: Users permanently retire credits to offset their carbon footprint

## Compilation Status
✅ Contract successfully compiled with Clarity v3
⚠️ Minor warnings about unchecked input (normal for smart contracts)

## Next Steps
1. Run tests: `npm install && npm test`
2. Deploy to testnet for testing
3. Consider adding:
   - STX payment integration for credit purchases
   - Bundle marketplace functionality
   - Project verification NFTs
   - Retirement certificates
