// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IAccessControl } from "@openzeppelin-contracts-5.3.0/access/IAccessControl.sol";

import { IPlayAI } from "@src/interfaces/IPlayAI.sol";

import { BaseTest } from "@test/utils/BaseTest.sol";

contract MintingTests is BaseTest {
    function test_checkOnlyMinterCanMint() external {
        address notMinter = makeAddr("notMinter");

        address[] memory users = new address[](1);
        users[0] = notMinter;
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 1_000e18;
        vm.startPrank(notMinter);
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, notMinter, s_token.getMinterRole()
            )
        );
        s_token.mint(users, amounts);
        vm.stopPrank();
    }

    function test_mintingSucceeds() external {
        address[] memory users = new address[](1);
        users[0] = s_user;
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 1_000e18;
        vm.startPrank(s_minter);
        s_token.mint(users, amounts);
        vm.stopPrank();

        assertEq(s_token.balanceOf(s_user), amounts[0]);
    }

    function test_mintingFailsIfAddressesArrayAndAmountsArrayLengthDoNotMatch() external {
        address[] memory users = new address[](1);
        users[0] = s_user;
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 1_000e18;
        amounts[1] = 2_000e18;
        vm.startPrank(s_minter);
        vm.expectRevert(IPlayAI.PlayAI__ArrayLengthMismatch.selector);
        s_token.mint(users, amounts);
        vm.stopPrank();
    }

    function test_cannotBreachTargetTotalSupply() external {
        address[] memory users = new address[](1);
        users[0] = s_user;
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 1_000_000_001e18;
        vm.startPrank(s_minter);
        vm.expectRevert(IPlayAI.PlayAI__TargetTotalSupplyBreached.selector);
        s_token.mint(users, amounts);
        vm.stopPrank();
    }
}
