// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IStaking.
/// @author mgnfy-view.
/// @notice Interface for the ERC4626 staking vault with time-locked
/// withdrawals.
/// @dev Defines the structure for unstaking requests, events, errors, and
/// functions used by the Staking contract. The time-locked withdrawal
/// mechanism prevents front-running attacks on yield distributions.
interface IStaking {
    /// @notice Represents a user's request to unstake shares.
    /// @dev Tracks the amount of assets locked, when they unlock, and the
    /// request status.
    struct UnstakingRequest {
        /// @notice Amount of assets locked in this unstaking request.
        uint256 assets;
        /// @notice Timestamp when the shares can be redeemed.
        uint256 unlockTimestamp;
        /// @notice Whether the unstaking request has been fulfilled.
        bool fulfilled;
        /// @notice Whether the unstaking request has been cancelled.
        bool cancelled;
    }

    event UnstakingPeriodSet(uint256 indexed unstakingPeriod);
    event MinStakeAmountSet(uint256 indexed minStakeAmount);
    event UnstakeInitiated(
        address indexed user,
        uint256 indexed unstakingRequestId,
        uint256 shares,
        uint256 indexed assets,
        uint256 unlockTimestamp
    );
    event UnstakeCompleted(address indexed user, uint256 indexed unstakingRequestId, uint256 indexed assets);
    event UnstakeCancelled(
        address indexed user, uint256 indexed unstakingRequestId, uint256 shares, uint256 indexed assets
    );

    error Staking__AmountLessThanMinStakeAmount(uint256 _assets, uint256 s_minStakeAmount);
    error Staking__UseInitiateUnstake();
    error Staking__UnstakingRequestAlreadyFulfilled(uint256 _shares, uint256 _unlockTimestamp);
    error Staking__UnstakingRequestCancelled(uint256 _unstakingRequestId);
    error Staking__UnstakingPeriodNotElapsed();
    error Staking__InvalidUnstakingRequestId(uint256 _unstakingRequestId, uint256 _currentUnstakingRequestId);
    error Staking__MinStakeAmountBreached(uint256 _remainingAmountAfterUnstake);

    function setUnstakingPeriod(uint256 _unstakingPeriod) external;
    function setMinStakeAmount(uint256 _minStakeAmount) external;
    function initiateUnstake(uint256 _shares) external;
    function completeUnstake(uint256 _unstakingRequestId) external;
    function cancelUnstake(uint256 _unstakingRequestId) external;

    function getMinStakeAmount() external view returns (uint256);
    function getUnstakingPeriod() external view returns (uint256);
    function getCurrentUnstakingRequestId(address _user) external view returns (uint256);
    function getUnstakingrequest(
        address _user,
        uint256 _unstakingRequestId
    )
        external
        view
        returns (UnstakingRequest memory);
}
