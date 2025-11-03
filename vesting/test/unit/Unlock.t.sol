// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IVesting } from "@src/interfaces/IVesting.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract VestingUnlockTest is BaseTest {
    uint256 internal s_unlockAmount;
    uint256 internal s_initialBalance;

    function setUp() public override {
        super.setUp();

        s_unlockAmount = 1000e18;
        s_initialBalance = 10000e18;

        s_token.mint(address(s_vesting), s_initialBalance);
    }

    function test_unlockingSucceeds() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        uint256 userBalanceBefore = s_token.balanceOf(s_user);
        uint256 vestingBalanceBefore = s_token.balanceOf(address(s_vesting));

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);

        assertEq(s_token.balanceOf(s_user), userBalanceBefore + s_unlockAmount);
        assertEq(s_token.balanceOf(address(s_vesting)), vestingBalanceBefore - s_unlockAmount);
    }

    function test_unlockingEmitsEvent() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.expectEmit(true, true, false, true);
        emit IVesting.Unlocked(s_user, metadata, s_unlockAmount, deadline, nonce, signature);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);
    }

    function test_unlockingIncrementsNonce() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonceBefore = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonceBefore, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);

        uint256 nonceAfter = s_vesting.getNextNonce(s_user);
        assertEq(nonceAfter, nonceBefore + 1);
    }

    function test_unlockingMultipleTimesByDifferentUsersSucceeds() external {
        address user2 = makeAddr("user2");
        address user3 = makeAddr("user3");
        uint256 deadline = block.timestamp + 1 hours;

        string memory metadata1 = "User 1 Milestone 1 completed: repost PlayAI's tweet";
        uint256 nonce1 = s_vesting.getNextNonce(s_user);
        bytes memory sig1 = _getUnlockSignature(s_user, metadata1, s_unlockAmount, nonce1, deadline);
        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata1, s_unlockAmount, deadline, sig1);

        string memory metadata2 = "User 2 Milestone 1 completed: repost PlayAI's tweet";
        uint256 nonce2 = s_vesting.getNextNonce(user2);
        bytes memory sig2 = _getUnlockSignature(user2, metadata2, s_unlockAmount, nonce2, deadline);
        vm.prank(user2);
        s_vesting.unlock(user2, metadata2, s_unlockAmount, deadline, sig2);

        string memory metadata3 = "User 3 Milestone 1 completed: repost PlayAI's tweet";
        uint256 nonce3 = s_vesting.getNextNonce(user3);
        bytes memory sig3 = _getUnlockSignature(user3, metadata3, s_unlockAmount, nonce3, deadline);
        vm.prank(user3);
        s_vesting.unlock(user3, metadata3, s_unlockAmount, deadline, sig3);

        assertEq(s_token.balanceOf(s_user), s_unlockAmount);
        assertEq(s_token.balanceOf(user2), s_unlockAmount);
        assertEq(s_token.balanceOf(user3), s_unlockAmount);
    }

    function test_unlockingMultipleTimesBySameUserSucceeds() external {
        uint256 deadline = block.timestamp + 1 hours;

        string memory metadata1 = "User 1 Milestone 1 completed: repost PlayAI's tweet";
        uint256 nonce1 = s_vesting.getNextNonce(s_user);
        bytes memory sig1 = _getUnlockSignature(s_user, metadata1, s_unlockAmount, nonce1, deadline);
        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata1, s_unlockAmount, deadline, sig1);

        string memory metadata2 = "User 1 Milestone 2 completed: comment on PlayAI's tweet";
        uint256 nonce2 = s_vesting.getNextNonce(s_user);
        bytes memory sig2 = _getUnlockSignature(s_user, metadata2, s_unlockAmount, nonce2, deadline);
        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata2, s_unlockAmount, deadline, sig2);

        assertEq(s_token.balanceOf(s_user), s_unlockAmount * 2);
        assertEq(s_vesting.getNextNonce(s_user), 3);
    }

    function test_unlockingRevertsIfMetadataIsReused() external {
        uint256 deadline = block.timestamp + 1 hours;

        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 nonce1 = s_vesting.getNextNonce(s_user);
        bytes memory sig1 = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce1, deadline);
        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, sig1);

        uint256 nonce2 = s_vesting.getNextNonce(s_user);
        bytes memory sig2 = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce2, deadline);
        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(IVesting.Vesting__MetadataAlreadyUsed.selector, metadata));
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, sig2);
    }

    function test_unlockingingRevertsIfInvalidSignatureWithWrongSigner() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);

        (, uint256 wrongPrivateKey) = makeAddrAndKey("wrongSigner");
        bytes32 messageHash = s_vesting.getUnlockStructHash(s_user, metadata, s_unlockAmount, nonce, deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(wrongPrivateKey, messageHash);
        bytes memory wrongSignature = abi.encodePacked(r, s, v);

        vm.prank(s_user);
        vm.expectRevert();
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, wrongSignature);
    }

    function test_unlockingRevertsIfInvalidSignatureWithWrongMetadata() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        vm.expectRevert();
        s_vesting.unlock(s_user, string.concat(metadata, "random"), s_unlockAmount + 1, deadline, signature);
    }

    function test_unlockingRevertsIfInvalidSignatureWithWrongAmount() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        vm.expectRevert();
        s_vesting.unlock(s_user, metadata, s_unlockAmount + 1, deadline, signature);
    }

    function test_unlockingRevertsIfInvalidSignatureWithWrongUser() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        address otherUser = makeAddr("otherUser");
        vm.prank(otherUser);
        vm.expectRevert();
        s_vesting.unlock(otherUser, metadata, s_unlockAmount, deadline, signature);
    }

    function test_unlockingRevertsIfInvalidSignatureWithWrongNonce() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 correctNonce = s_vesting.getNextNonce(s_user);
        uint256 wrongNonce = correctNonce + 1;
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, wrongNonce, deadline);

        vm.prank(s_user);
        vm.expectRevert();
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);
    }

    function test_unlockingRevertsOnReplayingSignature() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);

        vm.prank(s_user);
        vm.expectRevert();
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);
    }

    function test_unlockingRevertsWithEmptySignature() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory emptySignature = "";

        vm.prank(s_user);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, emptySignature);
    }

    function test_unlockingRevertsIfDeadlinePassed() external {
        skip(1);

        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp - 1;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(IVesting.Vesting__DeadlinePassed.selector, deadline, block.timestamp));
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);
    }

    function test_unlockingSucceedsWithExactDeadline() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);

        assertEq(s_token.balanceOf(s_user), s_unlockAmount);
    }

    function test_unlockingSucceedsWithFarFutureDeadline() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 365 days;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, s_unlockAmount, nonce, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, s_unlockAmount, deadline, signature);

        assertEq(s_token.balanceOf(s_user), s_unlockAmount);
    }

    function test_unlockingRevertsWithZeroAmount() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, 0, nonce, deadline);

        vm.prank(s_user);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_vesting.unlock(s_user, metadata, 0, deadline, signature);
    }

    function test_unlockingSucceedsWithSmallAmount() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 smallAmount = 1;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, smallAmount, nonce, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, smallAmount, deadline, signature);

        assertEq(s_token.balanceOf(s_user), smallAmount);
    }

    function test_unlockingSucceedsWithMaxAmount() external {
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 maxAmount = s_initialBalance;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, maxAmount, nonce, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, maxAmount, deadline, signature);

        assertEq(s_token.balanceOf(s_user), maxAmount);
        assertEq(s_token.balanceOf(address(s_vesting)), 0);
    }
}
