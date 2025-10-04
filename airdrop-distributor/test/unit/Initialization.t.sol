// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { AirdropDistributor } from "@src/AirdropDistributor.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract AirdropDistributorInitializationTest is BaseTest {
    function test_initializesWithCorrectOwner() external view {
        assertEq(s_distributor.owner(), s_owner);
    }

    function test_initializesWithCorrectAirdropToken() external view {
        assertEq(s_distributor.getAirdropToken(), address(s_token));
    }

    function test_initializesWithCorrectAirdropSigner() external view {
        assertEq(s_distributor.getAirdropSigner(), s_airdropSigner);
    }

    function test_initializesWithCorrectStakingVault() external view {
        assertEq(s_distributor.getStakingVault(), address(s_stakingVault));
    }

    function test_initializesWithZeroNonces() external view {
        assertEq(s_distributor.getNextNonce(s_user), 1);
        assertEq(s_distributor.getNextNonce(s_owner), 1);
        assertEq(s_distributor.getNextNonce(s_airdropSigner), 1);
    }

    function test_revertIfAirdropTokenIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new AirdropDistributor(s_owner, address(0), s_airdropSigner, address(s_stakingVault));
    }

    function test_revertIfAirdropSignerIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new AirdropDistributor(s_owner, address(s_token), address(0), address(s_stakingVault));
    }

    function test_revertIfStakingVaultIsZero() external {
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        new AirdropDistributor(s_owner, address(s_token), s_airdropSigner, address(0));
    }
}
