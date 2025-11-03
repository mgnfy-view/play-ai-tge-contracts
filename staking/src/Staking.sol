// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { ERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/ERC20.sol";
import { ERC4626 } from "@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC4626.sol";
import { Pausable } from "@openzeppelin-contracts-5.3.0/utils/Pausable.sol";

import { IStaking } from "@src/interfaces/IStaking.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";

/// @title Staking.
/// @author mgnfy-view.
/// @notice ERC4626 tokenized vault for staking with time-locked withdrawal
/// mechanism.
/// @dev This contract implements a staking system where users deposit tokens
/// and receive shares. Withdrawals require initiating an unstaking request
/// that locks shares for a configurable period before they can be redeemed.
/// This prevents front-running attacks on yield distribution.
contract Staking is ERC4626, Ownable, Pausable, IStaking {
    using SanityChecks for uint256;

    /// @dev Minimum amount of assets required for a deposit.
    uint256 internal s_minStakeAmount;

    /// @dev Time period in seconds that shares must be locked before
    /// withdrawal.
    uint256 internal s_unstakingPeriod;

    /// @dev Tracks the current unstaking request ID counter for each user.
    /// Request IDs start at 1 and increment with each new unstaking
    /// request.
    mapping(address user => uint256 currentUnstakingRequestId) internal s_currentUnstakingRequestId;

    /// @dev Maps users to their unstaking requests by request ID.
    /// Each user can have multiple unstaking requests, indexed by their
    /// request ID.
    mapping(address user => mapping(uint256 unstakingRequestId => UnstakingRequest unstakingRequest)) internal
        s_unstakingRequests;

    /// @dev The total amount of assets locked up as part of unstaking requests.
    uint256 s_totalPendingUnstakingRequestAmount;

    /// @dev Initializes the staking contract with configuration parameters.
    /// @param _initialOwner Address that will own the contract.
    /// @param _stakingToken Address of the ERC20 token to be staked.
    /// @param _name Name of the share token.
    /// @param _symbol Symbol of the share token.
    /// @param _unstakingPeriod Time in seconds shares must be locked before
    /// withdrawal.
    /// @param _minStakeAmount Minimum amount of assets required for deposits.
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
        ERC20(_name, _symbol)
    {
        _setUnstakingPeriod(_unstakingPeriod);
        _setMinStakeAmount(_minStakeAmount);
    }

    /// @notice Updates the unstaking period duration.
    /// @dev Only callable by the contract owner.
    /// @param _unstakingPeriod New unstaking period in seconds, must be non-
    /// zero.
    function setUnstakingPeriod(uint256 _unstakingPeriod) external {
        _checkOwner();

        _setUnstakingPeriod(_unstakingPeriod);
    }

    /// @notice Updates the minimum stake amount required for deposits.
    /// @dev Only callable by the contract owner.
    /// @param _minStakeAmount New minimum stake amount, must be non-zero.
    function setMinStakeAmount(uint256 _minStakeAmount) external {
        _checkOwner();

        _setMinStakeAmount(_minStakeAmount);
    }

    /// @notice Pauses all state-changing operations in the contract.
    /// @dev Only callable by the contract owner. When paused, deposits,
    /// minting, unstaking operations, and transfers are blocked.
    function pause() external {
        _checkOwner();

        _pause();
    }

    /// @notice Unpauses the contract, allowing normal operations to resume.
    /// @dev Only callable by the contract owner.
    function unpause() external {
        _checkOwner();

        _unpause();
    }

    /// @notice Deposits assets into the vault and mints shares to the
    /// receiver.
    /// @dev Reverts if the contract is paused or if the deposit amount is
    /// below the minimum stake amount.
    /// @param _assets Amount of assets to deposit.
    /// @param _receiver Address that will receive the minted shares.
    /// @return shares Amount of shares minted.
    function deposit(uint256 _assets, address _receiver) public override returns (uint256) {
        _requireNotPaused();
        if (_assets < s_minStakeAmount) revert Staking__AmountLessThanMinStakeAmount(_assets, s_minStakeAmount);

        return super.deposit(_assets, _receiver);
    }

    /// @notice Mints exact shares by depositing the required amount of assets.
    /// @dev Reverts if the contract is paused or if the asset amount
    /// corresponding to the shares is below the minimum stake amount.
    /// @param _shares Amount of shares to mint.
    /// @param _receiver Address that will receive the minted shares.
    /// @return assets Amount of assets deposited.
    function mint(uint256 _shares, address _receiver) public override returns (uint256) {
        _requireNotPaused();

        uint256 assets = previewMint(_shares);
        if (assets < s_minStakeAmount) revert Staking__AmountLessThanMinStakeAmount(assets, s_minStakeAmount);

        return super.mint(_shares, _receiver);
    }

    /// @notice Direct withdrawal is disabled in favor of the unstaking
    /// mechanism.
    /// @dev Always reverts with Staking__UseInitiateUnstake. Users must use
    /// initiateUnstake instead.
    function withdraw(uint256, address, address) public pure override returns (uint256) {
        revert Staking__UseInitiateUnstake();
    }

    /// @notice Direct redemption is disabled in favor of the unstaking
    /// mechanism.
    /// @dev Always reverts with Staking__UseInitiateUnstake. Users must use
    /// initiateUnstake instead.
    function redeem(uint256, address, address) public pure override returns (uint256) {
        revert Staking__UseInitiateUnstake();
    }

    /// @notice Initiates an unstaking request, burning shares and locking the corresponding assets for the
    /// unstaking period.
    /// @dev Creates a new unstaking request with a unique ID and burns the user's shares.
    /// The assets corresponding to the burned shares are locked and can be redeemed after
    /// the unstaking period elapses.
    /// @param _shares Amount of shares to burn for unstaking.
    function initiateUnstake(uint256 _shares) external {
        _requireNotPaused();
        _shares.requireNotValueZero();

        uint256 redeemAmount = convertToAssets(_shares);
        uint256 remainingAmountAfterUnstake = convertToAssets(balanceOf(msg.sender) - _shares);
        if (remainingAmountAfterUnstake != 0 && remainingAmountAfterUnstake < s_minStakeAmount) {
            revert Staking__MinStakeAmountBreached(remainingAmountAfterUnstake);
        }

        uint256 unstakingRequestId = ++s_currentUnstakingRequestId[msg.sender];
        uint256 unlockTimestamp = block.timestamp + s_unstakingPeriod;

        s_unstakingRequests[msg.sender][unstakingRequestId] = UnstakingRequest({
            assets: redeemAmount,
            unlockTimestamp: unlockTimestamp,
            fulfilled: false,
            cancelled: false
        });
        s_totalPendingUnstakingRequestAmount += redeemAmount;
        _burn(msg.sender, _shares);

        emit UnstakeInitiated(msg.sender, unstakingRequestId, _shares, redeemAmount, unlockTimestamp);
    }

    /// @notice Completes an unstaking request and transfers the locked assets to the user.
    /// @dev Can only be called after the unstaking period has elapsed. Transfers
    /// the locked assets to the user. The amount transferred is fixed at the time
    /// of initiating the unstake and does not include any yield accrued during the unstaking period.
    /// @param _unstakingRequestId ID of the unstaking request to complete.
    function completeUnstake(uint256 _unstakingRequestId) external {
        _requireNotPaused();

        UnstakingRequest memory unstakingRequest = s_unstakingRequests[msg.sender][_unstakingRequestId];
        uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[msg.sender];

        if (_unstakingRequestId > currentUnstakingRequestId) {
            revert Staking__InvalidUnstakingRequestId(_unstakingRequestId, currentUnstakingRequestId);
        }
        if (unstakingRequest.fulfilled) {
            revert Staking__UnstakingRequestAlreadyFulfilled(unstakingRequest.assets, unstakingRequest.unlockTimestamp);
        }
        if (unstakingRequest.cancelled) {
            revert Staking__UnstakingRequestCancelled(_unstakingRequestId);
        }
        if (block.timestamp < unstakingRequest.unlockTimestamp) {
            revert Staking__UnstakingPeriodNotElapsed();
        }

        uint256 redeemAmount = s_unstakingRequests[msg.sender][_unstakingRequestId].assets;

        s_unstakingRequests[msg.sender][_unstakingRequestId].fulfilled = true;
        s_totalPendingUnstakingRequestAmount -= redeemAmount;
        IERC20(asset()).transfer(msg.sender, redeemAmount);

        emit UnstakeCompleted(msg.sender, _unstakingRequestId, redeemAmount);
    }

    /// @notice Cancels a pending unstaking request and re-mints shares to the user.
    /// @dev Can be called at any time before the unstaking request is fulfilled.
    /// Mints shares back to the user based on the current conversion rate.
    /// @param _unstakingRequestId ID of the unstaking request to cancel.
    function cancelUnstake(uint256 _unstakingRequestId) external {
        _requireNotPaused();

        UnstakingRequest memory unstakingRequest = s_unstakingRequests[msg.sender][_unstakingRequestId];
        uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[msg.sender];

        if (_unstakingRequestId > currentUnstakingRequestId) {
            revert Staking__InvalidUnstakingRequestId(_unstakingRequestId, currentUnstakingRequestId);
        }
        if (unstakingRequest.fulfilled) {
            revert Staking__UnstakingRequestAlreadyFulfilled(unstakingRequest.assets, unstakingRequest.unlockTimestamp);
        }
        if (unstakingRequest.cancelled) {
            revert Staking__UnstakingRequestCancelled(_unstakingRequestId);
        }

        uint256 redeemAmount = s_unstakingRequests[msg.sender][_unstakingRequestId].assets;
        uint256 shares = convertToShares(redeemAmount);

        s_unstakingRequests[msg.sender][_unstakingRequestId].cancelled = true;
        _mint(msg.sender, shares);
        s_totalPendingUnstakingRequestAmount -= redeemAmount;

        emit UnstakeCancelled(msg.sender, _unstakingRequestId, shares, redeemAmount);
    }

    /// @dev Internal function to set the unstaking period.
    /// Validates that the unstaking period is non-zero and emits an
    /// event.
    /// @param _unstakingPeriod New unstaking period in seconds.
    function _setUnstakingPeriod(uint256 _unstakingPeriod) internal {
        _unstakingPeriod.requireNotValueZero();

        s_unstakingPeriod = _unstakingPeriod;

        emit UnstakingPeriodSet(_unstakingPeriod);
    }

    /// @dev Internal function to set the minimum stake amount.
    /// @param _minStakeAmount New minimum stake amount.
    function _setMinStakeAmount(uint256 _minStakeAmount) internal {
        s_minStakeAmount = _minStakeAmount;

        emit MinStakeAmountSet(_minStakeAmount);
    }

    /// @dev Hook that is called before any transfer of tokens.
    /// Overrides the ERC20 _update function to enforce pause state on all
    /// token transfers, including minting, burning, and user transfers.
    /// @param _from Address tokens are transferred from.
    /// @param _to Address tokens are transferred to.
    /// @param _value Amount of tokens being transferred.
    function _update(address _from, address _to, uint256 _value) internal virtual override {
        _requireNotPaused();

        super._update(_from, _to, _value);
    }

    /// @notice Returns the maximum amount of assets that can be deposited.
    /// @dev Returns 0 when contract is paused.
    /// @param _user The user depositing tokens.
    /// @return uint256 Maximum deposit amount.
    function maxDeposit(address _user) public view override returns (uint256) {
        if (paused()) return 0;

        return super.maxDeposit(_user);
    }

    /// @notice Returns the maximum amount of shares that can be minted.
    /// @dev Returns 0 when contract is paused.
    /// @param _user The user to mint shares to.
    /// @return uint256 Maximum mintable shares.
    function maxMint(address _user) public view override returns (uint256) {
        if (paused()) return 0;

        return super.maxMint(_user);
    }

    /// @notice Returns the maximum amount of assets that can be withdrawn.
    /// @dev Always returns 0 as direct withdrawals are disabled.
    /// @return uint256 Maximum withdrawable amount (always 0).
    function maxWithdraw(address) public pure override returns (uint256) {
        return 0;
    }

    /// @notice Returns the maximum amount of shares that can be redeemed.
    /// @dev Always returns 0 as direct redemptions are disabled.
    /// @return uint256 Maximum redeemable shares (always 0).
    function maxRedeem(address) public pure override returns (uint256) {
        return 0;
    }

    /// @notice Calculates the amount of assets that corresponds to a given amount of shares.
    /// @dev Overrides ERC4626 to exclude locked assets from pending unstaking requests.
    /// This ensures that locked assets don't dilute the share price for active stakers.
    /// @param _shares Amount of shares to convert.
    /// @return uint256 Amount of assets corresponding to the shares.
    function convertToAssets(uint256 _shares) public view override returns (uint256) {
        uint256 totalShares = totalSupply();
        uint256 totalAssets = IERC20(asset()).balanceOf(address(this)) - s_totalPendingUnstakingRequestAmount;

        if (totalShares == 0) {
            return _shares;
        }

        return (_shares * totalAssets) / totalShares;
    }

    /// @notice Calculates the amount of shares that corresponds to a given amount of assets.
    /// @dev Overrides ERC4626 to exclude locked assets from pending unstaking requests.
    /// This ensures that locked assets don't dilute the share price for active stakers.
    /// @param _assets Amount of assets to convert.
    /// @return uint256 Amount of shares corresponding to the assets.
    function convertToShares(uint256 _assets) public view override returns (uint256) {
        uint256 totalShares = totalSupply();
        uint256 totalAssets = IERC20(asset()).balanceOf(address(this)) - s_totalPendingUnstakingRequestAmount;

        if (totalAssets == 0) {
            return _assets;
        }

        return (_assets * totalShares) / totalAssets;
    }

    /// @notice Returns the minimum stake amount required for deposits.
    /// @return uint256 The minimum stake amount in asset tokens.
    function getMinStakeAmount() external view returns (uint256) {
        return s_minStakeAmount;
    }

    /// @notice Returns the unstaking period duration.
    /// @return uint256 The unstaking period in seconds.
    function getUnstakingPeriod() external view returns (uint256) {
        return s_unstakingPeriod;
    }

    /// @notice Returns the current unstaking request ID counter for a user.
    /// @dev This represents the total number of unstaking requests the user
    /// has ever created.
    /// @param _user Address of the user.
    /// @return uint256 The current unstaking request ID counter.
    function getCurrentUnstakingRequestId(address _user) external view returns (uint256) {
        return s_currentUnstakingRequestId[_user];
    }

    /// @notice Returns the details of a specific unstaking request.
    /// @param _user Address of the user who created the request.
    /// @param _unstakingRequestId ID of the unstaking request.
    /// @return UnstakingRequest The unstaking request struct containing locked assets,
    /// unlock timestamp, and status flags.
    function getUnstakingrequest(
        address _user,
        uint256 _unstakingRequestId
    )
        external
        view
        returns (UnstakingRequest memory)
    {
        return s_unstakingRequests[_user][_unstakingRequestId];
    }
}
