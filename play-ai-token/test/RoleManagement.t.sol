// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IAccessControl } from "@openzeppelin-contracts-5.3.0/access/IAccessControl.sol";

import { BaseTest } from "@test/utils/BaseTest.sol";

contract RoleManagementTests is BaseTest {
    function test_onlyDefaultAdminCanGrantMinterRole() external {
        address notAdmin = makeAddr("notAdmin");
        bytes32 defaultAdminRole = bytes32(0);
        bytes32 minterRole = s_token.getMinterRole();

        vm.startPrank(notAdmin);
        vm.expectRevert(
            abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, notAdmin, defaultAdminRole)
        );
        s_token.grantRole(minterRole, notAdmin);
        vm.stopPrank();
    }

    function test_onlyDefaultAdminCanGrantDefaultAdminRole() external {
        address notAdmin = makeAddr("notAdmin");
        bytes32 defaultAdminRole = bytes32(0);

        vm.startPrank(notAdmin);
        vm.expectRevert(
            abi.encodeWithSelector(IAccessControl.AccessControlUnauthorizedAccount.selector, notAdmin, defaultAdminRole)
        );
        s_token.grantRole(defaultAdminRole, notAdmin);
        vm.stopPrank();
    }

    function test_grantingMinterRoleSucceeds() external {
        bytes32 minterRole = s_token.getMinterRole();

        vm.startPrank(s_initialAdmin);
        s_token.grantRole(minterRole, s_user);
        vm.stopPrank();

        assertTrue(s_token.hasRole(minterRole, s_user));
    }

    function test_grantingDefaultAdminRoleSucceeds() external {
        bytes32 defaultAdminRole = bytes32(0);

        vm.startPrank(s_initialAdmin);
        s_token.grantRole(defaultAdminRole, s_user);
        vm.stopPrank();

        assertTrue(s_token.hasRole(defaultAdminRole, s_user));
    }

    function test_revokingMinterRoleSucceeds() external {
        bytes32 minterRole = s_token.getMinterRole();

        vm.startPrank(s_initialAdmin);
        s_token.revokeRole(minterRole, s_minter);
        vm.stopPrank();

        assertFalse(s_token.hasRole(minterRole, s_minter));
    }

    function test_revokingDefaultAdminRoleSucceeds() external {
        bytes32 defaultAdminRole = bytes32(0);

        vm.startPrank(s_initialAdmin);
        s_token.revokeRole(defaultAdminRole, s_initialAdmin);
        vm.stopPrank();

        assertFalse(s_token.hasRole(defaultAdminRole, s_initialAdmin));
    }
}
