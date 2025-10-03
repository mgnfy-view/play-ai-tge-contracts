// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SanityChecks.
/// @author mgnfy-view.
/// @notice Library for common validation checks across contracts.
library SanityChecks {
    error SanityChecks__AddressZero();
    error SanityChecks__ValueZero();

    /// @notice Validates that an address is not the zero address.
    /// @param _address The address to validate.
    function requireNotAddressZero(address _address) internal pure {
        if (_address == address(0)) revert SanityChecks__AddressZero();
    }

    /// @notice Validates that a uint256 value is not zero.
    /// @param _value The value to validate.
    function requireNotValueZero(uint256 _value) internal pure {
        if (_value == 0) revert SanityChecks__ValueZero();
    }
}
