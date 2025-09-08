// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseTest } from "@test/utils/BaseTest.sol";

contract InitializationTests is BaseTest {
    function test_checkInitialization() external view {
        bytes32 defaultAdminRole = bytes32(0);

        assertEq(s_token.name(), s_name);
        assertEq(s_token.symbol(), s_symbol);
        assertEq(s_token.getTargetTotalSupply(), s_targetTotalSupply);
        assertTrue(s_token.hasRole(defaultAdminRole, s_initialAdmin));
        assertTrue(s_token.hasRole(s_token.getMinterRole(), s_minter));
    }
}
