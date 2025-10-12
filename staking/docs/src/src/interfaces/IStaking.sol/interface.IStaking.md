# IStaking
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/a4f1b88249f63be26926e7ed80ebbc66ee200080/src/interfaces/IStaking.sol)

**Author:**
mgnfy-view.

Interface for the ERC4626 staking vault with time-locked
withdrawals.

*Defines the structure for unstaking requests, events, errors, and
functions used by the Staking contract. The time-locked withdrawal
mechanism prevents front-running attacks on yield distributions.*


## Functions
### setUnstakingPeriod


```solidity
function setUnstakingPeriod(uint256 _unstakingPeriod) external;
```

### setMinStakeAmount


```solidity
function setMinStakeAmount(uint256 _minStakeAmount) external;
```

### initiateUnstake


```solidity
function initiateUnstake(uint256 _shares) external;
```

### completeUnstake


```solidity
function completeUnstake(uint256 _unstakingRequestId) external;
```

### cancelUnstake


```solidity
function cancelUnstake(uint256 _unstakingRequestId) external;
```

### getMinStakeAmount


```solidity
function getMinStakeAmount() external view returns (uint256);
```

### getUnstakingPeriod


```solidity
function getUnstakingPeriod() external view returns (uint256);
```

### getCurrentUnstakingRequestId


```solidity
function getCurrentUnstakingRequestId(address _user) external view returns (uint256);
```

### getUnstakingrequest


```solidity
function getUnstakingrequest(
    address _user,
    uint256 _unstakingRequestId
)
    external
    view
    returns (UnstakingRequest memory);
```

## Events
### UnstakingPeriodSet

```solidity
event UnstakingPeriodSet(uint256 indexed unstakingPeriod);
```

### MinStakeAmountSet

```solidity
event MinStakeAmountSet(uint256 indexed minStakeAmount);
```

### UnstakeInitiated

```solidity
event UnstakeInitiated(
    address indexed user, uint256 indexed unstakingRequestId, uint256 indexed shares, uint256 unlockTimestamp
);
```

### UnstakeCompleted

```solidity
event UnstakeCompleted(
    address indexed user, uint256 indexed unstakingRequestId, uint256 indexed shares, uint256 assets
);
```

### UnstakeCancelled

```solidity
event UnstakeCancelled(address indexed user, uint256 indexed unstakingRequestId, uint256 indexed shares);
```

## Errors
### Staking__AmountLessThanMinStakeAmount

```solidity
error Staking__AmountLessThanMinStakeAmount(uint256 _assets, uint256 s_minStakeAmount);
```

### Staking__UseInitiateUnstake

```solidity
error Staking__UseInitiateUnstake();
```

### Staking__UnstakingRequestAlreadyFulfilled

```solidity
error Staking__UnstakingRequestAlreadyFulfilled(uint256 _shares, uint256 _unlockTimestamp);
```

### Staking__UnstakingRequestCancelled

```solidity
error Staking__UnstakingRequestCancelled(uint256 _unstakingRequestId);
```

### Staking__UnstakingPeriodNotElapsed

```solidity
error Staking__UnstakingPeriodNotElapsed();
```

### Staking__InvalidUnstakingRequestId

```solidity
error Staking__InvalidUnstakingRequestId(uint256 _unstakingRequestId, uint256 _currentUnstakingRequestId);
```

## Structs
### UnstakingRequest
Represents a user's request to unstake shares.

*Tracks the amount of shares locked, when they unlock, and the
request status.*


```solidity
struct UnstakingRequest {
    uint256 shares;
    uint256 unlockTimestamp;
    bool fulfilled;
    bool cancelled;
}
```

