// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Script } from "forge-std-1.10.0/src/Script.sol";

import { Vesting } from "@src/Vesting.sol";

/// @title DeployVesting.
/// @notice Deployment script for Vesting contract.
contract DeployVesting is Script {
    address internal s_initialOwner;
    address internal s_token;
    address internal s_vestingSigner;

    /// @notice Initializes the variables required by the script.
    function setUp() public {
        s_initialOwner = vm.envAddress("OWNER");
        s_token = vm.envAddress("TOKEN");
        s_vestingSigner = vm.envAddress("VESTING_SIGNER");
    }

    /// @notice Main deployment function.
    function run() external returns (Vesting) {
        vm.startBroadcast();
        Vesting vesting = new Vesting(s_initialOwner, s_token, s_vestingSigner);
        vm.stopBroadcast();

        return vesting;
    }
}
