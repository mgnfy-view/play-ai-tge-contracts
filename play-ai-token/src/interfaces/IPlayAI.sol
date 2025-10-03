// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";

interface IPlayAI is IERC20 {
    error PlayAI__ArrayLengthMismatch();
    error PlayAI__TargetTotalSupplyBreached();

    function mint(address[] memory _addresses, uint256[] memory _amounts) external;

    function getMinterRole() external pure returns (bytes32);
    function getTargetTotalSupply() external view returns (uint256);
}
