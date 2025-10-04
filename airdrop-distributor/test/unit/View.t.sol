// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { StakingVault } from "@test/mocks/StakingVault.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";
import { Test } from "forge-std-1.10.0/src/Test.sol";

contract AirdropDistributorViewTest is BaseTest {
    function test_gettingAirdropTokenReturnsCorrectAddress() external view {
        assertEq(s_distributor.getAirdropToken(), address(s_token));
    }

    function test_gettingAirdropSignerReturnsInitialSigner() external view {
        assertEq(s_distributor.getAirdropSigner(), s_airdropSigner);
    }

    function test_gettingAirdropSignerReturnsUpdatedSigner() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_owner);
        s_distributor.setAirdropSigner(newSigner);

        assertEq(s_distributor.getAirdropSigner(), newSigner);
    }

    function test_gettingStakingVaultReturnsInitialVault() external view {
        assertEq(s_distributor.getStakingVault(), address(s_stakingVault));
    }

    function test_gettingStakingVaultReturnsUpdatedVault() external {
        StakingVault newVault = new StakingVault(s_token, "New Vault", "NV");

        vm.prank(s_owner);
        s_distributor.setStakingVault(address(newVault));

        assertEq(s_distributor.getStakingVault(), address(newVault));
    }

    function test_nextNonceInitialValueIsOne() external {
        assertEq(s_distributor.getNextNonce(s_user), 1);
        assertEq(s_distributor.getNextNonce(s_owner), 1);
        assertEq(s_distributor.getNextNonce(makeAddr("random")), 1);
    }

    function test_gettingNextNonceIncrementsAfterClaim() external {
        uint256 amount = 100e18;
        s_token.mint(address(s_distributor), amount);

        uint256 deadline = block.timestamp + 1 hours;
        uint256 nonceBefore = s_distributor.getNextNonce(s_user);
        bytes memory signature = _getClaimSignature(s_user, amount, nonceBefore, deadline);

        vm.prank(s_user);
        s_distributor.claim(amount, deadline, signature, false);

        uint256 nonceAfter = s_distributor.getNextNonce(s_user);
        assertEq(nonceAfter, nonceBefore + 1);
        assertEq(nonceAfter, 2);
    }

    function test_gettingClaimStructHash() external view {
        address user = s_user;
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_distributor.getClaimStructHash(user, amount, nonce, deadline);
        bytes32 hash2 = s_distributor.getClaimStructHash(user, amount, nonce, deadline);

        assertEq(hash1, hash2);
    }

    function test_gettingClaimStructHashForDifferentUsers() external {
        address user1 = makeAddr("user1");
        address user2 = makeAddr("user2");
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_distributor.getClaimStructHash(user1, amount, nonce, deadline);
        bytes32 hash2 = s_distributor.getClaimStructHash(user2, amount, nonce, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingClaimStructHashForDifferentAmounts() external view {
        address user = s_user;
        uint256 amount1 = 1000e18;
        uint256 amount2 = 2000e18;
        uint256 nonce = 1;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_distributor.getClaimStructHash(user, amount1, nonce, deadline);
        bytes32 hash2 = s_distributor.getClaimStructHash(user, amount2, nonce, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingClaimStructHashForDifferentNonces() external view {
        address user = s_user;
        uint256 amount = 1000e18;
        uint256 nonce1 = 1;
        uint256 nonce2 = 2;
        uint256 deadline = block.timestamp + 1 hours;

        bytes32 hash1 = s_distributor.getClaimStructHash(user, amount, nonce1, deadline);
        bytes32 hash2 = s_distributor.getClaimStructHash(user, amount, nonce2, deadline);

        assertTrue(hash1 != hash2);
    }

    function test_gettingClaimStructHashForDifferentDeadlines() external view {
        address user = s_user;
        uint256 amount = 1000e18;
        uint256 nonce = 1;
        uint256 deadline1 = block.timestamp + 1 hours;
        uint256 deadline2 = block.timestamp + 2 hours;

        bytes32 hash1 = s_distributor.getClaimStructHash(user, amount, nonce, deadline1);
        bytes32 hash2 = s_distributor.getClaimStructHash(user, amount, nonce, deadline2);

        assertTrue(hash1 != hash2);
    }
}
