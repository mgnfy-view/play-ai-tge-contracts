<!-- PROJECT SHIELDS -->

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![MIT License][license-shield]][license-url]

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

This repo houses the ERC20 token for Play AI's TGE. The token uses 2 actors, the default admin and the minters. The default admin can set and remove minters by granting/revoking the minter role respectively. Minters can mint tokens to arbitrary addresses as long as they don't breach the target total supply set during token deployment. Additionally, the token also supports ERC20 gasless approvals.

It is recommended to have safe multisig's as default admin and minters as a layer of safety for the token minting process.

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

cd into the repo, install the necessary dependencies, and build the project,

```shell
cd play-ai-token
make
```

Run tests by executing

```shell
forge test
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

<!-- CONTRIBUTING -->

## Contributing

Contributions are what make the open source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

<!-- LICENSE -->

## License

Distributed under the MIT License. See `LICENSE.txt` for more information.

<!-- CONTACT -->

## Reach Out

Here's a gateway to all my socials, don't forget to hit me up!

[![Linktree](https://img.shields.io/badge/linktree-1de9b6?style=for-the-badge&logo=linktree&logoColor=white)][linktree-url]

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[contributors-shield]: https://img.shields.io/github/contributors/mgnfy-view/play-ai-token.svg?style=for-the-badge
[contributors-url]: https://github.com/mgnfy-view/play-ai-token/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/mgnfy-view/play-ai-token.svg?style=for-the-badge
[forks-url]: https://github.com/mgnfy-view/play-ai-token/network/members
[stars-shield]: https://img.shields.io/github/stars/mgnfy-view/play-ai-token.svg?style=for-the-badge
[stars-url]: https://github.com/mgnfy-view/play-ai-token/stargazers
[issues-shield]: https://img.shields.io/github/issues/mgnfy-view/play-ai-token.svg?style=for-the-badge
[issues-url]: https://github.com/mgnfy-view/play-ai-token/issues
[license-shield]: https://img.shields.io/github/license/mgnfy-view/play-ai-token.svg?style=for-the-badge
[license-url]: https://github.com/mgnfy-view/play-ai-token/blob/master/LICENSE.txt
[linktree-url]: https://linktr.ee/mgnfy.view