<!-- PROJECT LOGO -->
<br />
<div align="center">
  <h3 align="center">Play AI Token</h3>

  <p align="center">
    Customised ERC20 token for Play AI's TGE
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
      </ul>
    </li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->

## About The Project

This repository contains the ERC20 token contract for PlayAI's TGE. The token implements a two-role access control system: a default admin and authorized minters. The admin manages minter permissions by granting or revoking the minter role, while minters can mint tokens to any address up to the predetermined total supply cap set at deployment. The contract also supports ERC20 permit functionality for gasless approvals.

For enhanced security, it is recommended to use multisig wallets for both admin and minter roles to ensure robust oversight of the minting process.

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
git clone https://github.com/mgnfy-view/play-ai-token.git
```

cd into the sub-repo, install the necessary dependencies, and build the project,

```shell
cd play-ai-token
make
```

Run tests by executing

```shell
make ftest
```

That's it, you are good to go now!

### Deployment

To deploy the token contract, first decide on these parameters:
-   Name
-   Symbol
-   Total supply
-   Admin
-   Minters

With the deployment script, you can set only one minter if the deployer is the default admin.

Copy `.env.example` and rename it to `.env`,

```shell
cp .env.example .env
```

Fill in the required parameters for deployment in the `.env` file. Then run the following command to simulate deployment locally,

```shell
make simulate-token-deployment
```

Run the following command to broadcast deployment,

```shell
make deploy-token
```

<!-- ROADMAP -->

## Roadmap

-   [x] Smart contract development
-   [x] Testing
-   [x] Documentation

See the [open issues](https://github.com/mgnfy-view/play-ai-token/issues) for a full list of proposed features (and known issues).