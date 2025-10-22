// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";
import { IERC4626 } from "@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC4626.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { SafeERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/utils/SafeERC20.sol";

import { IStakingRewardsManager } from "@src/interfaces/IStakingRewardsManager.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";

/// @title StakingRewardsManager.
/// @author mgnfy-view.
/// @notice Manages gradual distribution of staking rewards to prevent front-
/// running attacks.
/// @dev This contract receives yield from the protocol team and distributes it to
/// the staking vault in segments over time. By distributing rewards gradually
/// instead of all at once, it prevents users from depositing large amounts
/// right before yield distribution, capturing rewards, and immediately
/// withdrawing.
contract StakingRewardsManager is Ownable, IStakingRewardsManager {
    using SafeERC20 for IERC20;
    using SanityChecks for address;
    using SanityChecks for uint256;

    /// @dev The ERC4626 staking vault that receives distributed rewards.
    IERC4626 internal s_stakingVault;

    /// @dev Active distribution configuration and state.
    /// Tracks the current yield distribution including total amount,
    /// segment size, timing, and progress.
    Distribution internal s_currentDistribution;

    /// @dev Initializes the rewards manager with owner and staking vault.
    /// @param _initialOwner Address that will own the contract.
    /// @param _stakingVault Address of the ERC4626 staking vault to receive
    /// rewards.
    constructor(address _initialOwner, address _stakingVault) Ownable(_initialOwner) {
        _setStakingVault(_stakingVault);
    }

    /// @notice Updates the staking vault address.
    /// @dev Only callable by the contract owner. The new vault must be a valid
    /// non-zero address.
    /// @param _stakingVault New staking vault address.
    function setStakingVault(address _stakingVault) external {
        _checkOwner();

        _setStakingVault(_stakingVault);
    }

    /// @notice Withdraws tokens from the contract to a recipient.
    /// @dev Only callable by the contract owner. Cannot withdraw the staking
    /// asset to prevent disrupting active distributions.
    /// @param _token Address of the token to withdraw.
    /// @param _recipient Address to receive the withdrawn tokens.
    /// @param _amount Amount of tokens to withdraw.
    function withdraw(address _token, address _recipient, uint256 _amount) external {
        _checkOwner();

        IERC20 token = IERC20(_token);
        uint256 balance = token.balanceOf(address(this));

        if (balance < _amount) revert StakingRewardsManager__InsufficientTokenWithdrawalAmount(balance, _amount);
        if (_token == s_stakingVault.asset()) revert StakingRewardsManager__CannotWithdrawStakingAsset();

        token.safeTransfer(_recipient, _amount);

        emit Withdrawn(_token, _recipient, _amount);
    }

    /// @notice Deposits yield to be distributed in segments over time.
    /// @dev Only callable by the contract owner. Cannot deposit new yield if a
    /// distribution is already in progress. The first segment is distributed
    /// immediately upon deposit.
    /// @param _amount Total amount of yield tokens to distribute.
    /// @param _distributionSegments Number of segments to divide the
    /// distribution into.
    /// @param _segmentPeriod Time in seconds between each segment
    /// distribution.
    function depositYield(uint256 _amount, uint256 _distributionSegments, uint256 _segmentPeriod) external {
        _checkOwner();
        _amount.requireNotValueZero();
        _distributionSegments.requireNotValueZero();
        _segmentPeriod.requireNotValueZero();
        if (
            s_currentDistribution.lastDistributionSegmentTimestamp != 0
                && s_currentDistribution.currentSegment != s_currentDistribution.distributionSegments
        ) revert StakingRewardsManager__DistributionInProgress();

        IERC20 stakingToken = IERC20(s_stakingVault.asset());
        stakingToken.safeTransferFrom(msg.sender, address(this), _amount);

        s_currentDistribution = Distribution({
            distributionAmount: _amount,
            distributionSegmentAmount: _amount / _distributionSegments,
            distributionSegments: _distributionSegments,
            segmentPeriod: _segmentPeriod,
            currentSegment: 0,
            lastDistributionSegmentTimestamp: block.timestamp - _segmentPeriod,
            distributedSoFar: 0
        });
        _distributeYield();

        emit YieldDeposited(_amount, _distributionSegments, _segmentPeriod);
    }

    /// @notice Distributes the next segment of yield to the staking vault.
    /// @dev Can be called by anyone once the segment period has elapsed. This
    /// public function allows permissionless distribution, ensuring rewards
    /// flow even if the owner is unavailable.
    function distributeYield() external {
        _distributeYield();
    }

    /// @notice Cancels an active distribution and returns remaining tokens.
    /// @dev Only callable by the contract owner. Transfers all undistributed
    /// tokens to the specified recipient and resets the distribution state.
    /// @param _recipient Address to receive the remaining undistributed
    /// tokens.
    function cancelDistribution(address _recipient) external {
        _checkOwner();

        Distribution memory currentDistribution = s_currentDistribution;

        if (currentDistribution.lastDistributionSegmentTimestamp == 0) {
            revert StakingRewardsManager__NoDistributionInProgress();
        }
        if (s_currentDistribution.currentSegment == s_currentDistribution.distributionSegments) {
            revert StakingRewardsManager__DistributionCompleted(
                currentDistribution.currentSegment, currentDistribution.lastDistributionSegmentTimestamp
            );
        }

        uint256 remainingAmount = currentDistribution.distributionAmount - currentDistribution.distributedSoFar;

        IERC20 stakingToken = IERC20(s_stakingVault.asset());
        stakingToken.safeTransfer(_recipient, remainingAmount);
        delete s_currentDistribution;

        emit DistributionCancelled();
    }

    /// @dev Internal function to set the staking vault address.
    /// @param _stakingVault Address of the staking vault.
    function _setStakingVault(address _stakingVault) internal {
        _stakingVault.requireNotAddressZero();
        if (address(s_stakingVault) != address(0) && IERC4626(_stakingVault).asset() != s_stakingVault.asset()) {
            revert StakingRewardsManager__InvalidStakingVault(_stakingVault);
        }

        s_stakingVault = IERC4626(_stakingVault);

        emit StakingVaultSet(_stakingVault);
    }

    /// @dev Internal function to distribute the next yield segment.
    /// Validates timing requirements and distribution state. On the final
    /// segment, distributes any remaining dust to ensure all tokens are
    /// distributed. Updates the distribution state and transfers tokens to the
    /// vault.
    function _distributeYield() internal {
        Distribution memory currentDistribution = s_currentDistribution;

        if (currentDistribution.lastDistributionSegmentTimestamp == 0) {
            revert StakingRewardsManager__NoDistributionInProgress();
        }

        uint256 timeSinceLastDistribution = block.timestamp - currentDistribution.lastDistributionSegmentTimestamp;
        uint256 amountToDistribute = currentDistribution.distributionSegmentAmount;

        if (timeSinceLastDistribution < currentDistribution.segmentPeriod) {
            revert StakingRewardsManager__TimeLeftForNextDistributionSegment();
        }
        if (currentDistribution.currentSegment + 1 > currentDistribution.distributionSegments) {
            revert StakingRewardsManager__DistributionCompleted(
                currentDistribution.currentSegment, currentDistribution.lastDistributionSegmentTimestamp
            );
        }
        if (currentDistribution.currentSegment + 1 == currentDistribution.distributionSegments) {
            amountToDistribute = currentDistribution.distributionAmount - currentDistribution.distributedSoFar;
        }

        s_currentDistribution.currentSegment += 1;
        s_currentDistribution.lastDistributionSegmentTimestamp = block.timestamp;
        s_currentDistribution.distributedSoFar += amountToDistribute;
        IERC20 stakingToken = IERC20(s_stakingVault.asset());
        stakingToken.safeTransfer(address(s_stakingVault), amountToDistribute);

        emit YieldDistributed(
            amountToDistribute,
            s_currentDistribution.currentSegment,
            s_currentDistribution.lastDistributionSegmentTimestamp
        );
    }

    /// @notice Returns the address of the staking vault.
    /// @return address The staking vault address.
    function getStakingVault() external view returns (address) {
        return address(s_stakingVault);
    }

    /// @notice Returns the current distribution configuration and state.
    /// @return Distribution The current distribution struct containing all
    /// distribution parameters and progress.
    function getCurrentDistribution() external view returns (Distribution memory) {
        return s_currentDistribution;
    }
}
