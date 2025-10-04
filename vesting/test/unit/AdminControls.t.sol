// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";

import { IVesting } from "@src/interfaces/IVesting.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";
import { Token } from "@test/mocks/Token.sol";
import { BaseTest } from "@test/utils/BaseTest.sol";

contract VestingAdminControlsTest is BaseTest {
    function test_settingVestingSignerSucceeds() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_owner);
        s_vesting.setVestingSigner(newSigner);

        assertEq(s_vesting.getVestingSigner(), newSigner);
    }

    function test_settingVestingSignerEmitsEvent() external {
        address newSigner = makeAddr("newSigner");

        vm.expectEmit(true, false, false, false);
        emit IVesting.VestingSignerSet(newSigner);

        vm.prank(s_owner);
        s_vesting.setVestingSigner(newSigner);
    }

    function test_settingVestingSignerRevertsIfNotOwner() external {
        address newSigner = makeAddr("newSigner");

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_user));
        s_vesting.setVestingSigner(newSigner);
    }

    function test_settingVestingSignerRevertsIfZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_vesting.setVestingSigner(address(0));
    }

    function test_settingVestingSignerMultipleTimesSucceeds() external {
        address signer1 = makeAddr("signer1");
        address signer2 = makeAddr("signer2");
        address signer3 = makeAddr("signer3");

        vm.startPrank(s_owner);

        s_vesting.setVestingSigner(signer1);
        assertEq(s_vesting.getVestingSigner(), signer1);

        s_vesting.setVestingSigner(signer2);
        assertEq(s_vesting.getVestingSigner(), signer2);

        s_vesting.setVestingSigner(signer3);
        assertEq(s_vesting.getVestingSigner(), signer3);

        vm.stopPrank();
    }

    function test_settingVestingSignerToSameAddressSucceeds() external {
        vm.prank(s_owner);
        s_vesting.setVestingSigner(s_vestingSigner);

        assertEq(s_vesting.getVestingSigner(), s_vestingSigner);
    }

    function test_withdrawingTokensSucceeds() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_vesting), amount);

        uint256 ownerBalanceBefore = s_token.balanceOf(s_owner);

        vm.prank(s_owner);
        s_vesting.withdrawTokens(address(s_token), amount);

        uint256 ownerBalanceAfter = s_token.balanceOf(s_owner);
        assertEq(ownerBalanceAfter - ownerBalanceBefore, amount);
        assertEq(s_token.balanceOf(address(s_vesting)), 0);
    }

    function test_withdrawingTokensEmitsEvent() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_vesting), amount);

        vm.expectEmit(true, true, true, false);
        emit IVesting.TokensWithdrawn(address(s_token), s_owner, amount);

        vm.prank(s_owner);
        s_vesting.withdrawTokens(address(s_token), amount);
    }

    function test_withdrawingTokensPartialAmountSucceeds() external {
        uint256 totalAmount = 1000e18;
        uint256 withdrawAmount = 300e18;
        s_token.mint(address(s_vesting), totalAmount);

        vm.prank(s_owner);
        s_vesting.withdrawTokens(address(s_token), withdrawAmount);

        assertEq(s_token.balanceOf(address(s_vesting)), totalAmount - withdrawAmount);
        assertEq(s_token.balanceOf(s_owner), withdrawAmount);
    }

    function test_withdrawingDifferentTokenSucceeds() external {
        Token otherToken = new Token("Other Token", "OT");
        uint256 amount = 500e18;
        otherToken.mint(address(s_vesting), amount);

        vm.prank(s_owner);
        s_vesting.withdrawTokens(address(otherToken), amount);

        assertEq(otherToken.balanceOf(s_owner), amount);
        assertEq(otherToken.balanceOf(address(s_vesting)), 0);
    }

    function test_withdrawingTokensRevertsIfNotOwner() external {
        uint256 amount = 1000e18;
        s_token.mint(address(s_vesting), amount);

        vm.prank(s_user);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, s_user));
        s_vesting.withdrawTokens(address(s_token), amount);
    }

    function test_withdrawingTokensRevertsIfZeroAddress() external {
        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__AddressZero.selector);
        s_vesting.withdrawTokens(address(0), 100e18);
    }

    function test_withdrawingTokensRevertsIfZeroAmount() external {
        s_token.mint(address(s_vesting), 1000e18);

        vm.prank(s_owner);
        vm.expectRevert(SanityChecks.SanityChecks__ValueZero.selector);
        s_vesting.withdrawTokens(address(s_token), 0);
    }

    function test_withdrawingTokensRevertsIfInsufficientBalance() external {
        uint256 balance = 100e18;
        uint256 withdrawAmount = 200e18;
        s_token.mint(address(s_vesting), balance);

        vm.prank(s_owner);
        vm.expectRevert(
            abi.encodeWithSelector(
                IVesting.Vesting__InsufficientTokenBalance.selector, address(s_token), balance, withdrawAmount
            )
        );
        s_vesting.withdrawTokens(address(s_token), withdrawAmount);
    }

    function test_withdrawingTokensMultipleTimesSucceeds() external {
        uint256 totalAmount = 1000e18;
        s_token.mint(address(s_vesting), totalAmount);

        vm.startPrank(s_owner);

        s_vesting.withdrawTokens(address(s_token), 200e18);
        assertEq(s_token.balanceOf(address(s_vesting)), 800e18);

        s_vesting.withdrawTokens(address(s_token), 300e18);
        assertEq(s_token.balanceOf(address(s_vesting)), 500e18);

        s_vesting.withdrawTokens(address(s_token), 500e18);
        assertEq(s_token.balanceOf(address(s_vesting)), 0);

        vm.stopPrank();

        assertEq(s_token.balanceOf(s_owner), totalAmount);
    }
}
