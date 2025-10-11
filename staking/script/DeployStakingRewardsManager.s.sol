// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Script } from "forge-std-1.11.0/src/Script.sol";

import { StakingRewardsManager } from "@src/StakingRewardsManager.sol";

contract DeployStakingRewardsManager is Script {
    address internal s_owner;
    address internal s_stakingVault;

    function setUp() public {
        s_owner = vm.envAddress("OWNER");
        s_stakingVault = vm.envAddress("STAKING_VAULT");
    }

    function run() public returns (StakingRewardsManager) {
        vm.startBroadcast();
        StakingRewardsManager stakingRewardsManager = new StakingRewardsManager(s_owner, s_stakingVault);
        vm.stopBroadcast();

        return stakingRewardsManager;
    }
}
