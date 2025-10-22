// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { Test } from "forge-std-1.9.7/src/Test.sol";

import { IStakingRewardsManager } from "@src/interfaces/IStakingRewardsManager.sol";

import { Staking } from "@src/Staking.sol";
import { StakingRewardsManager } from "@src/StakingRewardsManager.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingRewardsManagerAdminControlsTest is BaseTest {
    Token internal s_otherToken;
    uint256 internal s_yieldAmount;
    uint256 internal s_distributionSegments;
    uint256 internal s_segmentPeriod;

    function setUp() public override {
        super.setUp();

        s_yieldAmount = 1000e18;
        s_distributionSegments = 10;
        s_segmentPeriod = 1 days;

        // Create another token for withdrawal tests
        s_otherToken = new Token("Other Token", "OTHER");

        s_token.mint(s_owner, 10000e18);
        s_otherToken.mint(address(s_stakingRewardsManager), 5000e18);

        vm.prank(s_owner);
        s_token.approve(address(s_stakingRewardsManager), type(uint256).max);

        uint256 skipBy = 100 days;
        skip(skipBy);
    }

    function test_ownerCanSetStakingVault() external {
        address newVault = address(new Staking(s_owner, address(s_token), "NewVault", "NV", 7 days, 0));

        vm.prank(s_owner);
        s_stakingRewardsManager.setStakingVault(newVault);

        assertEq(s_stakingRewardsManager.getStakingVault(), newVault);
    }

    function test_setStakingVaultEmitsStakingVaultSetEvent() external {
        address newVault = address(new Staking(s_owner, address(s_token), "NewVault", "NV", 7 days, 0));

        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.StakingVaultSet(newVault);

        vm.prank(s_owner);
        s_stakingRewardsManager.setStakingVault(newVault);
    }

    function test_setStakingVaultRevertsIfCalledByNonOwner() external {
        address newVault = makeAddr("newVault");

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_stakingRewardsManager.setStakingVault(newVault);
    }

    function test_setStakingVaultRevertsIfNewVaultIsZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_stakingRewardsManager.setStakingVault(address(0));
    }

    function test_setStakingVaultRevertsIfNewVaultHasDifferentStakingAsset() external {
        address newVault = address(new Staking(s_owner, makeAddr("unsupportedToken"), "NewVault", "NV", 7 days, 0));

        vm.prank(s_owner);
        vm.expectRevert(
            abi.encodeWithSelector(IStakingRewardsManager.StakingRewardsManager__InvalidStakingVault.selector, newVault)
        );
        s_stakingRewardsManager.setStakingVault(newVault);
    }

    function test_ownerCanWithdrawTokens() external {
        uint256 withdrawAmount = 1000e18;
        address recipient = makeAddr("recipient");

        uint256 initialBalance = s_otherToken.balanceOf(recipient);

        vm.prank(s_owner);
        s_stakingRewardsManager.withdraw(address(s_otherToken), recipient, withdrawAmount);

        assertEq(s_otherToken.balanceOf(recipient), initialBalance + withdrawAmount);
        assertEq(s_otherToken.balanceOf(address(s_stakingRewardsManager)), 5000e18 - withdrawAmount);
    }

    function test_withdrawEmitsWithdrawnEvent() external {
        uint256 withdrawAmount = 1000e18;
        address recipient = makeAddr("recipient");

        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.Withdrawn(address(s_otherToken), recipient, withdrawAmount);

        vm.prank(s_owner);
        s_stakingRewardsManager.withdraw(address(s_otherToken), recipient, withdrawAmount);
    }

    function test_withdrawRevertsIfCalledByNonOwner() external {
        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_stakingRewardsManager.withdraw(address(s_otherToken), s_staker, 1000e18);
    }

    function test_withdrawRevertsIfTokenIsStakingAsset() external {
        vm.prank(s_owner);
        vm.expectRevert(IStakingRewardsManager.StakingRewardsManager__CannotWithdrawStakingAsset.selector);
        s_stakingRewardsManager.withdraw(address(s_token), s_owner, 0);
    }

    function test_withdrawCanWithdrawZeroAmount() external {
        uint256 initialBalance = s_otherToken.balanceOf(s_owner);

        vm.prank(s_owner);
        s_stakingRewardsManager.withdraw(address(s_otherToken), s_owner, 0);

        assertEq(s_otherToken.balanceOf(s_owner), initialBalance);
    }

    function test_ownerCanDepositYield() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();

        assertEq(distribution.distributionAmount, s_yieldAmount);
        assertEq(distribution.distributionSegmentAmount, s_yieldAmount / s_distributionSegments);
        assertEq(distribution.distributionSegments, s_distributionSegments);
        assertEq(distribution.segmentPeriod, s_segmentPeriod);
        assertEq(distribution.currentSegment, 1); // First segment distributed immediately
        assertEq(distribution.distributedSoFar, s_yieldAmount / s_distributionSegments);
    }

    function test_depositYieldEmitsYieldDepositedEvent() external {
        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.YieldDeposited(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);
    }

    function test_depositYieldRevertsIfCalledByNonOwner() external {
        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);
    }

    function test_depositYieldRevertsIfAmountIsZero() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_stakingRewardsManager.depositYield(0, s_distributionSegments, s_segmentPeriod);
    }

    function test_depositYieldRevertsIfDistributionSegmentsIsZero() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_stakingRewardsManager.depositYield(s_yieldAmount, 0, s_segmentPeriod);
    }

    function test_depositYieldRevertsIfSegmentPeriodIsZero() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, 0);
    }

    function test_depositYieldRevertsIfDistributionIsInProgress() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.prank(s_owner);
        vm.expectRevert(IStakingRewardsManager.StakingRewardsManager__DistributionInProgress.selector);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);
    }

    function test_depositYieldDistributesFirstSegmentImmediately() external {
        uint256 stakingVaultInitialBalance = s_token.balanceOf(address(s_staking));

        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        uint256 expectedSegmentAmount = s_yieldAmount / s_distributionSegments;
        assertEq(s_token.balanceOf(address(s_staking)), stakingVaultInitialBalance + expectedSegmentAmount);
    }

    function test_depositYieldEmitsYieldDistributedEventForFirstSegment() external {
        uint256 expectedSegmentAmount = s_yieldAmount / s_distributionSegments;

        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.YieldDistributed(expectedSegmentAmount, 1, block.timestamp);

        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);
    }

    function test_depositYieldCanBeCalledAfterDistributionCompletes() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(1000e18, 2, 1 days);

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(2000e18, 5, 2 days);

        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();
        assertEq(distribution.distributionAmount, 2000e18);
        assertEq(distribution.distributionSegments, 5);
    }

    function test_ownerCanDistributeYield() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.warp(block.timestamp + s_segmentPeriod + 1);

        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();
        assertEq(distribution.currentSegment, 2);
    }

    function test_distributeYieldCanbeCalledByNonOwner() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.warp(block.timestamp + s_segmentPeriod + 1);

        vm.prank(s_staker);
        s_stakingRewardsManager.distributeYield();

        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();
        assertEq(distribution.currentSegment, 2);
    }

    function test_distributeYieldRevertsIfNoDistributionInProgress() external {
        vm.prank(s_owner);
        vm.expectRevert(IStakingRewardsManager.StakingRewardsManager__NoDistributionInProgress.selector);
        s_stakingRewardsManager.distributeYield();
    }

    function test_distributeYieldRevertsIfTimeNotElapsed() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.prank(s_owner);
        vm.expectRevert(IStakingRewardsManager.StakingRewardsManager__TimeLeftForNextDistributionSegment.selector);
        s_stakingRewardsManager.distributeYield();
    }

    function test_distributeYieldRevertsIfDistributionCompleted() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(1000e18, 2, 1 days);

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        vm.expectRevert();
        s_stakingRewardsManager.distributeYield();
    }

    function test_ownerCanCancelDistribution() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        address recipient = makeAddr("recipient");
        uint256 distributedAmount = s_yieldAmount / s_distributionSegments;
        uint256 expectedRefund = s_yieldAmount - distributedAmount;

        vm.prank(s_owner);
        s_stakingRewardsManager.cancelDistribution(recipient);

        assertEq(s_token.balanceOf(recipient), expectedRefund);

        IStakingRewardsManager.Distribution memory distribution = s_stakingRewardsManager.getCurrentDistribution();
        assertEq(distribution.distributionAmount, 0);
        assertEq(distribution.currentSegment, 0);
    }

    function test_cancelDistributionEmitsDistributionCancelledEvent() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.expectEmit(true, true, true, true);
        emit IStakingRewardsManager.DistributionCancelled();

        vm.prank(s_owner);
        s_stakingRewardsManager.cancelDistribution(s_owner);
    }

    function test_cancelDistributionRevertsIfCalledByNonOwner() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(s_yieldAmount, s_distributionSegments, s_segmentPeriod);

        vm.prank(s_staker);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_staker));
        s_stakingRewardsManager.cancelDistribution(s_staker);
    }

    function test_cancelDistributionRevertsIfNoDistributionInProgress() external {
        vm.prank(s_owner);
        vm.expectRevert(IStakingRewardsManager.StakingRewardsManager__NoDistributionInProgress.selector);
        s_stakingRewardsManager.cancelDistribution(s_owner);
    }

    function test_cancelDistributionRevertsIfDistributionCompleted() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(1000e18, 2, 1 days);

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        vm.prank(s_owner);
        vm.expectRevert();
        s_stakingRewardsManager.cancelDistribution(s_owner);
    }

    function test_cancelDistributionRefundsCorrectAmount() external {
        vm.prank(s_owner);
        s_stakingRewardsManager.depositYield(1000e18, 10, 1 days);

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(s_owner);
        s_stakingRewardsManager.distributeYield();

        // Cancel and check refund
        address recipient = makeAddr("recipient");
        uint256 distributedAmount = 300e18;
        uint256 expectedRefund = 1000e18 - distributedAmount;

        vm.prank(s_owner);
        s_stakingRewardsManager.cancelDistribution(recipient);

        assertEq(s_token.balanceOf(recipient), expectedRefund);
    }
}
