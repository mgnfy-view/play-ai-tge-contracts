// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Vesting } from "@src/Vesting.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract VestingInitializationTest is BaseTest {
    function test_initializesWithCorrectOwner() external view {
        assertEq(s_vesting.owner(), s_owner);
    }

    function test_initializesWithCorrectVestingToken() external view {
        assertEq(s_vesting.getVestingToken(), address(s_token));
    }

    function test_initializesWithCorrectVestingSigner() external view {
        assertEq(s_vesting.getVestingSigner(), s_vestingSigner);
    }

    function test_initializesWithZeroNonces() external view {
        assertEq(s_vesting.getNextNonce(s_user), 1);
        assertEq(s_vesting.getNextNonce(s_owner), 1);
        assertEq(s_vesting.getNextNonce(s_vestingSigner), 1);
    }

    function test_revertIfVestingTokenIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new Vesting(s_owner, address(0), s_vestingSigner);
    }

    function test_revertIfVestingSignerIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new Vesting(s_owner, address(s_token), address(0));
    }
}
