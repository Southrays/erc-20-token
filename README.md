# 🪙 KariToken (KARI)

A decentralized **ERC-20 Token** smart contract built with **Solidity** and deployed on the **Ethereum Sepolia Testnet**.  
This token follows the **ERC-20 standard**, ensuring full compatibility with wallets, DEXs, and DeFi protocols.  
It can be used as a utility or governance token within decentralized applications.

---

## 🚀 Deployment Details

- **Network:** Ethereum Sepolia Testnet  
- **Contract Address:** [`0x8d4485360E28d7aC638c4Ef46b67B117312864Ce`](https://sepolia.etherscan.io/address/0x8d4485360E28d7aC638c4Ef46b67B117312864Ce)  
- **Token Name:** `KariToken`  
- **Symbol:** `KARI`  
- **Decimals:** `18`  
- **Compiler Version:** `^0.8.19`  
- **Framework:** [Foundry](https://book.getfoundry.sh/)  
- **License:** MIT  

---

## ⚙️ Features

- **ERC-20 Standard Implementation**
  - Fully compliant with the ERC-20 interface (transfer, approve, transferFrom, balanceOf, allowance).
  - Compatible with all ERC-20 wallets and DApps.

- **Transparent Supply**
  - Total token supply can be queried on-chain through the `totalSupply()` function.

- **Event Logging**
  - Emits `Transfer` and `Approval` events for complete transparency and on-chain tracking.

- **Secure Architecture**
  - Built with Solidity `^0.8.19`, which includes built-in overflow protection and enhanced error handling.

---

## 📜 Smart Contract Overview

### **Key Functions**

| Function | Description |
|-----------|-------------|
| `totalSupply()` | Returns the total number of tokens in existence. |
| `balanceOf(address)` | Returns the token balance of a specific address. |
| `transfer(address, uint256)` | Transfers tokens to another address. |
| `approve(address, uint256)` | Approves a spender to use a specific token amount. |
| `allowance(address, address)` | Checks how much an address is allowed to spend on behalf of another. |
| `transferFrom(address, address, uint256)` | Transfers tokens on behalf of an owner (requires prior approval). |

---

## 🔒 Access Control

| Role | Permission |
|------|-------------|
| **Owner (Deployer)** | Deploys the token contract and holds the initial token supply. |
| **Users** | Can transfer, receive, and approve tokens freely. |

---

## 🧪 Testing

This project uses **Foundry (Forge)** for testing.  
To run all tests locally:

```bash
forge test -vvvv
