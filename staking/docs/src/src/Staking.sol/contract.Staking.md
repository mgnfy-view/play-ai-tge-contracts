# Staking
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/a4f1b88249f63be26926e7ed80ebbc66ee200080/src/Staking.sol)

**Inherits:**
ERC4626, Ownable, Pausable, [IStaking](/home/sahil/Projects/freelance/evm/play-ai-tge-contracts/staking/docs/src/src/interfaces/IStaking.sol/interface.IStaking.md)

**Author:**
mgnfy-view.

ERC4626 tokenized vault for staking with time-locked withdrawal
mechanism.

*This contract implements a staking system where users deposit tokens
and receive shares. Withdrawals require initiating an unstaking request
that locks shares for a configurable period before they can be redeemed.
This prevents front-running attacks on yield distribution.*


## State Variables
### s_minStakeAmount
*Minimum amount of assets required for a deposit.*


```solidity
uint256 internal s_minStakeAmount;
```


### s_unstakingPeriod
*Time period in seconds that shares must be locked before
withdrawal.*


```solidity
uint256 internal s_unstakingPeriod;
```


### s_currentUnstakingRequestId
*Tracks the current unstaking request ID counter for each user.
Request IDs start at 1 and increment with each new unstaking
request.*


```solidity
mapping(address user => uint256 currentUnstakingRequestId) internal s_currentUnstakingRequestId;
```


### s_unstakingRequests
*Maps users to their unstaking requests by request ID.
Each user can have multiple unstaking requests, indexed by their
request ID.*


```solidity
mapping(address user => mapping(uint256 unstakingRequestId => UnstakingRequest unstakingRequest)) internal
    s_unstakingRequests;
```


## Functions
### constructor

*Initializes the staking contract with configuration parameters.*


```solidity
constructor(
    address _initialOwner,
    address _stakingToken,
    string memory _name,
    string memory _symbol,
    uint256 _unstakingPeriod,
    uint256 _minStakeAmount
)
    Ownable(_initialOwner)
    ERC4626(IERC20(_stakingToken))
    ERC20(_name, _symbol);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_initialOwner`|`address`|Address that will own the contract.|
|`_stakingToken`|`address`|Address of the ERC20 token to be staked.|
|`_name`|`string`|Name of the share token.|
|`_symbol`|`string`|Symbol of the share token.|
|`_unstakingPeriod`|`uint256`|Time in seconds shares must be locked before withdrawal.|
|`_minStakeAmount`|`uint256`|Minimum amount of assets required for deposits.|


### setUnstakingPeriod

Updates the unstaking period duration.

*Only callable by the contract owner.*


```solidity
function setUnstakingPeriod(uint256 _unstakingPeriod) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_unstakingPeriod`|`uint256`|New unstaking period in seconds, must be non- zero.|


### setMinStakeAmount

Updates the minimum stake amount required for deposits.

*Only callable by the contract owner.*


```solidity
function setMinStakeAmount(uint256 _minStakeAmount) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_minStakeAmount`|`uint256`|New minimum stake amount, must be non-zero.|


### pause

Pauses all state-changing operations in the contract.

*Only callable by the contract owner. When paused, deposits,
minting, unstaking operations, and transfers are blocked.*


```solidity
function pause() external;
```

### unpause

Unpauses the contract, allowing normal operations to resume.

*Only callable by the contract owner.*


```solidity
function unpause() external;
```

### deposit

Deposits assets into the vault and mints shares to the
receiver.

*Reverts if the contract is paused or if the deposit amount is
below the minimum stake amount.*


```solidity
function deposit(uint256 _assets, address _receiver) public override returns (uint256);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_assets`|`uint256`|Amount of assets to deposit.|
|`_receiver`|`address`|Address that will receive the minted shares.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|shares Amount of shares minted.|


### mint

Mints exact shares by depositing the required amount of assets.

*Reverts if the contract is paused or if the asset amount
corresponding to the shares is below the minimum stake amount.*


```solidity
function mint(uint256 _shares, address _receiver) public override returns (uint256);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_shares`|`uint256`|Amount of shares to mint.|
|`_receiver`|`address`|Address that will receive the minted shares.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|assets Amount of assets deposited.|


### withdraw

Direct withdrawal is disabled in favor of the unstaking
mechanism.

*Always reverts with Staking__UseInitiateUnstake. Users must use
initiateUnstake instead.*


```solidity
function withdraw(uint256, address, address) public pure override returns (uint256);
```

### redeem

Direct redemption is disabled in favor of the unstaking
mechanism.

*Always reverts with Staking__UseInitiateUnstake. Users must use
initiateUnstake instead.*


```solidity
function redeem(uint256, address, address) public pure override returns (uint256);
```

### initiateUnstake

Initiates an unstaking request, locking shares for the
unstaking period.

*Creates a new unstaking request with a unique ID and transfers
shares to the contract for locking. The shares can be redeemed after
the unstaking period elapses.*


```solidity
function initiateUnstake(uint256 _shares) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_shares`|`uint256`|Amount of shares to lock for unstaking.|


### completeUnstake

Completes an unstaking request, burning shares and returning
assets.

*Can only be called after the unstaking period has elapsed. Burns
the locked shares and transfers the corresponding assets (including any
accrued yield) to the user.*


```solidity
function completeUnstake(uint256 _unstakingRequestId) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_unstakingRequestId`|`uint256`|ID of the unstaking request to complete.|


### cancelUnstake

Cancels a pending unstaking request and returns the locked
shares.

*Can be called at any time before the unstaking request is
fulfilled. Returns the locked shares back to the user.*


```solidity
function cancelUnstake(uint256 _unstakingRequestId) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_unstakingRequestId`|`uint256`|ID of the unstaking request to cancel.|


### _setUnstakingPeriod

*Internal function to set the unstaking period.
Validates that the unstaking period is non-zero and emits an
event.*


```solidity
function _setUnstakingPeriod(uint256 _unstakingPeriod) internal;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_unstakingPeriod`|`uint256`|New unstaking period in seconds.|


### _setMinStakeAmount

*Internal function to set the minimum stake amount.*


```solidity
function _setMinStakeAmount(uint256 _minStakeAmount) internal;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_minStakeAmount`|`uint256`|New minimum stake amount.|


### _update

*Hook that is called before any transfer of tokens.
Overrides the ERC20 _update function to enforce pause state on all
token transfers, including minting, burning, and user transfers.*


```solidity
function _update(address _from, address _to, uint256 _value) internal virtual override;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_from`|`address`|Address tokens are transferred from.|
|`_to`|`address`|Address tokens are transferred to.|
|`_value`|`uint256`|Amount of tokens being transferred.|


### maxWithdraw

Returns the maximum amount of assets that can be withdrawn.

*Always returns 0 as direct withdrawals are disabled.*


```solidity
function maxWithdraw(address) public pure override returns (uint256);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|uint256 Maximum withdrawable amount (always 0).|


### maxRedeem

Returns the maximum amount of shares that can be redeemed.

*Always returns 0 as direct redemptions are disabled.*


```solidity
function maxRedeem(address) public pure override returns (uint256);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|uint256 Maximum redeemable shares (always 0).|


### getMinStakeAmount

Returns the minimum stake amount required for deposits.


```solidity
function getMinStakeAmount() external view returns (uint256);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|uint256 The minimum stake amount in asset tokens.|


### getUnstakingPeriod

Returns the unstaking period duration.


```solidity
function getUnstakingPeriod() external view returns (uint256);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|uint256 The unstaking period in seconds.|


### getCurrentUnstakingRequestId

Returns the current unstaking request ID counter for a user.

*This represents the total number of unstaking requests the user
has ever created.*


```solidity
function getCurrentUnstakingRequestId(address _user) external view returns (uint256);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address of the user.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|uint256 The current unstaking request ID counter.|


### getUnstakingrequest

Returns the details of a specific unstaking request.


```solidity
function getUnstakingrequest(
    address _user,
    uint256 _unstakingRequestId
)
    external
    view
    returns (UnstakingRequest memory);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address of the user who created the request.|
|`_unstakingRequestId`|`uint256`|ID of the unstaking request.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`UnstakingRequest`|UnstakingRequest The unstaking request struct containing shares, unlock timestamp, and status flags.|


