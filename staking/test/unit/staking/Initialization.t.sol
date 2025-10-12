// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IStaking } from "@src/interfaces/IStaking.sol";

import { Staking } from "@src/Staking.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingInitializationTest is BaseTest {
    function test_ownerIsSetCorrectlyDuringInitialization() external view {
        assertEq(s_staking.owner(), s_owner);
    }

    function test_stakingTokenAddressIsSetCorrectlyDuringInitialization() external view {
        assertEq(address(s_staking.asset()), address(s_token));
    }

    function test_vaultNameIsSetCorrectlyDuringInitialization() external view {
        assertEq(s_staking.name(), s_vaultName);
    }

    function test_vaultSymbolIsSetCorrectlyDuringInitialization() external view {
        assertEq(s_staking.symbol(), s_vaultSymbol);
    }

    function test_unstakingPeriodIsSetCorrectlyDuringInitialization() external view {
        assertEq(s_staking.getUnstakingPeriod(), s_unstakingPeriod);
    }

    function test_minStakeAmountIsSetCorrectlyDuringInitialization() external view {
        assertEq(s_staking.getMinStakeAmount(), s_minStakeAmount);
    }

    function test_initializationRevertsIfUnstakingPeriodIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        new Staking(
            s_owner,
            address(s_token),
            s_vaultName,
            s_vaultSymbol,
            0, // Zero unstaking period should revert
            s_minStakeAmount
        );
    }

    function test_initializationAllowsZeroMinStakeAmountDuringInitialization() external {
        // Note: The contract allows zero min stake amount because setMinStakeAmount
        // is only called if _minStakeAmount is non-zero in the constructor
        Staking staking = new Staking(
            s_owner,
            address(s_token),
            s_vaultName,
            s_vaultSymbol,
            s_unstakingPeriod,
            0 // Zero min stake amount is allowed
        );

        assertEq(staking.getMinStakeAmount(), 0);
    }

    function test_contractIsNotPausedAfterInitialization() external view {
        assertFalse(s_staking.paused());
    }

    function test_unstakingPeriodSetEventIsEmittedDuringInitialization() external {
        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakingPeriodSet(s_unstakingPeriod);

        new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, s_minStakeAmount);
    }

    function test_minStakeAmountSetEventIsEmittedDuringInitialization() external {
        vm.expectEmit(true, true, true, true);
        emit IStaking.MinStakeAmountSet(s_minStakeAmount);

        new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, s_minStakeAmount);
    }
}
