// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";

import { IStaking } from "@src/interfaces/IStaking.sol";

import { Staking } from "@src/Staking.sol";

import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract StakingViewFunctionsTest is BaseTest {
    uint256 internal s_depositAmount;

    function setUp() public override {
        super.setUp();

        s_depositAmount = 1000e18;

        s_token.mint(s_staker, 10000e18);

        vm.prank(s_staker);
        s_token.approve(address(s_staking), type(uint256).max);
    }

    function test_getMinStakeAmountReturnsCorrectValueAfterInitialization() external view {
        assertEq(s_staking.getMinStakeAmount(), s_minStakeAmount);
    }

    function test_getUnstakingPeriodReturnsCorrectValueAfterInitialization() external view {
        assertEq(s_staking.getUnstakingPeriod(), s_unstakingPeriod);
    }

    function test_getCurrentUnstakingRequestIdReturnsZeroForNewUser() external view {
        assertEq(s_staking.getCurrentUnstakingRequestId(s_staker), 0);
    }

    function test_getCurrentUnstakingRequestIdReturnsCorrectValueAfterSingleRequest() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        vm.prank(s_staker);
        s_staking.initiateUnstake(100e18);

        assertEq(s_staking.getCurrentUnstakingRequestId(s_staker), 1);
    }

    function test_getUnstakingrequestReturnsEmptyStructForNonExistentRequest() external view {
        IStaking.UnstakingRequest memory request = s_staking.getUnstakingrequest(s_staker, 1);

        assertEq(request.shares, 0);
        assertEq(request.unlockTimestamp, 0);
        assertFalse(request.fulfilled);
        assertFalse(request.cancelled);
    }

    function test_getUnstakingrequestReturnsCorrectDataAfterInitiation() external {
        vm.prank(s_staker);
        s_staking.deposit(s_depositAmount, s_staker);

        uint256 sharesToUnstake = 250e18;
        uint256 expectedUnlockTime = block.timestamp + s_unstakingPeriod;

        vm.prank(s_staker);
        s_staking.initiateUnstake(sharesToUnstake);

        IStaking.UnstakingRequest memory request = s_staking.getUnstakingrequest(s_staker, 1);

        assertEq(request.shares, sharesToUnstake);
        assertEq(request.unlockTimestamp, expectedUnlockTime);
        assertFalse(request.fulfilled);
        assertFalse(request.cancelled);
    }

    function test_maxWithdrawAlwaysReturnsZero() external view {
        assertEq(s_staking.maxWithdraw(s_staker), 0);
    }

    function test_maxRedeemAlwaysReturnsZero() external view {
        assertEq(s_staking.maxRedeem(s_staker), 0);
    }
}
