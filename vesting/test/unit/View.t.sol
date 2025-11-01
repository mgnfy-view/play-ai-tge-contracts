// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseTest } from "@test/utils/BaseTest.sol";

contract VestingViewTest is BaseTest {
    function test_gettingVestingTokenReturnsCorrectAddress() external view {
        assertEq(s_vesting.getVestingToken(), address(s_token));
    }

    function test_gettingVestingSignerReturnsInitialSigner() external view {
        assertEq(s_vesting.getVestingSigner(), s_vestingSigner);
    }

    function test_gettingVestingSignerReturnsUpdatedSigner() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_owner);
        s_vesting.setVestingSigner(newSigner);

        assertEq(s_vesting.getVestingSigner(), newSigner);
    }

    function test_nextNonceInitialValueIsOne() external {
        assertEq(s_vesting.getNextNonce(s_user), 1);
        assertEq(s_vesting.getNextNonce(s_owner), 1);
        assertEq(s_vesting.getNextNonce(makeAddr("random")), 1);
    }

    function test_gettingNextNonceIncrementsAfterUnlock() external {
        uint256 amount = 100e18;
        s_token.mint(address(s_vesting), amount);

        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonceBefore = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, amount, nonceBefore, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, amount, deadline, signature);

        uint256 nonceAfter = s_vesting.getNextNonce(s_user);
        assertEq(nonceAfter, nonceBefore + 1);
        assertEq(nonceAfter, 2);
    }

    function test_gettingMetadataForUnlocks() external {
        uint256 amount = 100e18;
        s_token.mint(address(s_vesting), amount);

        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonceBefore = s_vesting.getNextNonce(s_user);
        bytes memory signature = _getUnlockSignature(s_user, metadata, amount, nonceBefore, deadline);

        vm.prank(s_user);
        s_vesting.unlock(s_user, metadata, amount, deadline, signature);

        string memory actualMetadata = s_vesting.getMetadata(s_user, nonceBefore);
        assertEq(keccak256(bytes(actualMetadata)), keccak256(bytes(metadata)));
    }

    function test_gettingUnlockStructHash() external view {
        address user = s_user;
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce, deadline);
        bytes32 hash2 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce, deadline);

        assertEq(hash1, hash2);
    }

    function test_gettingUnlockStructHashForDifferentUsers() external {
        address user1 = makeAddr("user1");
        address user2 = makeAddr("user2");
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_vesting.getUnlockStructHash(user1, metadata, amount, nonce, deadline);
        bytes32 hash2 = s_vesting.getUnlockStructHash(user2, metadata, amount, nonce, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingUnlockStructHashForDifferentAmounts() external view {
        address user = s_user;
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 amount1 = 1000e18;
        uint256 amount2 = 2000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_vesting.getUnlockStructHash(user, metadata, amount1, nonce, deadline);
        bytes32 hash2 = s_vesting.getUnlockStructHash(user, metadata, amount2, nonce, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingUnlockStructHashForDifferentNonces() external view {
        address user = s_user;
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 amount = 1000e18;
        uint256 nonce1 = 1;
        uint256 nonce2 = 2;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce1, deadline);
        bytes32 hash2 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce2, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingUnlockStructHashForDifferentDeadlines() external view {
        address user = s_user;
        string memory metadata = "Milestone 1 completed: repost PlayAI's tweet";
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline1 = block.timestamp + 1 hours;
        uint256 deadline2 = block.timestamp + 2 hours;

        bytes32 hash1 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce, deadline1);
        bytes32 hash2 = s_vesting.getUnlockStructHash(user, metadata, amount, nonce, deadline2);

        assertTrue(hash1 != hash2);
    }
}
