# StakingRewardsManager
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/a4f1b88249f63be26926e7ed80ebbc66ee200080/src/StakingRewardsManager.sol)

**Inherits:**
Ownable, [IStakingRewardsManager](/home/sahil/Projects/freelance/evm/play-ai-tge-contracts/staking/docs/src/src/interfaces/IStakingRewardsManager.sol/interface.IStakingRewardsManager.md)

**Author:**
mgnfy-view.

Manages gradual distribution of staking rewards to prevent front-
running attacks.

*This contract receives yield from the protocol team and distributes it to
the staking vault in segments over time. By distributing rewards gradually
instead of all at once, it prevents users from depositing large amounts
right before yield distribution, capturing rewards, and immediately
withdrawing.*


## State Variables
### s_stakingVault
*The ERC4626 staking vault that receives distributed rewards.*


```solidity
IERC4626 internal s_stakingVault;
```


### s_currentDistribution
*Active distribution configuration and state.
Tracks the current yield distribution including total amount,
segment size, timing, and progress.*


```solidity
Distribution internal s_currentDistribution;
```


## Functions
### constructor

*Initializes the rewards manager with owner and staking vault.*


```solidity
constructor(address _initialOwner, address _stakingVault) Ownable(_initialOwner);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_initialOwner`|`address`|Address that will own the contract.|
|`_stakingVault`|`address`|Address of the ERC4626 staking vault to receive rewards.|


### setStakingVault

Updates the staking vault address.

*Only callable by the contract owner. The new vault must be a valid
non-zero address.*


```solidity
function setStakingVault(address _stakingVault) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_stakingVault`|`address`|New staking vault address.|


### withdraw

Withdraws tokens from the contract to a recipient.

*Only callable by the contract owner. Cannot withdraw the staking
asset to prevent disrupting active distributions.*


```solidity
function withdraw(address _token, address _recipient, uint256 _amount) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_token`|`address`|Address of the token to withdraw.|
|`_recipient`|`address`|Address to receive the withdrawn tokens.|
|`_amount`|`uint256`|Amount of tokens to withdraw.|


### depositYield

Deposits yield to be distributed in segments over time.

*Only callable by the contract owner. Cannot deposit new yield if a
distribution is already in progress. The first segment is distributed
immediately upon deposit.*


```solidity
function depositYield(uint256 _amount, uint256 _distributionSegments, uint256 _segmentPeriod) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_amount`|`uint256`|Total amount of yield tokens to distribute.|
|`_distributionSegments`|`uint256`|Number of segments to divide the distribution into.|
|`_segmentPeriod`|`uint256`|Time in seconds between each segment distribution.|


### distributeYield

Distributes the next segment of yield to the staking vault.

*Can be called by anyone once the segment period has elapsed. This
public function allows permissionless distribution, ensuring rewards
flow even if the owner is unavailable.*


```solidity
function distributeYield() external;
```

### cancelDistribution

Cancels an active distribution and returns remaining tokens.

*Only callable by the contract owner. Transfers all undistributed
tokens to the specified recipient and resets the distribution state.*


```solidity
function cancelDistribution(address _recipient) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_recipient`|`address`|Address to receive the remaining undistributed tokens.|


### _setStakingVault

*Internal function to set the staking vault address.*


```solidity
function _setStakingVault(address _stakingVault) internal;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_stakingVault`|`address`|Address of the staking vault.|


### _distributeYield

*Internal function to distribute the next yield segment.
Validates timing requirements and distribution state. On the final
segment, distributes any remaining dust to ensure all tokens are
distributed. Updates the distribution state and transfers tokens to the
vault.*


```solidity
function _distributeYield() internal;
```

### getStakingVault

Returns the address of the staking vault.


```solidity
function getStakingVault() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|address The staking vault address.|


### getCurrentDistribution

Returns the current distribution configuration and state.


```solidity
function getCurrentDistribution() external view returns (Distribution memory);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`Distribution`|Distribution The current distribution struct containing all distribution parameters and progress.|


