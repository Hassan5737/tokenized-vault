# Tokenized Vault

A Solidity implementation of a tokenized vault that allows users to deposit underlying assets and receive vault shares representing their proportional ownership.

The project explores the core mechanics of tokenized vaults, including vault state management, asset deposits, share minting, share burning, and asset withdrawals.

## Project Status

Currently under development as part of my Blockchain & Web3 learning journey.

## Table of Contents

- [Overview](#overview)
- [Core Concepts](#core-concepts)
- [Planned Features](#planned-features)
- [Vault Mechanics](#vault-mechanics)
- [Deposit and Share Minting](#deposit-and-share-minting)
- [Share Burning and Withdrawals](#share-burning-and-withdrawals)
- [Smart Contract Design](#smart-contract-design)
- [Testing](#testing)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Technology Stack](#technology-stack)
- [Development Goals](#development-goals)
- [Author](#author)

---

## Overview

A tokenized vault is a smart contract that accepts deposits of an underlying token and issues shares to depositors in return.

These shares represent a proportional claim on the assets held by the vault.

As users deposit assets, the vault mints shares. When users withdraw assets, their shares are burned accordingly.

This project focuses on understanding and implementing the relationship between vault assets and share ownership, along with the state transitions involved in deposits and withdrawals.

## Core Concepts

### 1. Tokenized Vault

A smart contract that manages deposited assets and issues shares representing users' proportional ownership of the vault.

### 2. Vault State

The vault maintains information about its underlying assets and issued shares.

Important concepts include:

- Total assets managed by the vault.
- Total shares issued by the vault.
- The relationship between assets and shares.
- Individual users' share balances.

### 3. Shares

Vault shares represent a user's proportional ownership of the assets managed by the vault.

Shares are minted when users deposit assets and burned when users withdraw assets.

## Planned Features

- Underlying ERC-20 token integration.
- Vault state management.
- Asset deposits and share minting.
- Share burning and asset withdrawals.
- Share-to-asset conversion logic.
- Input validation and access to accurate vault state.
- Foundry tests covering successful operations and failure scenarios.

## Vault Mechanics

The vault follows a deposit-and-withdrawal model:

```mermaid
flowchart TD
    A[User] -->|Deposit Assets| B[Tokenized Vault]
    B -->|Calculate Shares| C[Share Minting]
    C -->|Issue Shares| A
    A -->|Return Shares| D[Share Burning]
    D -->|Calculate Assets| B
    B -->|Transfer Assets| A
```

The exact conversion between assets and shares depends on the vault's current state.

## Deposit and Share Minting

When a user deposits underlying tokens:

1. The vault receives the user's assets.
2. The vault reads its current asset and share state.
3. The number of shares to issue is calculated.
4. Shares are minted to the depositor.

The share calculation must account for the existing relationship between total assets and total shares.

## Share Burning and Withdrawals

When a user withdraws assets:

1. The user requests a withdrawal amount or provides shares to redeem.
2. The vault calculates the corresponding share amount.
3. The required shares are burned.
4. The vault transfers the underlying assets to the user.

The implementation must validate the user's available shares and the assets held by the vault.

## Smart Contract Design

The main contract will be implemented in:

`src/TokenizedVault.sol`

The implementation will focus on:

- Managing the underlying asset token.
- Tracking total vault assets.
- Tracking total issued shares.
- Maintaining individual share balances.
- Handling deposits and share issuance.
- Handling share redemption and asset withdrawals.
- Validating state changes and token transfers.

Further implementation details will be documented as the contract evolves.

## Testing

Foundry will be used to test the vault's behavior.

The test suite will cover:

- Initial vault state.
- Deposits and share minting.
- Share balance updates.
- Withdrawals and share burning.
- Asset and share conversion calculations.
- Insufficient balances.
- Invalid amounts.
- Token transfer failures.
- Edge cases in vault state transitions.

Test results will be added after implementation.

## Project Structure

```text
tokenized-vault/
├── lib/
│   └── forge-std/
├── src/
│   └── TokenizedVault.sol
├── test/
├── script/
├── README.md
├── .gitignore
├── LICENSE
└── foundry.toml
```

## Getting Started

### Prerequisites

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

### Build

```bash
forge build
```

### Run Tests

```bash
forge test -vv
```

## Technology Stack

- **Solidity** — Smart contract development.
- **Foundry** — Compilation, testing, and deployment.
- **ERC-20** — Underlying asset token standard.

## Development Goals

The main goal of this project is to understand how tokenized vaults manage assets and represent ownership through shares.

It provides practical experience with token accounting, state management, asset-to-share conversion, and secure deposit and withdrawal flows.

## Author

**Hassan Ahmed Hassan**

Software Engineer focused on Backend Engineering, Blockchain, and Web3 development.

- [GitHub](https://github.com/Hassan5737)
- [LinkedIn](https://www.linkedin.com/in/hassan-ahmed-assad/)
- [Medium](https://medium.com/@hasanhazem2016)