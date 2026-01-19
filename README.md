# Hardhat BSC Testnet Deployment Guide

This repository contains a simple Hardhat project to deploy and verify a Solidity smart contract on **BSC Testnet**.

---

## 🧱 Prerequisites

- Node.js v18+
- npm
- MetaMask wallet with **BSC Testnet BNB**
- BscScan API Key

---

## ⚙️ Setup

### 1️⃣ Clone the repository
```bash
git clone git@github.com:Aryan8899/hardhatt.git
cd hardhatt
```

### 2️⃣ Install dependencies
```bash
npm install
```

---

## 🔐 Environment Variables

Create a `.env` file in the root directory:

```env
PRIVATE_KEY=your_wallet_private_key
BSCSCAN_API_KEY=your_bscscan_api_key
```

⚠️ Never commit `.env` to GitHub.

---

## 🛠 Compile Contract

```bash
npx hardhat compile
```

---

## 🚀 Deploy + Verify on BSC Testnet

```bash
npx hardhat run scripts/deploy.js --network bscTestnet
```

After successful execution, you will see:
- Deployed contract address
- Verification status on BscScan

---

## 🔍 View on BscScan

```
https://testnet.bscscan.com/address/<DEPLOYED_CONTRACT_ADDRESS>
```

---

## 🧪 Optional: Local Development

Start local node:
```bash
npx hardhat node
```

Deploy locally:
```bash
npx hardhat run scripts/deploy.js --network localhost
```

---

## ✅ Done

You have successfully deployed and verified a smart contract on **BSC Testnet** using Hardhat.
