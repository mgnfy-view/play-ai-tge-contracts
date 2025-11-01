// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IAirdropDistributor } from "@src/interfaces/IAirdropDistributor.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract AirdropDistributorClaimTest is BaseTest {
    uint256 internal s_claimAmount;
    uint256 internal s_initialBalance;

    function setUp() public override {
        super.setUp();

        s_claimAmount = 1000e18;
        s_initialBalance = 10000e18;

        s_token.mint(address(s_distributor), s_initialBalance);
    }

    function test_claimSucceedsOnDirectTransfer() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        uint256 userBalanceBefore = s_token.balanceOf(s_user);
        uint256 distributorBalanceBefore = s_token.balanceOf(address(s_distributor));

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);

        assertEq(s_token.balanceOf(s_user), userBalanceBefore + s_claimAmount);
        assertEq(s_token.balanceOf(address(s_distributor)), distributorBalanceBefore - s_claimAmount);
    }

    function test_claimSucceedsWithStaking() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, true);

        uint256 userSharesBefore = s_stakingVault.balanceOf(s_user);
        uint256 vaultBalanceBefore = s_token.balanceOf(address(s_stakingVault));

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, true);

        assertEq(s_stakingVault.balanceOf(s_user), userSharesBefore + s_claimAmount);
        assertEq(s_token.balanceOf(address(s_stakingVault)), vaultBalanceBefore + s_claimAmount);
        assertEq(s_token.balanceOf(s_user), 0);
    }

    function test_claimingEmitsEventForDirectTransfer() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.expectEmit(true, true, false, true);
        emit IAirdropDistributor.Claimed(s_user, s_claimAmount, deadline, nonce, signature, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);
    }

    function test_claimingEmitsEventWithStaking() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, true);

        vm.expectEmit(true, true, false, true);
        emit IAirdropDistributor.Claimed(s_user, s_claimAmount, deadline, nonce, signature, true);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, true);
    }

    function test_claimingIncrementsNonce() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonceBefore = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonceBefore, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);

        uint256 nonceAfter = s_distributor.getNextNonce(s_user);
        assertEq(nonceAfter, nonceBefore + 1);
    }

    function test_claimingMultipleTimesByDifferentUsersSucceeds() external {
        string memory metadata1 = "Test claim 1";
        string memory metadata2 = "Test claim 2";
        string memory metadata3 = "Test claim 3";
        address user2 = makeAddr("user2");
        address user3 = makeAddr("user3");
        uint256 deadline = block.timestamp + 1 hours;

        uint256 nonce1 = s_distributor.getNextNonce(s_user);
        bytes memory sig1 = _getClaimSignature(s_user, metadata1, s_claimAmount, nonce1, deadline, false);
        vm.prank(s_user);
        s_distributor.claim(s_user, metadata1, s_claimAmount, deadline, sig1, false);

        uint256 nonce2 = s_distributor.getNextNonce(user2);
        bytes memory sig2 = _getClaimSignature(user2, metadata2, s_claimAmount, nonce2, deadline, false);
        vm.prank(user2);
        s_distributor.claim(user2, metadata2, s_claimAmount, deadline, sig2, false);

        uint256 nonce3 = s_distributor.getNextNonce(user3);
        bytes memory sig3 = _getClaimSignature(user3, metadata3, s_claimAmount, nonce3, deadline, false);
        vm.prank(user3);
        s_distributor.claim(user3, metadata3, s_claimAmount, deadline, sig3, false);

        assertEq(s_token.balanceOf(s_user), s_claimAmount);
        assertEq(s_token.balanceOf(user2), s_claimAmount);
        assertEq(s_token.balanceOf(user3), s_claimAmount);
    }

    function test_claimingMultipleTimesBySameUserSucceeds() external {
        string memory metadata1 = "Test claim 1";
        string memory metadata2 = "Test claim 2";
        uint256 deadline = block.timestamp + 1 hours;

        // First claim
        uint256 nonce1 = s_distributor.getNextNonce(s_user);
        bytes memory sig1 = _getClaimSignature(s_user, metadata1, s_claimAmount, nonce1, deadline, false);
        vm.prank(s_user);
        s_distributor.claim(s_user, metadata1, s_claimAmount, deadline, sig1, false);

        // Second claim with new signature
        uint256 nonce2 = s_distributor.getNextNonce(s_user);
        bytes memory sig2 = _getClaimSignature(s_user, metadata2, s_claimAmount, nonce2, deadline, false);
        vm.prank(s_user);
        s_distributor.claim(s_user, metadata2, s_claimAmount, deadline, sig2, false);

        assertEq(s_token.balanceOf(s_user), s_claimAmount * 2);
        assertEq(s_distributor.getNextNonce(s_user), 3);
    }

    function test_claimingRevertsIfInvalidSignatureWithWrongSigner() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);

        (, uint256 wrongPrivateKey) = makeAddrAndKey("wrongSigner");
        bytes32 messageHash = s_distributor.getClaimStructHash(s_user, metadata, s_claimAmount, nonce, deadline, false);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(wrongPrivateKey, messageHash);
        bytes memory wrongSignature = abi.encodePacked(r, s, v);

        vm.prank(s_user);
        vm.expectRevert();
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, wrongSignature, false);
    }

    function test_claimingRevertsIfInvalidSignatureWithReusedMetadata() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;

        // First claim
        uint256 nonce1 = s_distributor.getNextNonce(s_user);
        bytes memory sig1 = _getClaimSignature(s_user, metadata, s_claimAmount, nonce1, deadline, false);
        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, sig1, false);

        // Second claim with same metdata
        uint256 nonce2 = s_distributor.getNextNonce(s_user);
        bytes memory sig2 = _getClaimSignature(s_user, metadata, s_claimAmount, nonce2, deadline, false);
        vm.prank(s_user);
        vm.expectRevert(
            abi.encodeWithSelector(IAirdropDistributor.AirdropDistributor__MetadataAlreadyUsed.selector, metadata)
        );
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, sig2, false);
    }

    function test_claimingRevertsIfInvalidSignatureWithWrongAmount() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.prank(s_user);
        vm.expectRevert();
        s_distributor.claim(s_user, metadata, s_claimAmount + 1, deadline, signature, false);
    }

    function test_claimingRevertsIfInvalidSignatureWithWrongUser() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        address otherUser = makeAddr("otherUser");
        vm.prank(otherUser);
        vm.expectRevert();
        s_distributor.claim(otherUser, metadata, s_claimAmount, deadline, signature, false);
    }

    function test_claimingRevertsIfInvalidSignatureWithWrongNonce() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 correctNonce = s_distributor.getNextNonce(s_user);
        uint256 wrongNonce = correctNonce + 1;
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, wrongNonce, deadline, false);

        vm.prank(s_user);
        vm.expectRevert();
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);
    }

    function test_claimingRevertsOnReplayingSignature() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);

        vm.prank(s_user);
        vm.expectRevert();
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);
    }

    function test_claimingRevertsWithEmptySignature() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory emptySignature = "";

        vm.prank(s_user);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, emptySignature, false);
    }

    function test_claimingRevertsIfDeadlinePassed() external {
        skip(1);

        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp - 1;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.prank(s_user);
        vm.expectRevert(
            abi.encodeWithSelector(
                IAirdropDistributor.AirdropDistributor__DeadlinePassed.selector, deadline, block.timestamp
            )
        );
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);
    }

    function test_claimingSucceedsWithExactDeadline() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);

        assertEq(s_token.balanceOf(s_user), s_claimAmount);
    }

    function test_claimingSucceedsWithFarFutureDeadline() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 365 days;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, s_claimAmount, nonce, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, s_claimAmount, deadline, signature, false);

        assertEq(s_token.balanceOf(s_user), s_claimAmount);
    }

    function test_claimingRevertsWithZeroAmount() external {
        string memory metadata = "Test claim";
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, 0, nonce, deadline, false);

        vm.prank(s_user);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_distributor.claim(s_user, metadata, 0, deadline, signature, false);
    }

    function test_claimingSucceedsWithSmallAmount() external {
        string memory metadata = "Test claim";
        uint256 smallAmount = 1;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, smallAmount, nonce, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, smallAmount, deadline, signature, false);

        assertEq(s_token.balanceOf(s_user), smallAmount);
    }

    function test_claimingSucceedsWithMaxAmount() external {
        string memory metadata = "Test claim";
        uint256 maxAmount = s_initialBalance;
        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonce = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, metadata, maxAmount, nonce, deadline, false);

        vm.prank(s_user);
        s_distributor.claim(s_user, metadata, maxAmount, deadline, signature, false);

        assertEq(s_token.balanceOf(s_user), maxAmount);
        assertEq(s_token.balanceOf(address(s_distributor)), 0);
    }
}
