## DAO Governance System
## Overview

This project implements a Decentralized Autonomous Organization (DAO) governance system with multi-tier treasury management, weighted voting, delegation, timelock, and role-based access control.

## Key features:
.Proposal creation with stake requirements

.Weighted voting with delegation support

.Timelock for proposal execution

.Role-based access control (Proposer, Executor, Guardian)

.Multi-category treasury management (High-Conviction, Experimental, Operational)

.Comprehensive test coverage

## Project Structure
contracts/
├─ access/
│  └─ AccessControl.sol
├─ governance/
│  └─ DAOGovernance.sol
├─ treasury/
│  └─ Treasury.sol
├─ utils/
│  └─ VotingPowerCalculator.sol
├─ Timelock.sol

interfaces/
├─ IGovernance.sol
├─ ITreasury.sol

scripts/
├─ deploy.ts
├─ seed-state.ts

test/
├─ governance.test.ts
├─ treasury.test.ts
├─ voting.test.ts
├─ timelock.test.ts

.env.example
hardhat.config.ts
README.md

## Requirements

Node.js >= 18

npm >= 9

Hardhat >= 3.0

TypeScript

## Setup Instructions

Clone repository

git clone
cd cryptoventures-dao


## Install dependencies

npm install


## Configure environment

Copy .env.example to .env

cp .env.example .env


S## et values for:

DAO_ADDRESS=
TREASURY_ADDRESS=
RPC_URL=http://127.0.0.1:8545
DEPLOYER_PRIVATE_KEY=<your_local_private_key>

## Deployment

Start Hardhat local blockchain

npx hardhat node


## Deploy contracts

npx hardhat run scripts/deploy.ts --network localhost


## This will deploy:

Treasury with initial balance of 1000 ETH

DAOGovernance connected to Treasury

Seed sample state (members, proposals, votes, delegation)

npx hardhat run scripts/seed-state.ts --network localhost

## Testing
npx hardhat test


Run the full test suite:

npx hardhat test
