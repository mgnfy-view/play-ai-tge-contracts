// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Pausable } from "@openzeppelin-contracts-5.3.0/utils/Pausable.sol";

import { IStaking } from "@src/interfaces/IStaking.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingDepositWithdrawTest is BaseTest {
    uint256 internal s_depositAmount;
    uint256 internal s_mintShares;

    function setUp() public override {
        super.setUp();

        s_depositAmount = 1000e18;
        s_mintShares = 500e18;

        uint256 dealAmount = 10000e18;
        s_token.mint(s_staker, dealAmount);

        vm.prank(s_staker);
        s_token.approve(address(s_staking), type(uint256).max);
    }

    function test_depositSucceedsWithValidAmount() external {
        vm.prank(s_staker);
        uint256 shares = s_staking.deposit(s_depositAmount, s_staker);

        assertEq(shares, s_depositAmount);
        assertEq(s_staking.balanceOf(s_staker), s_depositAmount);
        assertEq(s_token.balanceOf(address(s_staking)), s_depositAmount);
        assertEq(s_staking.totalAssets(), s_depositAmount);
        assertEq(s_staking.totalSupply(), s_depositAmount);
    }

    function test_depositRevertsIfAmountIsLessThanMinStakeAmount() external {
        uint256 minStakeAmount = 100e18;
        uint256 depositAmount = 50e18;

        vm.prank(s_owner);
        s_staking.setMinStakeAmount(minStakeAmount);

        vm.prank(s_staker);
        vm.expectRevert(
            abi.encodeWithSelector(
                IStaking.Staking__AmountLessThanMinStakeAmount.selector, depositAmount, minStakeAmount
            )
        );
        s_staking.deposit(depositAmount, s_staker);
    }

    function test_depositRevertsIfContractIsPaused() external {
        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.deposit(s_depositAmount, s_staker);
    }

    function test_mintSucceedsWithValidShares() external {
        vm.prank(s_staker);
        uint256 assets = s_staking.mint(s_mintShares, s_staker);

        assertEq(assets, s_mintShares);
        assertEq(s_staking.balanceOf(s_staker), s_mintShares);
        assertEq(s_token.balanceOf(address(s_staking)), s_mintShares);
    }

    function test_mintRevertsIfAssetsRequiredAreLessThanMinStakeAmount() external {
        uint256 minStakeAmount = 100e18;
        uint256 depositAmount = 50e18;

        vm.prank(s_owner);
        s_staking.setMinStakeAmount(minStakeAmount);

        vm.prank(s_staker);
        vm.expectRevert(
            abi.encodeWithSelector(
                IStaking.Staking__AmountLessThanMinStakeAmount.selector, depositAmount, minStakeAmount
            )
        );
        s_staking.mint(depositAmount, s_staker);
    }

    function test_mintRevertsIfContractIsPaused() external {
        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.mint(s_mintShares, s_staker);
    }

    function test_withdrawRevertsWithUseInitiateUnstakeError() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        vm.expectRevert(IStaking.Staking__UseInitiateUnstake.selector);
        s_staking.withdraw(100e18, s_staker, s_staker);
    }

    function test_redeemRevertsWithUseInitiateUnstakeError() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        vm.expectRevert(IStaking.Staking__UseInitiateUnstake.selector);
        s_staking.redeem(100e18, s_staker, s_staker);
    }

    function test_initiateUnstakeSucceedsWithValidShares() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        uint256 expectedUnlockTime = block.timestamp + s_unstakingPeriod;

        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        IStaking.UnstakingRequest memory request = s_staking.getUnstakingrequest(s_staker, 1);
        assertEq(request.shares, sharesToUnstake);
        assertEq(request.unlockTimestamp, expectedUnlockTime);
        assertFalse(request.fulfilled);
        assertFalse(request.cancelled);

        assertEq(s_staking.balanceOf(s_staker), s_depositAmount - sharesToUnstake);
        assertEq(s_staking.balanceOf(address(s_staking)), sharesToUnstake);

        assertEq(s_staking.getCurrentUnstakingRequestId(s_staker), 1);
    }

    function test_initiateUnstakeEmitsUnstakeInitiatedEvent() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        uint256 expectedUnlockTime = block.timestamp + s_unstakingPeriod;

        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakeInitiated(s_staker, 1, sharesToUnstake, expectedUnlockTime);

        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);
    }

    function test_initiateUnstakeRevertsIfSharesIsZero() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_staking.initiateUnstake(0);
    }

    function test_initiateUnstakeRevertsIfFinalShareBBalanceIsLessThanMinStakeAmount() external {
        uint256 minStakeAmount = s_depositAmount;

        vm.prank(s_owner);
        s_staking.setMinStakeAmount(minStakeAmount);

        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        vm.expectRevert(
            abi.encodeWithSelector(
                IStaking.Staking__MinStakeAmountBreached.selector, s_depositAmount - minStakeAmount + 1
            )
        );
        s_staking.initiateUnstake(minStakeAmount - 1);
    }

    function test_initiateUnstakeRevertsIfContractIsPaused() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.initiateUnstake(100e18);
    }

    function test_completeUnstakeSucceedsAfterUnstakingPeriod() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        uint256 initialTokenBalance = s_token.balanceOf(s_staker);

        vm.prank(s_staker);
        s_staking.completeUnstake(1);

        assertEq(s_token.balanceOf(s_staker), initialTokenBalance + sharesToUnstake);

        IStaking.UnstakingRequest memory request = s_staking.getUnstakingrequest(s_staker, 1);
        assertTrue(request.fulfilled);

        assertEq(s_staking.balanceOf(address(s_staking)), 0);
        assertEq(s_staking.totalSupply(), s_depositAmount - sharesToUnstake);
    }

    function test_completeUnstakeEmitsUnstakeCompletedEvent() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakeCompleted(s_staker, 1, sharesToUnstake, sharesToUnstake);

        vm.prank(s_staker);
        s_staking.completeUnstake(1);
    }

    function test_completeUnstakeRevertsIfUnstakingPeriodNotElapsed() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.prank(s_staker);
        vm.expectRevert(IStaking.Staking__UnstakingPeriodNotElapsed.selector);
        s_staking.completeUnstake(1);

        vm.warp(block.timestamp + s_unstakingPeriod - 1);
        vm.prank(s_staker);
        vm.expectRevert(IStaking.Staking__UnstakingPeriodNotElapsed.selector);
        s_staking.completeUnstake(1);
    }

    function test_completeUnstakeRevertsIfRequestDoesNotExist() external {
        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(IStaking.Staking__InvalidUnstakingRequestId.selector, 1, 0));
        s_staking.completeUnstake(1);
    }

    function test_completeUnstakeRevertsIfRequestAlreadyFulfilled() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.prank(s_staker);
        s_staking.completeUnstake(1);

        vm.prank(s_staker);
        vm.expectRevert(
            abi.encodeWithSelector(
                IStaking.Staking__UnstakingRequestAlreadyFulfilled.selector, 400e18, block.timestamp - 1
            )
        );
        s_staking.completeUnstake(1);
    }

    function test_completeUnstakeRevertsIfRequestWasCancelled() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.prank(s_staker);
        s_staking.cancelUnstake(1);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(IStaking.Staking__UnstakingRequestCancelled.selector, 1));
        s_staking.completeUnstake(1);
    }

    function test_completeUnstakeRevertsIfContractIsPaused() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.completeUnstake(1);
    }

    function test_cancelUnstakeSucceedsBeforeUnstakingPeriod() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        vm.prank(s_staker);
        s_staking.cancelUnstake(1);

        assertEq(s_staking.balanceOf(s_staker), s_depositAmount);
        assertEq(s_staking.balanceOf(address(s_staking)), 0);

        IStaking.UnstakingRequest memory request = s_staking.getUnstakingrequest(s_staker, 1);
        assertTrue(request.cancelled);
    }

    function test_cancelUnstakeEmitsUnstakeCancelledEvent() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        vm.expectEmit(true, true, true, true);
        emit IStaking.UnstakeCancelled(s_staker, 1, sharesToUnstake);

        vm.prank(s_staker);
        s_staking.cancelUnstake(1);
    }

    function test_cancelUnstakeSucceedsAfterUnstakingPeriod() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 400e18;
        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.prank(s_staker);
        s_staking.cancelUnstake(1);

        assertEq(s_staking.balanceOf(s_staker), s_depositAmount);
    }

    function test_cancelUnstakeRevertsIfRequestDoesNotExist() external {
        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(IStaking.Staking__InvalidUnstakingRequestId.selector, 1, 0));
        s_staking.cancelUnstake(1);
    }

    function test_cancelUnstakeRevertsIfRequestAlreadyFulfilled() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.warp(block.timestamp + s_unstakingPeriod + 1);

        vm.prank(s_staker);
        s_staking.completeUnstake(1);

        vm.prank(s_staker);
        vm.expectRevert(
            abi.encodeWithSelector(
                IStaking.Staking__UnstakingRequestAlreadyFulfilled.selector, 400e18, block.timestamp - 1
            )
        );
        s_staking.cancelUnstake(1);
    }

    function test_cancelUnstakeRevertsIfRequestAlreadyCancelled() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.prank(s_staker);
        s_staking.cancelUnstake(1);

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(IStaking.Staking__UnstakingRequestCancelled.selector, 1));
        s_staking.cancelUnstake(1);
    }

    function test_cancelUnstakeRevertsIfContractIsPaused() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(400e18);

        vm.prank(s_owner);
        s_staking.pause();

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.cancelUnstake(1);
    }

    function test_transferRevertsWhenContractIsPaused() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_owner);
        s_staking.pause();

        address recipient = makeAddr("recipient");

        vm.prank(s_staker);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.transfer(recipient, 100e18);
    }

    function test_transferFromRevertsWhenContractIsPaused() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        address spender = makeAddr("spender");
        vm.prank(s_staker);
        s_staking.approve(spender, 100e18);

        vm.prank(s_owner);
        s_staking.pause();

        address recipient = makeAddr("recipient");

        vm.prank(spender);
        vm.expectRevert(Pausable.EnforcedPause.selector);
        s_staking.transferFrom(s_staker, recipient, 100e18);
    }
}
