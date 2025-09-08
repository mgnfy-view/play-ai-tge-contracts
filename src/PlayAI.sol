// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { AccessControl } from "@openzeppelin-contracts-5.3.0/access/AccessControl.sol";
import { ERC20, ERC20Permit } from "@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC20Permit.sol";

import { IPlayAI } from "@src/interfaces/IPlayAI.sol";

/// @title PlayAI.
/// @author mgnfy-view.
/// @notice Customised ERC20 token contract for Play AI's TGE.
contract PlayAI is ERC20Permit, AccessControl, IPlayAI {
    /// @dev Minter role that can mint tokens to arbitrary addresses.
    bytes32 internal constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /// @dev The target total supply of the token.
    uint256 internal immutable i_targetTotalSupply;

    /// @dev Initializes the contract.
    /// @param _name The token name.
    /// @param _symbol The token symbol.
    /// @param _targetTotalSupply The token's target total supply.
    /// @param _initialAdmin Initial admin. Admin can grant and revoke minter roles
    /// to addresses.
    constructor(
        string memory _name,
        string memory _symbol,
        uint256 _targetTotalSupply,
        address _initialAdmin
    )
        ERC20(_name, _symbol)
        ERC20Permit(_name)
    {
        i_targetTotalSupply = _targetTotalSupply;

        _grantRole(DEFAULT_ADMIN_ROLE, _initialAdmin);
    }

    /// @notice Allows minters to mint tokens to arbitrary addresses as long as the total
    /// supply stays under or equal to the target total supply.
    /// @param _addresses The addresses to mint the tokens to.
    /// @param _amounts The amount of tokens to mint to addresses.
    function mint(address[] memory _addresses, uint256[] memory _amounts) external onlyRole(MINTER_ROLE) {
        uint256 addressesArrayLength = _addresses.length;
        if (addressesArrayLength != _amounts.length) revert PlayAI__ArrayLengthMismatch();

        for (uint256 i; i < addressesArrayLength; ++i) {
            _mint(_addresses[i], _amounts[i]);
        }

        if (totalSupply() > i_targetTotalSupply) revert PlayAI__TargetTotalSupplyBreached();
    }

    /// @notice Gets the minter role identifier.
    /// @return The bytes32 minter role identifier.
    function getMinterRole() external pure returns (bytes32) {
        return MINTER_ROLE;
    }

    /// @notice Gets the target total supply.
    /// @return The target total supply.
    function getTargetTotalSupply() external view returns (uint256) {
        return i_targetTotalSupply;
    }
}
