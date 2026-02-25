# 🪙 ERC-20 Token Suite

> A progressive collection of ERC-20 token implementations — from a full standard built from scratch to role-based tokens and a sale contract. Demonstrates deep understanding of the ERC-20 standard and token economics.

![Solidity](https://img.shields.io/badge/Solidity-%5E0.8.2-363636?style=flat&logo=solidity&logoColor=white)
![OpenZeppelin](https://img.shields.io/badge/OpenZeppelin-4776E6?style=flat&logo=openzeppelin&logoColor=white)
![Ethereum](https://img.shields.io/badge/Ethereum-EVM-3C3C3D?style=flat&logo=ethereum&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

---

## 📋 Overview

This repository contains four smart contracts that progressively build on ERC-20 token functionality:

| Contract | Description | Approach |
|----------|-------------|----------|
| **ERC20.sol** | Complete ERC-20 implementation from scratch | No dependencies — raw Solidity |
| **ConquerToken.sol** | Token with role-based minting & burning | Custom ERC20 + OpenZeppelin AccessControl |
| **ConquerERC20.sol** | Token with max supply cap | OpenZeppelin ERC20 + Ownable |
| **TokenSale.sol** | Fixed-price token sale contract | ETH → Token exchange mechanism |

## 🏗️ Architecture

```
src/
├── base/
│   └── ERC20.sol              ← Full ERC-20 standard from scratch
├── ConquerToken.sol           ← Role-based token (MINTER/BURNER)
├── ConquerERC20.sol           ← Max supply capped token (OpenZeppelin)
└── TokenSale.sol              ← Token purchase contract
```

### Contract Relationships

```
                    ┌─────────────────┐
                    │  IERC20 (EIP-20)│
                    └────────┬────────┘
                             │ implements
                    ┌────────▼────────┐
                    │  ERC20.sol      │  ← Built from scratch
                    │  (base impl)   │
                    └────────┬────────┘
                             │ inherits
                    ┌────────▼────────┐
                    │ ConquerToken.sol│  ← + AccessControl roles
                    │ (CNQ token)    │
                    └─────────────────┘

    ┌─────────────────────┐         ┌──────────────────┐
    │  OZ ERC20 + Ownable │         │  TokenSale.sol   │
    └──────────┬──────────┘         │  (purchase ETH → │
               │ inherits           │   ERC-20 tokens) │
    ┌──────────▼──────────┐         └──────────────────┘
    │  ConquerERC20.sol   │
    │  (max supply cap)   │
    └─────────────────────┘
```

## 🔑 Key Features

### ERC20.sol (From Scratch)
- Full `IERC20` interface implementation without any external libraries
- `transfer`, `approve`, `transferFrom` with proper validation
- `increaseAllowance` / `decreaseAllowance` for safe allowance management
- Internal `_mint` and `_burn` functions
- `_beforeTokenTransfer` / `_afterTokenTransfer` hooks for extensibility
- `unchecked` blocks for gas-optimized arithmetic where safe

### ConquerToken.sol (Role-Based)
- Inherits from custom ERC20 implementation
- `MINTER_ROLE` — Only authorized addresses can mint
- `BURNER_ROLE` — Only authorized addresses can burn
- OpenZeppelin `AccessControl` for granular permission management

### ConquerERC20.sol (Supply Cap)
- Built on OpenZeppelin's audited ERC20
- Hard cap on `maxSupply` — mint reverts if exceeded
- `onlyOwner` access control on mint and burn
- Custom error `ERC20MaxSupplyExceeded` for gas-efficient reverts

### TokenSale.sol (Sale Mechanism)
- Fixed price: 1 ETH = 1 token (configurable)
- Automatic decimal handling via `token.decimals()`
- Owner-only `withdraw()` function for collected ETH
- Custom errors for gas efficiency

## ⚙️ Tech Stack

| Component | Technology |
|-----------|-----------|
| Language | Solidity ^0.8.2 |
| Libraries | OpenZeppelin Contracts (AccessControl, Ownable, ERC20) |
| Token Standard | ERC-20 (EIP-20) |

## 🚀 Getting Started

### With Foundry

```bash
git clone https://github.com/Sebasduarte14/erc20-token-suite.git
cd erc20-token-suite

forge install OpenZeppelin/openzeppelin-contracts
forge build
forge test -vvv
```

### With Remix

1. Open [Remix IDE](https://remix.ethereum.org/)
2. Import contracts and OpenZeppelin dependencies
3. Deploy `ConquerToken` or `ConquerERC20` to test minting and burning
4. Deploy `TokenSale` with the token address to test purchases

## 📖 Contract Interfaces

### ERC20.sol

| Function | Visibility | Description |
|----------|-----------|-------------|
| `name()` | Public | Returns token name |
| `symbol()` | Public | Returns token symbol |
| `decimals()` | Public | Returns 18 |
| `totalSupply()` | Public | Returns total token supply |
| `balanceOf(account)` | Public | Returns balance of an address |
| `transfer(to, amount)` | Public | Transfer tokens to address |
| `approve(spender, amount)` | Public | Approve spender allowance |
| `transferFrom(from, to, amount)` | Public | Transfer using allowance |
| `increaseAllowance(spender, value)` | Public | Safely increase allowance |
| `decreaseAllowance(spender, value)` | Public | Safely decrease allowance |

### TokenSale.sol

| Function | Access | Description |
|----------|--------|-------------|
| `purchase()` | Public (payable) | Send ETH to receive tokens |
| `withdraw()` | Owner only | Withdraw collected ETH |
| `getBalance()` | Public | Check contract ETH balance |

## 🔒 Security Considerations

- **Zero-address checks** on all transfer and approval functions
- **Overflow protection** via Solidity 0.8+ default checks + strategic `unchecked` blocks
- **Role separation** — Minting and burning require distinct roles
- **Supply cap enforcement** — Cannot mint beyond `maxSupply`

### Potential Improvements

- Add `Pausable` functionality for emergency stops
- Implement token vesting schedules
- Add permit (EIP-2612) for gasless approvals
- Create a dynamic pricing model for TokenSale (bonding curve)

## 📄 License

MIT

---

**Built by [Sebastián Duarte](https://github.com/Sebasduarte14)** — Junior Blockchain Developer
