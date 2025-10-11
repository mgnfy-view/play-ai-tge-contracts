// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Script } from "forge-std-1.11.0/src/Script.sol";

import { Staking } from "@src/Staking.sol";

contract DeployStaking is Script {
    address internal s_owner;
    address internal s_token;
    string internal s_name;
    string internal s_symbol;
    uint256 internal s_unstakingPeriod;
    uint256 internal s_minStakeAmount;

    function setUp() public {
        s_owner = vm.envAddress("OWNER");
        s_token = vm.envAddress("TOKEN");
        s_name = vm.envString("NAME");
        s_symbol = vm.envString("SYMBOL");
        s_unstakingPeriod = vm.envUint("UNSTAKING_PERIOD");
        s_minStakeAmount = vm.envUint("MIN_STAKE_AMOUNT");
    }

    function run() public returns (Staking) {
        vm.startBroadcast();
        Staking staking = new Staking(s_owner, s_token, s_name, s_symbol, s_unstakingPeriod, s_minStakeAmount);
        vm.stopBroadcast();

        return staking;
    }
}
