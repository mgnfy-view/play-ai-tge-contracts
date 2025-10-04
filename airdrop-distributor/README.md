<!-- PROJECT LOGO -->
<br />
<div align="center">
  <h3 align="center">Airdrop Distributor</h3>

  <p align="center">
    EIP-712 signature-based airdrop distribution system with integrated staking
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

This repository contains the Airdrop Distributor smart contract for PlayAI's token generation event. The contract enables  claiming of airdrop tokens through EIP-712 signatures, allowing users to claim their allocated tokens without paying gas fees. The system uses an off-chain backend signer to authorize claims, providing flexibility in distribution logic while maintaining on-chain security. The distributor supports direct token claims or automatic staking into an ERC4626 vault, enabling users to immediately start earning yield on their airdrop allocation.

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
cd play-ai-tge-contracts/airdrop-distributor
make
```

Run tests by executing,

```shell
make ftest
```

That's it, you are good to go now!

### Deployment

To deploy the distributor contract, first decide on these parameters:
-   Owner
-   Token address
-   Airdrop signer address
-   Staking vault

The PlayAI token and staking vault must be deployed and configured before deploying the distributor contract.

Copy `.env.example` and rename it to `.env`,

```shell
cp .env.example .env
```

Fill in the required parameters for deployment in the `.env` file. Then run the following command to simulate deployment locally,

```shell
make simulate-airdrop-distributor-deployment
```

Run the following command to broadcast deployment,

```shell
make deploy-airdrop-distributor
```

<!-- ROADMAP -->

## Roadmap

-   [x] Smart contract development
-   [x] Testing
-   [x] Documentation

See the [open issues](https://github.com/mgnfy-view/play-ai-token/issues) for a full list of proposed features (and known issues).