# Setup Instructions

Welcome! This guide will help you get started with the Solidity Basics repository.

## Quick Start (Recommended for Beginners)

### Option 1: Remix IDE (No Installation Required!)

The easiest way to get started is using Remix IDE - it runs entirely in your browser!

1. **Open Remix IDE**
   - Go to [https://remix.ethereum.org/](https://remix.ethereum.org/)
   - No installation needed!

2. **Load a Contract**
   - Copy any `.sol` file from this repository
   - In Remix, create a new file (File Explorer → Create New File)
   - Paste the code

3. **Compile**
   - Click on the "Solidity Compiler" tab (left sidebar)
   - Select compiler version: `0.8.20` or higher
   - Click "Compile"

4. **Deploy**
   - Click on "Deploy & Run Transactions" tab
   - Select "Remix VM (London)" as environment
   - Click "Deploy"

5. **Interact**
   - Your deployed contract appears at the bottom
   - Click on functions to interact with them

**That's it! You're ready to learn!**

## Local Development Setup

For a more professional development experience, you can set up a local environment.

### Prerequisites

- **Node.js** (v16 or higher) - [Download here](https://nodejs.org/)
- **npm** or **yarn** - Comes with Node.js
- **Git** - [Download here](https://git-scm.com/)
- **Code Editor** - We recommend [VS Code](https://code.visualstudio.com/)

### Option 2: Hardhat Setup

Hardhat is a professional Ethereum development environment.

#### 1. Clone the Repository

```bash
git clone <repository-url>
cd solidity-basics
```

#### 2. Initialize Hardhat (Optional - for testing)

```bash
# Create a new directory for your Hardhat project
mkdir my-hardhat-project
cd my-hardhat-project

# Initialize npm
npm init -y

# Install Hardhat
npm install --save-dev hardhat

# Create a Hardhat project
npx hardhat

# Select "Create a JavaScript project"
```

#### 3. Install Dependencies

```bash
npm install --save-dev @nomicfoundation/hardhat-toolbox
npm install --save-dev @openzeppelin/contracts
```

#### 4. Configure Hardhat

Create or edit `hardhat.config.js`:

```javascript
require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: "0.8.20",
  networks: {
    hardhat: {
      chainId: 1337
    }
  }
};
```

#### 5. Copy Contracts

```bash
# Copy any .sol file from this repo to your contracts folder
cp ../01-introduction/Identity.sol contracts/
```

#### 6. Compile

```bash
npx hardhat compile
```

#### 7. Run Tests (if you create them)

```bash
npx hardhat test
```

#### 8. Deploy Locally

```bash
# Start local blockchain
npx hardhat node

# In another terminal, deploy
npx hardhat run scripts/deploy.js --network localhost
```

### Option 3: Foundry Setup

Foundry is a blazing fast, modern toolkit for Ethereum development.

#### 1. Install Foundry

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

#### 2. Create a New Project

```bash
forge init my-foundry-project
cd my-foundry-project
```

#### 3. Copy Contracts

```bash
cp ../01-introduction/Identity.sol src/
```

#### 4. Compile

```bash
forge build
```

#### 5. Test

```bash
forge test
```

## VS Code Setup (Recommended)

### Install Extensions

1. **Solidity** by Juan Blanco
   - Syntax highlighting
   - Code completion
   - Linting

2. **Hardhat Solidity** by Nomic Foundation
   - Enhanced Solidity support for Hardhat projects

3. **Solidity Visual Developer** by tintinweb
   - Visual security auditing
   - Code metrics

### Configure VS Code

Create `.vscode/settings.json`:

```json
{
  "solidity.compileUsingRemoteVersion": "v0.8.20",
  "solidity.defaultCompiler": "remote",
  "editor.formatOnSave": true,
  "solidity.formatter": "prettier"
}
```

### Install Prettier for Solidity

```bash
npm install --save-dev prettier prettier-plugin-solidity
```

Create `.prettierrc`:

```json
{
  "overrides": [
    {
      "files": "*.sol",
      "options": {
        "printWidth": 100,
        "tabWidth": 4,
        "useTabs": false,
        "singleQuote": false,
        "bracketSpacing": false
      }
    }
  ]
}
```

## Deploying to Testnets

### 1. Get a Wallet

- Install [MetaMask](https://metamask.io/)
- Create a new wallet
- **SAVE YOUR SEED PHRASE SECURELY!**

### 2. Get Test ETH

For Sepolia testnet:
- [Sepolia Faucet 1](https://sepoliafaucet.com/)
- [Sepolia Faucet 2](https://faucet.sepolia.dev/)

### 3. Configure Network in Hardhat

Edit `hardhat.config.js`:

```javascript
require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

module.exports = {
  solidity: "0.8.20",
  networks: {
    sepolia: {
      url: process.env.SEPOLIA_RPC_URL,
      accounts: [process.env.PRIVATE_KEY]
    }
  },
  etherscan: {
    apiKey: process.env.ETHERSCAN_API_KEY
  }
};
```

### 4. Create `.env` File

```bash
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
PRIVATE_KEY=your_wallet_private_key
ETHERSCAN_API_KEY=your_etherscan_api_key
```

**NEVER commit your `.env` file to Git!**

Add to `.gitignore`:
```
.env
node_modules/
artifacts/
cache/
```

### 5. Deploy to Testnet

```bash
npx hardhat run scripts/deploy.js --network sepolia
```

### 6. Verify on Etherscan

```bash
npx hardhat verify --network sepolia DEPLOYED_CONTRACT_ADDRESS
```

## Using Remix with MetaMask

1. Open Remix IDE
2. Compile your contract
3. Go to "Deploy & Run Transactions"
4. Select "Injected Provider - MetaMask" as environment
5. MetaMask will pop up - connect your wallet
6. Select the testnet in MetaMask (e.g., Sepolia)
7. Deploy your contract
8. Confirm the transaction in MetaMask

## Testing Your Contracts

### Writing Tests in Hardhat

Create `test/Identity.test.js`:

```javascript
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Identity", function () {
  let identity;

  beforeEach(async function () {
    const Identity = await ethers.getContractFactory("Identity");
    identity = await Identity.deploy();
    await identity.deployed();
  });

  it("Should return the initial name", async function () {
    expect(await identity.getName()).to.equal("Khushi");
  });

  it("Should return the initial age", async function () {
    expect(await identity.getAge()).to.equal(17);
  });

  it("Should increment age", async function () {
    await identity.incrementAge();
    expect(await identity.getAge()).to.equal(18);
  });
});
```

Run tests:
```bash
npx hardhat test
```

## Troubleshooting

### Common Issues

**Issue: "Compiler version not found"**
- Solution: Make sure you're using Solidity ^0.8.20
- In Remix: Select correct compiler version
- In Hardhat: Update `hardhat.config.js`

**Issue: "Out of gas"**
- Solution: Increase gas limit in transaction
- Or optimize your contract code

**Issue: "Transaction failed"**
- Solution: Check require statements
- Use Remix debugger to step through code

**Issue: "Cannot connect to MetaMask"**
- Solution: Refresh page, unlock MetaMask
- Make sure you're on the correct network

### Getting Help

- [Hardhat Documentation](https://hardhat.org/docs)
- [Remix Documentation](https://remix-ide.readthedocs.io/)
- [Ethereum Stack Exchange](https://ethereum.stackexchange.com/)
- [Hardhat Discord](https://discord.gg/hardhat)

## Verification Checklist

Before you start coding:

- [ ] I have a development environment set up (Remix or local)
- [ ] I can compile a simple contract
- [ ] I can deploy to a test environment
- [ ] I can interact with deployed contracts
- [ ] I have MetaMask installed (for testnet deployment)
- [ ] I have test ETH (for testnet deployment)
- [ ] I have a code editor with Solidity support

## Next Steps

1. **Start with Lesson 01** - [Introduction](./01-introduction/)
2. **Join the community** - Connect with other learners
3. **Set daily goals** - Consistency is key!
4. **Build projects** - Apply what you learn

## Pro Tips

- -**Use version control**: Commit your code regularly
- -**Take notes**: Document what you learn
- **Test everything**: Write tests for your contracts
- -**Security first**: Always think about potential vulnerabilities
- -**Mind the gas**: Optimize for lower gas costs
- -**Read documentation**: The Solidity docs are your best friend

