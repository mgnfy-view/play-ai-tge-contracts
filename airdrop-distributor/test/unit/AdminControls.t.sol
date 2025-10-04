// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseTest } from "@test/utils/BaseTest.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { AirdropDistributor } from "@src/AirdropDistributor.sol";
import { IAirdropDistributor } from "@src/interfaces/IAirdropDistributor.sol";
import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { StakingVault } from "@test/mocks/StakingVault.sol";
import { Token } from "@test/mocks/Token.sol";
import { Test } from "forge-std-1.10.0/src/Test.sol";

contract AirdropDistributorAdminControlsTest is BaseTest {
    function test_settingAirdropSignerSucceeds() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_owner);
        s_distributor.setAirdropSigner(newSigner);

        assertEq(s_distributor.getAirdropSigner(), newSigner);
    }

    function test_settingAirdropSignerEmitsEvent() external {
        address newSigner = makeAddr("newSigner");

        vm.expectEmit(true, false, false, false);
        emit IAirdropDistributor.AirdropSignerSet(newSigner);

        vm.prank(s_owner);
        s_distributor.setAirdropSigner(newSigner);
    }

    function test_settingAirdropSignerRevertsIfNotOwner() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_user));
        s_distributor.setAirdropSigner(newSigner);
    }

    function test_settingAirdropSignerRevertsIfZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_distributor.setAirdropSigner(address(0));
    }

    function test_settingAirdropSignerMultipleTimesSucceeds() external {
        address signer1 = makeAddr("signer1");
        address signer2 = makeAddr("signer2");
        address signer3 = makeAddr("signer3");

        vm.startPrank(s_owner);

        s_distributor.setAirdropSigner(signer1);
        assertEq(s_distributor.getAirdropSigner(), signer1);

        s_distributor.setAirdropSigner(signer2);
        assertEq(s_distributor.getAirdropSigner(), signer2);

        s_distributor.setAirdropSigner(signer3);
        assertEq(s_distributor.getAirdropSigner(), signer3);

        vm.stopPrank();
    }

    function test_settingAirdropSignerToSameAddressSucceeds() external {
        vm.prank(s_owner);
        s_distributor.setAirdropSigner(s_airdropSigner);

        assertEq(s_distributor.getAirdropSigner(), s_airdropSigner);
    }

    function test_settingStakingVaultSucceeds() external {
        StakingVault newVault = new StakingVault(s_token, "New Vault", "NV");

        vm.prank(s_owner);
        s_distributor.setStakingVault(address(newVault));

        assertEq(s_distributor.getStakingVault(), address(newVault));
    }

    function test_settingStakingVaultEmitsEvent() external {
        StakingVault newVault = new StakingVault(s_token, "New Vault", "NV");

        vm.expectEmit(true, false, false, false);
        emit IAirdropDistributor.StakingVaultSet(address(newVault));

        vm.prank(s_owner);
        s_distributor.setStakingVault(address(newVault));
    }

    function test_settingStakingVaultRevertsIfNotOwner() external {
        StakingVault newVault = new StakingVault(s_token, "New Vault", "NV");

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_user));
        s_distributor.setStakingVault(address(newVault));
    }

    function test_settingStakingVaultRevertsIfZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_distributor.setStakingVault(address(0));
    }

    function test_settingStakingVaultMultipleTimesSucceeds() external {
        StakingVault vault1 = new StakingVault(s_token, "Vault1", "V1");
        StakingVault vault2 = new StakingVault(s_token, "Vault2", "V2");
        StakingVault vault3 = new StakingVault(s_token, "Vault3", "V3");

        vm.startPrank(s_owner);

        s_distributor.setStakingVault(address(vault1));
        assertEq(s_distributor.getStakingVault(), address(vault1));

        s_distributor.setStakingVault(address(vault2));
        assertEq(s_distributor.getStakingVault(), address(vault2));

        s_distributor.setStakingVault(address(vault3));
        assertEq(s_distributor.getStakingVault(), address(vault3));

        vm.stopPrank();
    }

    function test_settingStakingVaultRevertsIfVaultUsesDifferentAsset() external {
        Token newToken = new Token("New Token", "NT");
        StakingVault newVault = new StakingVault(newToken, "New Vault", "NV");

        vm.prank(s_owner);
        vm.expectRevert(IAirdropDistributor.AirdropDistributor__UnsupportedStakingVault.selector);
        s_distributor.setStakingVault(address(newVault));
    }

    function test_withdrawingTokensSucceeds() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_distributor), amount);

        uint256 ownerBalanceBefore = s_token.balanceOf(s_owner);

        vm.prank(s_owner);
        s_distributor.withdrawTokens(address(s_token), amount);

        uint256 ownerBalanceAfter = s_token.balanceOf(s_owner);
        assertEq(ownerBalanceAfter - ownerBalanceBefore, amount);
        assertEq(s_token.balanceOf(address(s_distributor)), 0);
    }

    function test_withdrawingTokensEmitsEvent() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_distributor), amount);

        vm.expectEmit(true, true, true, false);
        emit IAirdropDistributor.TokensWithdrawn(address(s_token), s_owner, amount);

        vm.prank(s_owner);
        s_distributor.withdrawTokens(address(s_token), amount);
    }

    function test_withdrawingTokensPartialAmountSucceeds() external {
        uint256 totalAmount = 1000e18;
        uint256 withdrawAmount = 300e18;
        s_token.mint(address(s_distributor), totalAmount);

        vm.prank(s_owner);
        s_distributor.withdrawTokens(address(s_token), withdrawAmount);

        assertEq(s_token.balanceOf(address(s_distributor)), totalAmount - withdrawAmount);
        assertEq(s_token.balanceOf(s_owner), withdrawAmount);
    }

    function test_withdrawingDifferentTokenSucceeds() external {
        Token otherToken = new Token("Other Token", "OT");
        uint256 amount = 500e18;
        otherToken.mint(address(s_distributor), amount);

        vm.prank(s_owner);
        s_distributor.withdrawTokens(address(otherToken), amount);

        assertEq(otherToken.balanceOf(s_owner), amount);
        assertEq(otherToken.balanceOf(address(s_distributor)), 0);
    }

    function test_withdrawingTokensRevertsIfNotOwner() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_distributor), amount);

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_user));
        s_distributor.withdrawTokens(address(s_token), amount);
    }

    function test_withdrawingTokensRevertsIfZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_distributor.withdrawTokens(address(0), 100e18);
    }

    function test_withdrawingTokensRevertsIfZeroAmount() external {
        s_token.mint(address(s_distributor), 1000e18);

        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_distributor.withdrawTokens(address(s_token), 0);
    }

    function test_withdrawingTokensRevertsIfInsufficientBalance() external {
        uint256 balance = 100e18;
        uint256 withdrawAmount = 200e18;
        s_token.mint(address(s_distributor), balance);

        vm.prank(s_owner);
        vm.expectRevert(
            abi.encodeWithSelector(
                IAirdropDistributor.AirdropDistributor__InsufficientTokenBalance.selector,
                address(s_token),
                balance,
                withdrawAmount
            )
        );
        s_distributor.withdrawTokens(address(s_token), withdrawAmount);
    }

    function test_withdrawingTokensMultipleTimesSucceeds() external {
        uint256 totalAmount = 1000e18;
        s_token.mint(address(s_distributor), totalAmount);

        vm.startPrank(s_owner);

        s_distributor.withdrawTokens(address(s_token), 200e18);
        assertEq(s_token.balanceOf(address(s_distributor)), 800e18);

        s_distributor.withdrawTokens(address(s_token), 300e18);
        assertEq(s_token.balanceOf(address(s_distributor)), 500e18);

        s_distributor.withdrawTokens(address(s_token), 500e18);
        assertEq(s_token.balanceOf(address(s_distributor)), 0);

        vm.stopPrank();

        assertEq(s_token.balanceOf(s_owner), totalAmount);
    }
}
