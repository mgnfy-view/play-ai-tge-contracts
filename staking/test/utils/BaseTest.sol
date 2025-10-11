// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test } from "forge-std-1.9.7/src/Test.sol";

import { Staking } from "@src/Staking.sol";
import { StakingRewardsManager } from "@src/StakingRewardsManager.sol";
import { Token } from "@test/mocks/Token.sol";

contract BaseTest is Test {
    address internal s_owner;
    address internal s_staker;
    Token internal s_token;
    string internal s_vaultName;
    string internal s_vaultSymbol;
    uint256 internal s_unstakingPeriod;
    uint256 internal s_minStakeAmount;
    Staking internal s_staking;
    StakingRewardsManager internal s_stakingRewardsManager;

    function setUp() public virtual {
        s_owner = makeAddr("owner");
        s_staker = makeAddr("staker");
        s_token = new Token("Token", "T");
        s_vaultName = "Staking Vault";
        s_vaultSymbol = "STKV";
        s_unstakingPeriod = 7 days;
        s_minStakeAmount = 0;
        s_staking =
            new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, s_minStakeAmount);
        s_stakingRewardsManager = new StakingRewardsManager(s_owner, address(s_staking));
    }
}
