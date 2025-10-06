# IPlayAI
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/1bb6893ed6b8e28207e0a5fd928a75ef8b497c51/src/interfaces/IPlayAI.sol)

**Inherits:**
IERC20


## Functions
### mint


```solidity
function mint(address[] memory _addresses, uint256[] memory _amounts) external;
```

### getMinterRole


```solidity
function getMinterRole() external pure returns (bytes32);
```

### getTargetTotalSupply


```solidity
function getTargetTotalSupply() external view returns (uint256);
```

## Errors
### PlayAI__ArrayLengthMismatch

```solidity
error PlayAI__ArrayLengthMismatch();
```

### PlayAI__TargetTotalSupplyBreached

```solidity
error PlayAI__TargetTotalSupplyBreached();
```

