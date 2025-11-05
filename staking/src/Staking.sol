// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "../dependencies/@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import {ERC20} from "../dependencies/@openzeppelin-contracts-5.3.0/token/ERC20/ERC20.sol";
import {IERC20} from "../dependencies/@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";
import {ERC4626} from "../dependencies/@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC4626.sol";
import {Pausable} from "../dependencies/@openzeppelin-contracts-5.3.0/utils/Pausable.sol";
import {IStaking} from "./interfaces/IStaking.sol";
import {SanityChecks} from "./libraries/SanityChecks.sol";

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

    /// @dev The maximum amount of assets that can be staked in the contract.
    uint256 internal s_maxTotalAssets;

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
        s_maxTotalAssets = type(uint256).max;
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

    /// @notice Sets the maximum total assets that can be staked in the contract.
    /// @dev Only callable by the contract owner. Can be set to type(uint256).max to remove the limit.
    /// @param _maxTotalAssets The new maximum total assets.
    function setMaxTotalAssets(uint256 _maxTotalAssets) external {
        _checkOwner();
        s_maxTotalAssets = _maxTotalAssets;
        emit MaxTotalAssetsSet(_maxTotalAssets);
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

        uint256 currentAssets = getActualAssetBalance();
        uint256 depositableAssets = _assets;
        if (currentAssets + _assets > s_maxTotalAssets) {
            depositableAssets = s_maxTotalAssets - currentAssets;
        }

        if (depositableAssets == 0 && _assets > 0) {
            revert Staking__MaxTotalAssetsReached(currentAssets, _assets, s_maxTotalAssets);
        }

        uint256 shares = super.deposit(depositableAssets, _receiver);

        uint256 excessAssets = _assets - depositableAssets;
        if (excessAssets > 0) {
            IERC20(asset()).transferFrom(msg.sender, _receiver, excessAssets);
        }

        return shares;
    }

    /// @notice Mints exact shares by depositing the required amount of assets.
    /// @dev Reverts if the contract is paused or if the asset amount
    /// corresponding to the shares is below the minimum stake amount.
    /// @param _shares Amount of shares to mint.
    /// @param _receiver Address that will receive the minted shares.
    /// @return assets Amount of assets deposited.
    function mint(uint256 _shares, address _receiver) public override returns (uint256) {
        _requireNotPaused();

        uint256 assets = convertToAssets(_shares);
        if (assets < s_minStakeAmount) revert Staking__AmountLessThanMinStakeAmount(assets, s_minStakeAmount);

        uint256 currentAssets = getActualAssetBalance();
        uint256 mintableShares = _shares;
        if (currentAssets + assets > s_maxTotalAssets) {
            uint256 availableAssetCapacity = s_maxTotalAssets - currentAssets;
            mintableShares = convertToShares(availableAssetCapacity);
        }

        if (mintableShares == 0 && _shares > 0) {
            revert Staking__MaxTotalAssetsReached(currentAssets, assets, s_maxTotalAssets);
        }

        uint256 assetsToMint = super.mint(mintableShares, _receiver);

        uint256 excessAssets = assets - assetsToMint;
        if (excessAssets > 0) {
            IERC20(asset()).transferFrom(msg.sender, _receiver, excessAssets);
        }

        return assetsToMint;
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

    /// @notice Initiates an unstaking request, locking shares for the
    /// unstaking period.
    /// @dev Creates a new unstaking request with a unique ID and transfers
    /// shares to the contract for locking. The shares can be redeemed after
    /// the unstaking period elapses.
    /// @param _shares Amount of shares to lock for unstaking.
    function initiateUnstake(uint256 _shares) external {
        _requireNotPaused();
        _shares.requireNotValueZero();

        uint256 remainingAmountAfterUnstake = convertToAssets(balanceOf(msg.sender) - _shares);
        if (remainingAmountAfterUnstake != 0 && remainingAmountAfterUnstake < s_minStakeAmount) {
            revert Staking__MinStakeAmountBreached(remainingAmountAfterUnstake);
        }

        uint256 unstakingRequestId = ++s_currentUnstakingRequestId[msg.sender];
        uint256 unlockTimestamp = block.timestamp + s_unstakingPeriod;

        s_unstakingRequests[msg.sender][unstakingRequestId] = UnstakingRequest({
            shares: _shares,
            assets: 0,
            unlockTimestamp: unlockTimestamp,
            fulfilled: false
        });
        _transfer(msg.sender, address(this), _shares);

        emit UnstakeInitiated(msg.sender, unstakingRequestId, _shares, unlockTimestamp);
    }

    /// @notice Completes an unstaking request, burning shares and returning
    /// assets.
    /// @dev Can only be called after the unstaking period has elapsed. Burns
    /// the locked shares and transfers the corresponding assets (including any
    /// accrued yield) to the user.
    /// @param _unstakingRequestId ID of the unstaking request to complete.
    function completeUnstake(uint256 _unstakingRequestId) external {
        _requireNotPaused();

        UnstakingRequest memory unstakingRequest = s_unstakingRequests[msg.sender][_unstakingRequestId];
        uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[msg.sender];

        if (_unstakingRequestId > currentUnstakingRequestId) {
            revert Staking__InvalidUnstakingRequestId(_unstakingRequestId, currentUnstakingRequestId);
        }
        if (unstakingRequest.fulfilled) {
            revert Staking__UnstakingRequestAlreadyFulfilled(unstakingRequest.shares, unstakingRequest.unlockTimestamp);
        }
        if (block.timestamp < unstakingRequest.unlockTimestamp) {
            revert Staking__UnstakingPeriodNotElapsed();
        }

        s_unstakingRequests[msg.sender][_unstakingRequestId].fulfilled = true;

        uint256 assets = unstakingRequest.assets == 0
            ? convertToAssets(unstakingRequest.shares)
            : unstakingRequest.assets;

        if (unstakingRequest.assets != 0) {
            s_totalPendingUnstakingRequestAmount -= unstakingRequest.assets;
        } else {
            //Only burn shares if assets was not pre-calculated and set
            _burn(address(this), unstakingRequest.shares);
        }
        IERC20(asset()).transfer(msg.sender, assets);

        emit UnstakeCompleted(msg.sender, _unstakingRequestId, unstakingRequest.shares, assets);
    }


    /// @notice Updates the asset amount of a pending unstaking request to the
    /// current conversion ratio.
    /// @dev Only callable by the contract owner. This can be used to adjust
    /// the asset amount if the conversion ratio changes during the unstaking
    /// period.
    /// @param _user The address of the user who initiated the unstake.
    function updateUnstakeRequestAssets(address _user) external {
        _checkOwner();

        uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[_user];

        for (uint256 j = 1; j <= currentUnstakingRequestId; j++) {
            _updateUnstakeRequestAssets(_user, j);
        }
    }

    /// @notice Batches updates of asset amounts for multiple users' pending
    /// unstaking requests to the current conversion ratio.
    /// @dev Only callable by the contract owner. This can be used to adjust
    /// the asset amount if the conversion ratio changes during the unstaking
    /// period.
    /// @param _users An array of user addresses to update requests for.
    function batchUpdateUnstakeRequestAssets(address[] calldata _users) external {
        _checkOwner();

        for (uint256 i = 0; i < _users.length; i++) {
            address user = _users[i];
            uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[user];

            for (uint256 j = 1; j <= currentUnstakingRequestId; j++) {
                _updateUnstakeRequestAssets(user, j);
            }
        }
    }

    /// @notice Updates the asset amount of a specific pending unstaking request to the
    /// current conversion ratio.
    /// @dev Only callable by the contract owner. This can be used to adjust
    /// the asset amount if the conversion ratio changes during the unstaking
    /// period.
    /// @param _user The address of the user who initiated the unstake.
    /// @param _unstakingRequestId The ID of the unstaking request to update.
    function updateUnstakeRequestAssetsById(address _user, uint256 _unstakingRequestId) external {
        _checkOwner();

        uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[_user];
        if (_unstakingRequestId == 0 || _unstakingRequestId > currentUnstakingRequestId) {
            revert Staking__InvalidUnstakingRequestId(_unstakingRequestId, currentUnstakingRequestId);
        }

        _updateUnstakeRequestAssets(_user, _unstakingRequestId);
    }

    /// @notice Batches updates of asset amounts for multiple users' specific pending
    /// unstaking requests to the current conversion ratio.
    /// @dev Only callable by the contract owner. This can be used to adjust
    /// the asset amount if the conversion ratio changes during the unstaking
    /// period.
    /// @param _users An array of user addresses to update requests for.
    /// @param _unstakingRequestIds An array of unstaking request IDs to update.
    function batchUpdateUnstakeRequestAssetsByIds(address[] calldata _users, uint256[] calldata _unstakingRequestIds)
        external
    {
        _checkOwner();

        if (_users.length != _unstakingRequestIds.length) {
            revert Staking__InputArraysLengthMismatch();
        }

        for (uint256 i = 0; i < _users.length; i++) {
            address user = _users[i];
            uint256 unstakingRequestId = _unstakingRequestIds[i];
            uint256 currentUnstakingRequestId = s_currentUnstakingRequestId[user];

            if (unstakingRequestId > 0 && unstakingRequestId <= currentUnstakingRequestId) {
                _updateUnstakeRequestAssets(user, unstakingRequestId);
            }
        }
    }

    /// @dev Internal function to update the asset amount of a pending unstaking request.
    /// @param _user The address of the user.
    /// @param _unstakingRequestId The ID of the unstaking request.
    function _updateUnstakeRequestAssets(address _user, uint256 _unstakingRequestId) internal {
        UnstakingRequest storage unstakingRequest = s_unstakingRequests[_user][_unstakingRequestId];

        if (!unstakingRequest.fulfilled && unstakingRequest.assets == 0) {
            uint256 newAssets = convertToAssets(unstakingRequest.shares);
            unstakingRequest.assets = newAssets;
            s_totalPendingUnstakingRequestAmount += newAssets;
            _burn(address(this), unstakingRequest.shares);
            emit UnstakeRequestAssetsUpdated(_user, _unstakingRequestId, newAssets);
        }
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

        if (_from != address(0) && _to != address(0) && _from != address(this) && _to != address(this)) {
            revert Staking__TransferNotAllowed();
        }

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

    /// @notice Returns the actual balance of assets in the contract, excluding pending unstakes.
    /// @return uint256 The actual asset balance.
    function getActualAssetBalance() public view returns (uint256) {
        return IERC20(asset()).balanceOf(address(this)) - s_totalPendingUnstakingRequestAmount;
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
    /// @return UnstakingRequest The unstaking request struct containing shares,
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

    /// @notice Calculates the amount of assets that corresponds to a given amount of shares.
    /// @dev Overrides ERC4626 to exclude locked assets from pending unstaking requests.
    /// This ensures that locked assets don't dilute the share price for active stakers.
    /// @param _shares Amount of shares to convert.
    /// @return uint256 Amount of assets corresponding to the shares.
    function convertToAssets(uint256 _shares) public view override returns (uint256) {
        uint256 totalShares = totalSupply();
        uint256 totalAssets = getActualAssetBalance();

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
        uint256 totalAssets = getActualAssetBalance();

        if (totalAssets == 0) {
            return _assets;
        }

        return (_assets * totalShares) / totalAssets;
    }
}