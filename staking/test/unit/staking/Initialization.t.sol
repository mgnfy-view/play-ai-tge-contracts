// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IStaking } from "@src/interfaces/IStaking.sol";

import { Staking } from "@src/Staking.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingInitializationTest is BaseTest {
    function test_ownerIsSetCorrectlyDuringInitialization() public view {
        assertEq(s_staking.owner(), s_owner);
    }

    function test_stakingTokenAddressIsSetCorrectlyDuringInitialization() public view {
        assertEq(address(s_staking.asset()), address(s_token));
    }

    function test_vaultNameIsSetCorrectlyDuringInitialization() public view {
        assertEq(s_staking.name(), s_vaultName);
    }

    function test_vaultSymbolIsSetCorrectlyDuringInitialization() public view {
        assertEq(s_staking.symbol(), s_vaultSymbol);
    }

    function test_unstakingPeriodIsSetCorrectlyDuringInitialization() public view {
        assertEq(s_staking.getUnstakingPeriod(), s_unstakingPeriod);
    }

    function test_minStakeAmountIsSetCorrectlyDuringInitialization() public view {
        assertEq(s_staking.getMinStakeAmount(), s_minStakeAmount);
    }

    function test_initializationRevertsIfUnstakingPeriodIsZero() public {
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

    function test_initializationAllowsZeroMinStakeAmountDuringInitialization() public {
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

    function test_initializationSetsNonZeroMinStakeAmountCorrectly() public {
        uint256 minStakeAmount = 1000e18;

        Staking staking =
            new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, minStakeAmount);

        assertEq(staking.getMinStakeAmount(), minStakeAmount);
    }

    function test_contractIsNotPausedAfterInitialization() public view {
        assertFalse(s_staking.paused());
    }

    function test_unstakingPeriodSetEventIsEmittedDuringInitialization() public {
        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakingPeriodSet(s_unstakingPeriod);

        new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, s_minStakeAmount);
    }

    function test_minStakeAmountSetEventIsEmittedDuringInitialization() public {
        vm.expectEmit(true, true, true, true);
        emit IStaking.MinStakeAmountSet(s_minStakeAmount);

        new Staking(s_owner, address(s_token), s_vaultName, s_vaultSymbol, s_unstakingPeriod, s_minStakeAmount);
    }
}
