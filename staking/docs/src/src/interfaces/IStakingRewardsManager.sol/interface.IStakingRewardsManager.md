# IStakingRewardsManager
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/a4f1b88249f63be26926e7ed80ebbc66ee200080/src/interfaces/IStakingRewardsManager.sol)

**Author:**
mgnfy-view.

Interface for the staking rewards manager contract that handles
gradual yield distribution.

*Defines the structure for segmented reward distribution and the events
and errors used by the StakingRewardsManager contract.*


## Functions
### setStakingVault


```solidity
function setStakingVault(address _stakingVault) external;
```

### withdraw


```solidity
function withdraw(address _token, address _recipient, uint256 _amount) external;
```

### depositYield


```solidity
function depositYield(uint256 _amount, uint256 _distributionSegments, uint256 _segmentPeriod) external;
```

### distributeYield


```solidity
function distributeYield() external;
```

### cancelDistribution


```solidity
function cancelDistribution(address _recipient) external;
```

### getStakingVault


```solidity
function getStakingVault() external view returns (address);
```

### getCurrentDistribution


```solidity
function getCurrentDistribution() external view returns (Distribution memory);
```

## Events
### Withdrawn

```solidity
event Withdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
```

### StakingVaultSet

```solidity
event StakingVaultSet(address indexed stakingVault);
```

### YieldDeposited

```solidity
event YieldDeposited(uint256 indexed amount, uint256 indexed distributionSegments, uint256 indexed segmentPeriod);
```

### YieldDistributed

```solidity
event YieldDistributed(
    uint256 indexed amountToDistribute, uint256 indexed currentSegment, uint256 indexed lastDistributionSegmentTimestamp
);
```

### DistributionCancelled

```solidity
event DistributionCancelled();
```

## Errors
### StakingRewardsManager__InsufficientTokenWithdrawalAmount

```solidity
error StakingRewardsManager__InsufficientTokenWithdrawalAmount(uint256 _balance, uint256 _amount);
```

### StakingRewardsManager__CannotWithdrawStakingAsset

```solidity
error StakingRewardsManager__CannotWithdrawStakingAsset();
```

### StakingRewardsManager__DistributionInProgress

```solidity
error StakingRewardsManager__DistributionInProgress();
```

### StakingRewardsManager__NoDistributionInProgress

```solidity
error StakingRewardsManager__NoDistributionInProgress();
```

### StakingRewardsManager__TimeLeftForNextDistributionSegment

```solidity
error StakingRewardsManager__TimeLeftForNextDistributionSegment();
```

### StakingRewardsManager__DistributionCompleted

```solidity
error StakingRewardsManager__DistributionCompleted(uint256 _currentSegment, uint256 _lastDistributionSegmentTimestamp);
```

## Structs
### Distribution
Holds the configuration and state of an active yield
distribution.

*Tracks all parameters needed to distribute rewards in segments
over time.*


```solidity
struct Distribution {
    uint256 distributionAmount;
    uint256 distributionSegmentAmount;
    uint256 distributionSegments;
    uint256 segmentPeriod;
    uint256 currentSegment;
    uint256 lastDistributionSegmentTimestamp;
    uint256 distributedSoFar;
}
```

