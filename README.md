# Tokenized Vault

A Solidity-based Tokenized Vault that allows users to deposit ERC-20 assets and receive vault shares representing their proportional ownership of the underlying assets.

The project demonstrates core DeFi vault mechanics, including share-based accounting, proportional asset distribution, deposits, withdrawals, and smart contract testing using Foundry.

<p align="center">
  <a href="https://sepolia.etherscan.io/address/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12">
    <img src="https://img.shields.io/badge/Network-Ethereum%20Sepolia-blue?style=for-the-badge" alt="Ethereum Sepolia">
  </a>
  <a href="https://sepolia.etherscan.io/address/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12#code">
    <img src="https://img.shields.io/badge/Etherscan-Verified-success?style=for-the-badge" alt="Etherscan Verified">
  </a>
  <a href="https://eth-sepolia.blockscout.com/address/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12">
    <img src="https://img.shields.io/badge/Blockscout-Verified-success?style=for-the-badge" alt="Blockscout Verified">
  </a>
  <a href="https://sourcify.dev/#/lookup/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12">
    <img src="https://img.shields.io/badge/Sourcify-Verified-success?style=for-the-badge" alt="Sourcify Verified">
  </a>
</p>

---

## Table of Contents

- [Overview](#overview)
- [How It Works](#how-it-works)
  - [Vault Architecture](#vault-architecture)
  - [Share Accounting](#share-accounting)
  - [Deposit Mechanism](#deposit-mechanism)
  - [Withdrawal Mechanism](#withdrawal-mechanism)
- [Smart Contract Design](#smart-contract-design)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Testing](#testing)
- [Test Coverage](#test-coverage)
- [Deployment](#deployment)
- [Contract Verification](#contract-verification)
- [Deployed Contract](#deployed-contract)
- [Security Considerations](#security-considerations)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Overview

A Tokenized Vault is a smart contract that manages deposited ERC-20 assets and represents users' ownership through vault shares.

Instead of tracking each user's deposited assets independently, the vault maintains:

- **Total Assets:** The ERC-20 token balance held by the vault.
- **Total Shares:** The total number of vault shares issued.
- **User Shares:** The number of shares owned by each user.

When a user deposits assets, the vault calculates and mints shares according to the current exchange rate.

When a user withdraws, their shares are burned and the corresponding amount of underlying assets is transferred back to them.

### Core Features

- ERC-20 asset integration through OpenZeppelin's `IERC20`.
- Initial deposits with a 1:1 asset-to-share ratio.
- Proportional share calculation for subsequent deposits.
- Share-based withdrawals.
- Dynamic asset-to-share conversion based on vault balances.
- Individual share balance tracking.
- Automated smart contract testing with Foundry.
- Sepolia testnet deployment.
- Public source-code verification across multiple explorers.

## How It Works

### Vault Architecture

The vault maintains a relationship between deposited assets and issued shares.

```mermaid
flowchart TD
    A["User"] -->|"Deposit ERC-20 Assets"| B["TokenizedVault"]
    B --> C["Read Current Vault State"]
    C --> D["Calculate Shares"]
    D --> E["Mint Shares to User"]
    E --> F["Transfer Assets into Vault"]

    G["User"] -->|"Request Withdrawal"| H["TokenizedVault"]
    H --> I["Calculate Asset Amount"]
    I --> J["Burn User Shares"]
    J --> K["Transfer Assets to User"]

    F --> L["Underlying ERC-20 Assets"]
    K --> L
```

The vault uses the underlying token balance and the total share supply to determine how much ownership each share represents.

### Share Accounting

The most important concept in this project is the relationship between the vault's total assets and its total shares.

The share price is not fixed. It changes as the vault's asset balance changes relative to its total share supply.

Let:

| Symbol | Description |
|---|---|
| `A` | Total assets currently held by the vault |
| `S` | Total shares currently issued |
| `a` | Amount of assets being deposited |
| `s` | Number of shares minted for a deposit |

#### Initial Deposit

When the vault has no existing shares:

\[
s = a
\]

The first deposit establishes the initial 1:1 asset-to-share ratio.

#### Subsequent Deposits

When the vault already has assets and shares:

\[
s = \frac{a \times S}{A}
\]

This ensures that new depositors receive shares proportional to the value of their contribution relative to the existing vault state.

#### Withdrawal Calculation

When a user withdraws shares:

\[
a = \frac{s \times A}{S}
\]

The vault calculates the corresponding underlying asset amount before burning the user's shares.

These calculations use Solidity integer arithmetic, so fractional results are rounded down.

### Deposit Mechanism

The `deposit(uint256 _amount)` function performs the following operations:

1. Reads the current total share supply.
2. If the vault is empty, calculates shares using a 1:1 ratio.
3. Otherwise, calculates shares using the current asset-to-share ratio.
4. Mints the calculated shares to the depositor.
5. Transfers the underlying ERC-20 tokens from the depositor into the vault.

```solidity
function deposit(uint256 _amount) external {
    uint256 shares;

    if (totalSupply == 0) {
        shares = _amount;
    } else {
        shares =
            (_amount * totalSupply) / token.balanceOf(address(this));
    }

    _mint(msg.sender, shares);
    token.transferFrom(msg.sender, address(this), _amount);
}
```

**Important:** The calculation uses the vault's token balance before the deposit transfer.

### Withdrawal Mechanism

The `withdraw(uint256 _shares)` function allows users to redeem their vault shares for the corresponding amount of underlying assets.

The process is:

1. Calculates the asset amount represented by the requested shares.
2. Burns the shares from the caller's balance.
3. Transfers the calculated assets from the vault to the caller.

```solidity
function withdraw(uint256 _shares) external {
    uint256 amount =
        (_shares * token.balanceOf(address(this))) / totalSupply;

    _burn(msg.sender, _shares);
    token.transfer(msg.sender, amount);
}
```

The amount received depends on the vault's current asset balance and total share supply at the time of withdrawal.

### Example: Share Distribution

Consider a vault with the following initial state:

- Total assets: 1,000 USDC
- Total shares: 1,000

A new user deposits 500 USDC.

\[
s = \frac{500 \times 1000}{1000} = 500
\]

The user receives 500 shares.

The updated vault state becomes:

| Metric | Before | After |
|---|---:|---:|
| Total Assets | 1,000 USDC | 1,500 USDC |
| Total Shares | 1,000 | 1,500 |
| New User Shares | 0 | 500 |

The new depositor owns one-third of the vault shares, corresponding to one-third of the vault's assets under this simplified example.

---

## Smart Contract Design

### TokenizedVault.sol

The main contract is responsible for managing the relationship between underlying ERC-20 assets and vault shares.

| Component | Responsibility |
|---|---|
| `token` | Immutable reference to the underlying ERC-20 token |
| `totalSupply` | Total number of vault shares issued |
| `balanceOf` | Tracks each user's share balance |
| `constructor` | Initializes the underlying token |
| `_mint` | Creates shares and updates balances |
| `_burn` | Destroys shares and updates balances |
| `deposit` | Accepts assets and issues vault shares |
| `withdraw` | Burns shares and returns underlying assets |

### Share Management

The contract implements its own basic share accounting:

```solidity
function _mint(address _to, uint256 _shares) private {
    totalSupply += _shares;
    balanceOf[_to] += _shares;
}

function _burn(address _from, uint256 _shares) private {
    totalSupply -= _shares;
    balanceOf[_from] -= _shares;
}
```

The `totalSupply` and `balanceOf` variables maintain the overall and individual share balances.

These shares are internal accounting units; this implementation does not expose them as a separate transferable ERC-20 token.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Solidity | Smart contract development |
| Foundry | Development, compilation, testing, and deployment |
| Forge | Automated testing and coverage analysis |
| Cast | Blockchain interaction and contract inspection |
| OpenZeppelin Contracts | ERC-20 interface integration |
| Circle USDC | Underlying ERC-20 asset on Sepolia |
| Ethereum Sepolia | Deployment and testing network |
| Etherscan | Contract source verification |
| Blockscout | Contract source verification |
| Sourcify | Contract source verification |

---

## Project Structure

```text
tokenized-vault/
│
├── lib/
│   ├── forge-std/
│   └── openzeppelin-contracts/
│
├── src/
│   └── TokenizedVault.sol
│
├── test/
│   └── TokenizedVault.t.sol
│
├── script/
│
├── .env.example
├── .gitignore
├── foundry.toml
├── Makefile
└── README.md
```

---

## Getting Started

### Prerequisites

Make sure you have the following installed:

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/)

### Clone the Repository

```bash
git clone https://github.com/Hassan5737/tokenized-vault.git

cd tokenized-vault
```

### Install Dependencies

```bash
forge install
```

### Configure Environment Variables

Create a local `.env` file based on `.env.example`.

```bash
cp .env.example .env
```

Configure the required environment variables:

```bash
RPC_URL=YOUR_SEPOLIA_RPC_URL
ETHERSCAN_API_KEY=YOUR_ETHERSCAN_API_KEY

TOKEN_ADDRESS=0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238

CONTRACT_ADDRESS=0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12
```

The `.env` file is excluded from version control. Never commit private keys, API credentials, or other secrets.

### Build

```bash
forge build
```

---

## Testing

The project includes an automated test suite written with Foundry.

The tests cover the main vault operations, share accounting, and important failure scenarios.

### Test Scenarios

| Category | Scenarios |
|---|---|
| Deployment | Constructor initializes the underlying token |
| Initial Deposits | First deposit mints shares at a 1:1 ratio |
| Share Calculation | Subsequent deposits calculate proportional shares |
| Multiple Users | Independent balances and proportional ownership |
| Withdrawals | Full and partial withdrawals |
| Share Burning | Correctly updates user balances and total supply |
| Invalid Withdrawals | Rejects withdrawals exceeding the user's shares |
| Empty Vault | Handles withdrawal attempts when total supply is zero |
| Token Approval | Reverts when the required allowance is missing |
| Insufficient Balance | Reverts when the depositor lacks sufficient assets |
| Round Trips | Deposit and withdrawal accounting |
| View Functions | Validates public state variables |

### Run Tests

```bash
forge test -vv
```

### Run Tests with Detailed Execution Traces

```bash
forge test -vvvv
```

---

## Test Coverage

The test suite was executed successfully using Foundry's coverage analysis.

<details>
<summary><strong>Coverage Report</strong></summary>

| Metric | Coverage | Result |
|---|---:|---:|
| Lines | 100% (20/20) | Complete |
| Statements | 100% (15/15) | Complete |
| Branches | 100% (2/2) | Complete |
| Functions | 100% (5/5) | Complete |

</details>

### Run Coverage Analysis

```bash
forge coverage
```

**Test Results:**

```text
16 passed
0 failed
0 skipped
```

The reported coverage applies to the tested source code. Coverage is a measure of executed code paths, not a substitute for a security audit or proof of correctness.

---

## Deployment

The contract was deployed to the Ethereum Sepolia testnet.

### Network Details

| Parameter | Value |
|---|---|
| Network | Ethereum Sepolia |
| Chain ID | `11155111` |
| Solidity Version | `0.8.37` |
| Framework | Foundry |
| Deployment Status | Successful |

### Underlying Asset

The vault was deployed using Circle's official USDC contract on Sepolia.

| Parameter | Value |
|---|---|
| Token | USDC |
| Network | Sepolia |
| Decimals | 6 |
| Token Address | `0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238` |

[View USDC on Sepolia Etherscan](https://sepolia.etherscan.io/address/0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238)

### Deployment Transaction

**Contract Address:**

```text
0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12
```

**Transaction Hash:**

```text
0xa7024622ce26e1678087e1c65f2e4a0e1a8b03af018ffcac7b39537b41325c33
```

[View Deployment Transaction](https://sepolia.etherscan.io/tx/0xa7024622ce26e1678087e1c65f2e4a0e1a8b03af018ffcac7b39537b41325c33)

---

## Contract Verification

The deployed contract's source code has been successfully verified on all three supported explorers.

| Explorer | Verification Status | Link |
|---|---|---|
| Etherscan | Verified | [View Contract](https://sepolia.etherscan.io/address/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12#code) |
| Blockscout | Verified | [View Contract](https://eth-sepolia.blockscout.com/address/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12) |
| Sourcify | Fully Verified | [View Contract](https://sourcify.dev/#/lookup/0xb8b18773100da9d6DABCf6ecbeEfcd77Ec8B1e12) |

### On-Chain Deployment Checks

The deployed contract was inspected using Foundry Cast.

The following checks were completed:

- Confirmed that contract bytecode exists at the deployed address.
- Read the configured underlying token address.
- Read the current total share supply.

The initial on-chain `totalSupply` was `0`, as no deposits had been made to the deployed instance.

---

## Security Considerations

This project is an educational implementation of tokenized vault mechanics and is not intended to be treated as a production-ready DeFi vault.

Important considerations for further development include:

- **Safe ERC-20 Transfers:** The current implementation uses direct `transfer` and `transferFrom` calls. A production implementation should use OpenZeppelin's `SafeERC20` to handle tokens that return `false` or do not return a value.
- **Zero-Share Deposits:** Deposit calculations should validate that the resulting number of shares is greater than zero.
- **Rounding Behavior:** Solidity integer division rounds down. A production vault should carefully define and test its rounding and minimum-deposit behavior.
- **Reentrancy Protection:** External token interactions should be reviewed, and appropriate protections should be considered for supported assets.
- **Share Accounting:** The implementation should be reviewed against donation, exchange-rate manipulation, and other vault-specific economic attack scenarios.
- **Auditing:** The contract has not undergone an independent security audit.

The project prioritizes understanding the core mechanics before introducing additional production-level safeguards.

---

## Future Improvements

Potential improvements include:

- Implement OpenZeppelin `SafeERC20`.
- Add explicit validation for zero deposits and zero-share minting.
- Introduce additional safeguards against vault-specific economic attacks.
- Add events for deposits and withdrawals.
- Implement a transferable ERC-20 share token.
- Add support for ERC-4626-compatible vault interfaces.
- Expand fuzz testing and invariant testing.
- Add deployment scripts and automated verification workflows.

---

## Author

**Hassan Ahmed Hassan**

Software Engineer focused on Backend Engineering, Blockchain Development, and Web3 systems.

- GitHub: [Hassan5737](https://github.com/Hassan5737)
- LinkedIn: [Hassan Ahmed](https://linkedin.com/in/hassan-ahmed-assad/)
- Portfolio: [GitHub Projects](https://github.com/Hassan5737)

---

<p align="center">
  <strong>Built with Solidity and Foundry.</strong>
  <br>
  Exploring secure smart contract development and DeFi fundamentals.
</p>
