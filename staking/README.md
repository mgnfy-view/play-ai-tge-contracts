<!-- PROJECT LOGO -->
<br />
<div align="center">
  <h3 align="center">Staking</h3>

  <p align="center">
    ERC4626-based staking vault with time-locked withdrawals and gradual rewards distribution
    <br />
    <a href="https://github.com/mgnfy-view/play-ai-token/issues/new?labels=bug&template=bug-report---.md">Report Bug</a>
    ·
    <a href="https://github.com/mgnfy-view/play-ai-token/issues/new?labels=enhancement&template=feature-request---.md">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#deployment">Deployment</a></li>
      </ul>
    </li>
    <li><a href="#roadmap">Roadmap</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->

## About The Project

This repository contains a sophisticated staking system designed to prevent front-running attacks and ensure fair yield distribution. The system consists of two main contracts:

- Staking Contract: An ERC4626 tokenized vault that implements a time-locked withdrawal mechanism. Users deposit tokens to receive shares, but must initiate an unstaking request and wait through a configurable period before withdrawing their assets.

- StakingRewardsManager Contract: Manages the gradual distribution of staking rewards to prevent manipulation. Instead of distributing all rewards at once (which could be front-run), it distributes yield in segments over time.

### Built With

- Solidity
- Foundry
- Soldeer

<!-- GETTING STARTED -->

## Getting Started

### Prerequisites

Make sure you have git, make, rust, and foundry installed and configured on your system.

### Installation

Clone the repo,

```shell
git clone https://github.com/mgnfy-view/play-ai-tge-contracts.git
```

cd into the sub-repo, install the necessary dependencies, and build the project,

```shell
cd play-ai-tge-contracts/staking
make
```

Run tests by executing,

```shell
make ftest
```

That's it, you are good to go now!

### Deployment

#### Deploy Staking Contract

To deploy the staking contract, configure these parameters:

- Initial owner address
- Staking token address
- Vault name (e.g., "Staked TOKEN")
- Vault symbol (e.g., "sTOKEN")
- Unstaking period (in seconds, e.g., 7 days = 604800)
- Minimum stake amount (in wei, can be 0)

#### Deploy StakingRewardsManager Contract

To deploy the staking rewards manager contract, configure:

- Initial owner address
- Staking vault address (deployed in previous step)

Copy `.env.example` and rename it to `.env`,

```shell
cp .env.example .env
```

Fill in the required parameters in the `.env` file,

```shell
# Base env vars 
export PRIVATE_KEY=
export RPC_URL=
export VERIFIER_URL=
export ETHERSCAN_API_KEY=
export OWNER=

# Env vars for staking contract deployment
export TOKEN=
export NAME=
export SYMBOL=
export UNSTAKING_PERIOD=
export MIN_STAKE_AMOUNT=

# Env vars for staking rewards manager contract deployment
export STAKING_VAULT=
```

Simulate deployment locally,

```shell
make simulate-staking-contract-deployment
make simulate-rewards-manager-deployment
```

Broadcast deployment,

```shell
make deploy-staking-contract
make deploy-rewards-manager
```

<!-- ROADMAP -->

## Roadmap

-   [x] Smart contract development
-   [x] Testing
-   [x] Documentation

See the [open issues](https://github.com/mgnfy-view/play-ai-token/issues) for a full list of proposed features (and known issues).