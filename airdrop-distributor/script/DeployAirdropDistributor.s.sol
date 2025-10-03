// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Script, console } from "forge-std-1.10.0/src/Script.sol";

import { AirdropDistributor } from "@src/AirdropDistributor.sol";

/// @title DeployAirdropDistributor.
/// @notice Deployment script for AirdropDistributor contract.
contract DeployAirdropDistributor is Script {
    address internal s_initialOwner;
    address internal s_airdropToken;
    address internal s_airdropSigner;
    address internal s_stakingVault;

    /// @notice Initializes the variables required by the script.
    function setUp() public {
        s_initialOwner = vm.envAddress("OWNER");
        s_airdropToken = vm.envAddress("TOKEN");
        s_airdropSigner = vm.envAddress("AIRDROP_SIGNER");
        s_stakingVault = vm.envAddress("STAKING_VAULT");
    }

    /// @notice Main deployment function.
    function run() external returns (AirdropDistributor) {
        vm.startBroadcast();
        AirdropDistributor airdropDistributor =
            new AirdropDistributor(s_initialOwner, s_airdropToken, s_airdropSigner, s_stakingVault);
        vm.stopBroadcast();

        return airdropDistributor;
    }
}
