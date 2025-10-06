# PlayAI
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/1bb6893ed6b8e28207e0a5fd928a75ef8b497c51/src/PlayAI.sol)

**Inherits:**
ERC20Permit, AccessControl, [IPlayAI](/home/sahil/Projects/freelance/evm/play-ai-tge-contracts/play-ai-token/docs/src/src/interfaces/IPlayAI.sol/interface.IPlayAI.md)

**Author:**
mgnfy-view.

Customised ERC20 token contract for Play AI's TGE.


## State Variables
### MINTER_ROLE
*Minter role that can mint tokens to arbitrary addresses.*


```solidity
bytes32 internal constant MINTER_ROLE = keccak256("MINTER_ROLE");
```


### i_targetTotalSupply
*The target total supply of the token.*


```solidity
uint256 internal immutable i_targetTotalSupply;
```


## Functions
### constructor

*Initializes the contract.*


```solidity
constructor(
    string memory _name,
    string memory _symbol,
    uint256 _targetTotalSupply,
    address _initialAdmin
)
    ERC20(_name, _symbol)
    ERC20Permit(_name);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_name`|`string`|The token name.|
|`_symbol`|`string`|The token symbol.|
|`_targetTotalSupply`|`uint256`|The token's target total supply.|
|`_initialAdmin`|`address`|Initial admin. Admin can grant and revoke minter roles to addresses.|


### mint

Allows minters to mint tokens to arbitrary addresses as long as the total
supply stays under or equal to the target total supply.


```solidity
function mint(address[] memory _addresses, uint256[] memory _amounts) external onlyRole(MINTER_ROLE);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_addresses`|`address[]`|The addresses to mint the tokens to.|
|`_amounts`|`uint256[]`|The amount of tokens to mint to addresses.|


### getMinterRole

Gets the minter role identifier.


```solidity
function getMinterRole() external pure returns (bytes32);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`bytes32`|The bytes32 minter role identifier.|


### getTargetTotalSupply

Gets the target total supply.


```solidity
function getTargetTotalSupply() external view returns (uint256);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|The target total supply.|


