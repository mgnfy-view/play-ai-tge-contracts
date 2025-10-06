# SanityChecks
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/f4fa043946a85652bbc9b8f00e5a0b7e374510a3/src/libraries/SanityChecks.sol)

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

