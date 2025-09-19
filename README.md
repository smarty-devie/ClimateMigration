# ClimateMigration Smart Contract

A comprehensive synthetic assets smart contract for tracking climate refugee and population displacement impacts on the Stacks blockchain using Clarity language.

## 🌍 Overview

ClimateMigration is a decentralized system that creates synthetic assets to quantify and track the impacts of climate-induced migration and displacement events. The contract enables verified reporters to document displacement events, calculates synthetic asset values based on impact severity, and maintains comprehensive regional statistics for climate migration patterns.

## ✨ Key Features

### Core Functionality
- **Displacement Event Tracking**: Record climate-induced migration events with detailed metadata
- **Synthetic Asset Generation**: Automatically calculate and mint tokens based on displacement impact
- **Regional Impact Analytics**: Aggregate statistics for geographic regions and severity patterns
- **Reporter Verification System**: Authorized reporter network with reputation scoring
- **Multi-Factor Climate Events**: Support for various climate factors (drought, flood, hurricane, wildfire, etc.)
- **Severity Classification**: 4-tier severity system (Low, Medium, High, Critical)

### Token Economics
- **Displacement Token (SIP-010)**: Fungible token representing displacement impact
- **Dynamic Value Calculation**: Base value of 100 tokens per displaced person with severity multipliers
- **Transferable Assets**: Full token transfer capabilities between accounts
- **Supply Tracking**: Transparent total supply and individual balance queries

### Data Integrity
- **Event Verification**: Owner-controlled verification process for submitted events
- **Reporter Authorization**: Restricted reporting to authorized entities
- **Reputation System**: Track reporter accuracy and verification rates
- **Immutable Records**: Permanent storage of verified displacement events

## 🏗️ Technical Specifications

### Blockchain Details
- **Platform**: Stacks Blockchain
- **Language**: Clarity 2
- **Epoch**: 2.5
- **Token Standard**: SIP-010 (Fungible Token)

### Contract Architecture
- **Main Contract**: `ClimateMigration.clar`
- **Testing Framework**: Vitest with Clarinet SDK
- **Development Environment**: Clarinet

### Constants & Configuration
```clarity
;; Severity Levels
SEVERITY-LOW: 1        ;; Multiplier: 1x
SEVERITY-MEDIUM: 2     ;; Multiplier: 2x
SEVERITY-HIGH: 3       ;; Multiplier: 3x
SEVERITY-CRITICAL: 4   ;; Multiplier: 4x

;; Limits
MAX-EVENTS-PER-BLOCK: 10
BASE-TOKEN-VALUE: 100 tokens per displaced person
```

## 🚀 Installation & Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js (v16 or higher)
- Git

### Local Development Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ClimateMigration
   ```

2. **Install dependencies**
   ```bash
   cd ClimateMigration_contract
   npm install
   ```

3. **Run tests**
   ```bash
   npm test
   ```

4. **Start local development**
   ```bash
   clarinet console
   ```

### Project Structure
```
ClimateMigration/
├── ClimateMigration_contract/
│   ├── contracts/
│   │   └── ClimateMigration.clar    # Main smart contract
│   ├── tests/
│   │   └── ClimateMigration.test.ts # Test suite
│   ├── settings/                    # Network configurations
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml               # Project configuration
│   └── package.json                # Dependencies
└── README.md                       # This file
```

## 📖 Usage Examples

### Authorize a Reporter
```clarity
;; Only contract owner can authorize reporters
(contract-call? .ClimateMigration authorize-reporter 'SP1234...)
```

### Report Displacement Event
```clarity
;; Authorized reporters can submit displacement events
(contract-call? .ClimateMigration report-displacement-event
  "Bangladesh-Coastal"
  u50000                    ;; 50,000 people affected
  "Sea-level-rise"         ;; Climate factor
  u3)                      ;; High severity
```

### Verify Event (Owner Only)
```clarity
;; Contract owner verifies and mints tokens
(contract-call? .ClimateMigration verify-displacement-event u1)
```

### Transfer Displacement Tokens
```clarity
;; Transfer tokens between accounts
(contract-call? .ClimateMigration transfer-displacement-tokens
  u10000                   ;; Amount
  'SP5678...)             ;; Recipient
```

### Query Regional Impact
```clarity
;; Get comprehensive regional statistics
(contract-call? .ClimateMigration get-regional-impact "Bangladesh-Coastal")
;; Returns: {total-displaced, event-count, last-updated, severity-score}
```

## 📋 Contract Functions Documentation

### Public Functions

#### Administrative Functions
- **`authorize-reporter(reporter: principal)`**
  - Authorizes a new reporter (owner only)
  - Sets initial reputation score to 100
  - Returns: `(ok true)` on success

#### Core Functionality
- **`report-displacement-event(region, population-affected, climate-factor, severity)`**
  - Records a new displacement event
  - Calculates synthetic asset value
  - Updates regional impact statistics
  - Returns: displacement event ID

- **`verify-displacement-event(displacement-id: uint)`**
  - Verifies submitted event (owner only)
  - Mints displacement tokens to reporter
  - Updates reporter reputation
  - Returns: `(ok true)` on success

- **`transfer-displacement-tokens(amount: uint, recipient: principal)`**
  - Transfers displacement tokens between accounts
  - Validates sufficient balance
  - Returns: transfer result

### Read-Only Functions

#### Data Queries
- **`get-displacement-record(displacement-id: uint)`**
  - Returns complete displacement event data

- **`get-regional-impact(region: string-ascii)`**
  - Returns regional impact statistics

- **`get-reporter-info(reporter: principal)`**
  - Returns reporter credentials and reputation

- **`get-total-displaced-population()`**
  - Returns global displacement total

- **`get-displacement-token-balance(account: principal)`**
  - Returns account's token balance

- **`get-total-displacement-tokens()`**
  - Returns total token supply

- **`calculate-regional-impact-score(region: string-ascii)`**
  - Calculates weighted impact score for region

### Private Functions

#### Internal Calculations
- **`calculate-synthetic-value(population: uint, severity: uint)`**
  - Computes token value: `population × 100 × severity_multiplier`

- **`update-regional-impact(...)`**
  - Updates cumulative regional statistics

- **`update-reporter-stats(...)`**
  - Increments reporter submission counts

- **`update-reporter-verification(...)`**
  - Updates verification rates and reputation

## 🚀 Deployment Guide

### Testnet Deployment

1. **Configure network settings**
   ```bash
   # Edit settings/Testnet.toml with appropriate configurations
   ```

2. **Deploy to testnet**
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Final testing**
   ```bash
   npm run test:report
   ```

2. **Deploy to mainnet**
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

### Post-Deployment Steps

1. **Authorize initial reporters**
2. **Set up monitoring systems**
3. **Establish governance procedures**
4. **Configure emergency procedures**

## 🔒 Security Considerations

### Access Controls
- **Owner-Only Functions**: Contract deployment address has administrative privileges
- **Reporter Authorization**: Only authorized principals can submit displacement events
- **Verification Requirements**: Events must be verified before token minting

### Data Validation
- **Input Sanitization**: All inputs validated for type and range constraints
- **Severity Bounds**: Severity levels restricted to valid range (1-4)
- **Population Validation**: Non-zero population requirements
- **Region Validation**: Non-empty region string requirements

### Economic Security
- **Token Supply Control**: Tokens only minted upon verified events
- **Balance Validation**: Transfer functions check sufficient balances
- **Reputation System**: Reporter accountability through reputation scoring

### Potential Risks & Mitigations

#### Centralization Risks
- **Risk**: Contract owner has significant control
- **Mitigation**: Consider multi-sig ownership or DAO governance

#### Oracle Problem
- **Risk**: Data accuracy depends on reporter integrity
- **Mitigation**: Reputation system and verification process

#### Economic Manipulation
- **Risk**: False reporting for token generation
- **Mitigation**: Authorization requirements and verification gates

### Audit Recommendations
- Conduct formal security audit before mainnet deployment
- Implement time-locks for critical administrative functions
- Consider bug bounty programs for additional security validation

## 🤝 Contributing

### Development Workflow
1. Fork the repository
2. Create feature branch (`git checkout -b feature/enhancement`)
3. Write comprehensive tests
4. Ensure all tests pass (`npm test`)
5. Submit pull request with detailed description

### Testing Requirements
- All new functions must include unit tests
- Maintain >90% test coverage
- Test both success and failure scenarios
- Document test scenarios in pull requests

### Code Standards
- Follow Clarity best practices
- Include comprehensive inline documentation
- Use descriptive variable and function names
- Implement proper error handling

## 📄 License

This project is licensed under the ISC License - see the LICENSE file for details.

## 🆘 Support

### Documentation
- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Developer Guide](https://docs.hiro.so/clarinet/)

### Community
- [Stacks Discord](https://discord.gg/stacks)
- [GitHub Issues](./issues) for bug reports and feature requests

### Contact
For questions about this specific implementation, please open an issue in this repository.

---

**Disclaimer**: This smart contract deals with sensitive climate and humanitarian data. Ensure compliance with relevant data protection regulations and ethical guidelines when deploying and operating this system.