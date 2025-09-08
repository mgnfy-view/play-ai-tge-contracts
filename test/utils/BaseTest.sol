// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test } from "forge-std-1.9.7/src/Test.sol";

import { PlayAI } from "@src/PlayAI.sol";

contract BaseTest is Test {
    string internal s_name;
    string internal s_symbol;
    uint256 internal s_targetTotalSupply;
    address internal s_initialAdmin;
    address internal s_minter;
    address internal s_user;
    uint256 internal s_userPrivateKey;
    PlayAI internal s_token;

    function setUp() public {
        s_name = "PlayAI";
        s_symbol = "PLAY";
        s_targetTotalSupply = 1_000_000_000e18;
        s_initialAdmin = makeAddr("initialAdmin");
        s_minter = makeAddr("minter");
        (s_user, s_userPrivateKey) = makeAddrAndKey("user");
        s_token = new PlayAI(s_name, s_symbol, s_targetTotalSupply, s_initialAdmin);

        vm.startPrank(s_initialAdmin);
        s_token.grantRole(s_token.getMinterRole(), s_minter);
        vm.stopPrank();
    }
}
