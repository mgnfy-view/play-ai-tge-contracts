// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IStakingRewardsManager.
/// @author mgnfy-view.
/// @notice Interface for the staking rewards manager contract that handles
/// gradual yield distribution.
/// @dev Defines the structure for segmented reward distribution and the events
/// and errors used by the StakingRewardsManager contract.
interface IStakingRewardsManager {
    /// @notice Holds the configuration and state of an active yield
    /// distribution.
    /// @dev Tracks all parameters needed to distribute rewards in segments
    /// over time.
    struct Distribution {
        /// @notice Total amount of tokens to be distributed.
        uint256 distributionAmount;
        /// @notice Amount of tokens to distribute per segment.
        uint256 distributionSegmentAmount;
        /// @notice Total number of segments in the distribution.
        uint256 distributionSegments;
        /// @notice Time in seconds between each segment distribution.
        uint256 segmentPeriod;
        /// @notice Current segment number in the distribution sequence.
        uint256 currentSegment;
        /// @notice Timestamp of the last segment distribution.
        uint256 lastDistributionSegmentTimestamp;
        /// @notice Total amount distributed so far.
        uint256 distributedSoFar;
    }

    event Withdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
    event StakingVaultSet(address indexed stakingVault);
    event YieldDeposited(uint256 indexed amount, uint256 indexed distributionSegments, uint256 indexed segmentPeriod);
    event YieldDistributed(
        uint256 indexed amountToDistribute,
        uint256 indexed currentSegment,
        uint256 indexed lastDistributionSegmentTimestamp
    );
    event DistributionCancelled();

    error StakingRewardsManager__InsufficientTokenWithdrawalAmount(uint256 _balance, uint256 _amount);
    error StakingRewardsManager__CannotWithdrawStakingAsset();
    error StakingRewardsManager__DistributionInProgress();
    error StakingRewardsManager__NoDistributionInProgress();
    error StakingRewardsManager__TimeLeftForNextDistributionSegment();
    error StakingRewardsManager__DistributionCompleted(
        uint256 _currentSegment, uint256 _lastDistributionSegmentTimestamp
    );
    error StakingRewardsManager__InvalidStakingVault(address _stakingVault);

    function setStakingVault(address _stakingVault) external;
    function withdraw(address _token, address _recipient, uint256 _amount) external;
    function depositYield(uint256 _amount, uint256 _distributionSegments, uint256 _segmentPeriod) external;
    function distributeYield() external;
    function cancelDistribution(address _recipient) external;

    function getStakingVault() external view returns (address);
    function getCurrentDistribution() external view returns (Distribution memory);
}
