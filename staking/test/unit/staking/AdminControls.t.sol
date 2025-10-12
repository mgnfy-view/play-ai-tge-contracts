// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";

import { IStaking } from "@src/interfaces/IStaking.sol";

import { Staking } from "@src/Staking.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingAdminControlsTest is BaseTest {
    function test_ownerCanSetUnstakingPeriod() external {
        uint256 newUnstakingPeriod = 14 days;

        vm.prank(s_owner);
        s_staking.setUnstakingPeriod(newUnstakingPeriod);

        assertEq(s_staking.getUnstakingPeriod(), newUnstakingPeriod);
    }

    function test_setUnstakingPeriodEmitsUnstakingPeriodSetEvent() external {
        uint256 newUnstakingPeriod = 14 days;

        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakingPeriodSet(newUnstakingPeriod);

        vm.prank(s_owner);
        s_staking.setUnstakingPeriod(newUnstakingPeriod);
    }

    function test_setUnstakingPeriodRevertsIfCalledByNonOwner() external {
        uint256 newUnstakingPeriod = 14 days;

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_staking.setUnstakingPeriod(newUnstakingPeriod);
    }

    function test_setUnstakingPeriodRevertsIfNewUnstakingPeriodIsZero() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_staking.setUnstakingPeriod(0);
    }

    function test_ownerCanSetMinStakeAmount() external {
        uint256 newMinStakeAmount = 100e18;

        vm.prank(s_owner);
        s_staking.setMinStakeAmount(newMinStakeAmount);

        assertEq(s_staking.getMinStakeAmount(), newMinStakeAmount);
    }

    function test_setMinStakeAmountEmitsMinStakeAmountSetEvent() external {
        uint256 newMinStakeAmount = 100e18;

        vm.expectEmit(true, true, true, true);
        emit IStaking.MinStakeAmountSet(newMinStakeAmount);

        vm.prank(s_owner);
        s_staking.setMinStakeAmount(newMinStakeAmount);
    }

    function test_setMinStakeAmountRevertsIfCalledByNonOwner() external {
        uint256 newMinStakeAmount = 100e18;

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_staking.setMinStakeAmount(newMinStakeAmount);
    }

    function test_ownerCanPauseContract() external {
        assertFalse(s_staking.paused());

        vm.prank(s_owner);
        s_staking.pause();

        assertTrue(s_staking.paused());
    }

    function test_pauseRevertsIfCalledByNonOwner() external {
        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_staking.pause();
    }

    function test_ownerCanUnpauseContract() external {
        vm.prank(s_owner);
        s_staking.pause();
        assertTrue(s_staking.paused());

        vm.prank(s_owner);
        s_staking.unpause();
        assertFalse(s_staking.paused());
    }

    function test_unpauseRevertsIfCalledByNonOwner() external {
        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_staking.unpause();
    }

    function test_adminFunctionsWorkCorrectlyWhenContractIsPaused() external {
        vm.startPrank(s_owner);

        s_staking.pause();

        uint256 newPeriod = 10 days;
        s_staking.setUnstakingPeriod(newPeriod);
        assertEq(s_staking.getUnstakingPeriod(), newPeriod);

        uint256 newAmount = 100e18;
        s_staking.setMinStakeAmount(newAmount);
        assertEq(s_staking.getMinStakeAmount(), newAmount);

        address newOwner = makeAddr("newOwner");
        s_staking.transferOwnership(newOwner);
        assertEq(s_staking.owner(), newOwner);

        vm.stopPrank();
    }
}
