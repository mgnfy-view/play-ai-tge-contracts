// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Script } from "forge-std-1.9.7/src/Script.sol";

import { PlayAI } from "@src/PlayAI.sol";

contract DeployPlayAIToken is Script {
    string internal s_name;
    string internal s_symbol;
    uint256 internal s_targetTotalSupply;
    address internal s_initialAdmin;
    address internal s_minter;

    function setUp() public {
        s_name = vm.envString("NAME");
        s_symbol = vm.envString("SYMBOL");
        s_targetTotalSupply = vm.envUint("TARGET_TOTAL_SUPPLY");
        s_initialAdmin = vm.envAddress("INITIAL_ADMIN");
        s_minter = vm.envAddress("MINTER");
    }

    function run() external returns (address) {
        vm.startBroadcast();
        PlayAI token = new PlayAI(s_name, s_symbol, s_targetTotalSupply, s_initialAdmin);

        if (msg.sender == s_initialAdmin) {
            token.grantRole(token.getMinterRole(), s_minter);
        }
        vm.stopBroadcast();

        return address(token);
    }
}
