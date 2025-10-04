<!-- PROJECT LOGO -->
<br />
<div align="center">
  <h3 align="center">Vesting</h3>

  <p align="center">
    Milestone-based token vesting system with EIP-712 signature authorization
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

This repository contains the Vesting smart contract for PlayAI's token distribution system. While users can claim a small portion of their airdrop tokens immediately through the AirdropDistributor, the majority of tokens are locked in this vesting contract. The contract manages a vesting schedule with milestone-based early unlocking capabilities.

The vesting system uses EIP-712 signatures from a backend service that tracks user activity on the PlayAI platform. As users complete tasks and reach milestones, they can unlock portions of their vested tokens before the designated unlock period ends.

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
cd play-ai-tge-contracts/vesting
make
```

Run tests by executing,

```shell
make ftest
```

That's it, you are good to go now!

### Deployment

To deploy the vesting contract, first decide on these parameters:
-   Owner
-   Token address
-   Vesting signer address

The PlayAI token must be deployed and configured before deploying the vesting contract.

Copy `.env.example` and rename it to `.env`,

```shell
cp .env.example .env
```

Fill in the required parameters for deployment in the `.env` file. Then run the following command to simulate deployment locally,

```shell
make simulate-vesting-contract-deployment
```

Run the following command to broadcast deployment,

```shell
make deploy-vesting-contract
```

<!-- ROADMAP -->

## Roadmap

-   [x] Smart contract development
-   [x] Testing
-   [x] Documentation

See the [open issues](https://github.com/mgnfy-view/play-ai-token/issues) for a full list of proposed features (and known issues).