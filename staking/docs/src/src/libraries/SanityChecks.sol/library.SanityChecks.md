# SanityChecks
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/a4f1b88249f63be26926e7ed80ebbc66ee200080/src/libraries/SanityChecks.sol)

**Author:**
mgnfy-view.

Library for common validation checks across contracts.


## Functions
### requireNotAddressZero

Validates that an address is not the zero address.


```solidity
function requireNotAddressZero(address _address) internal pure;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_address`|`address`|The address to validate.|


### requireNotValueZero

Validates that a uint256 value is not zero.


```solidity
function requireNotValueZero(uint256 _value) internal pure;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_value`|`uint256`|The value to validate.|


## Errors
### SanityChecks__AddressZero

```solidity
error SanityChecks__AddressZero();
```

### SanityChecks__ValueZero

```solidity
error SanityChecks__ValueZero();
```

