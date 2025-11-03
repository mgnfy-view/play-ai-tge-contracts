// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { SafeERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/utils/SafeERC20.sol";
import { ECDSA } from "@openzeppelin-contracts-5.3.0/utils/cryptography/ECDSA.sol";
import { EIP712 } from "@openzeppelin-contracts-5.3.0/utils/cryptography/EIP712.sol";

import { IVesting } from "@src/interfaces/IVesting.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";

/// @title Vesting.
/// @author mgnfy-view.
/// @notice Manages vesting schedules and milestone-based token unlocks for PlayAI airdrop recipients.
/// @dev Uses EIP-712 signatures to authorize token unlocks based on platform activity and time-based vesting.
contract Vesting is Ownable, EIP712, IVesting {
    using SafeERC20 for IERC20;
    using ECDSA for bytes32;
    using SanityChecks for address;
    using SanityChecks for uint256;

    /// @notice EIP-712 type hash for unlock signatures.
    /// @dev Keccak256 hash of "Unlock(address user,string metadata,uint256 amount,uint256 nonce,uint256 deadline)".
    bytes32 internal constant UNLOCK_TYPE_HASH =
        keccak256(bytes("Unlock(address user,string metadata,uint256 amount,uint256 nonce,uint256 deadline)"));

    /// @notice The PlayAI token being vested.
    /// @dev Immutable to prevent token switching after deployment.
    IERC20 internal immutable i_token;
    /// @notice Address authorized to sign vesting unlock messages.
    /// @dev Backend service that tracks vesting schedules and milestone completion.
    address internal s_vestingSigner;
    /// @notice Tracks unlock nonces for each user to prevent replay attacks.
    /// @dev Incremented with each successful unlock.
    mapping(address user => uint256 nonce) internal s_nonces;
    /// @notice Stores metadata for each unlock (e.g., milestone details, unlock reason).
    /// @dev Maps user address => nonce => metadata string.
    mapping(address user => mapping(uint256 nonce => string)) internal s_unlockMetadata;
    /// @dev Tracks metadata string hashes that have already been used.
    mapping(bytes32 metadataHash => bool used) internal s_usedMetadatas;

    /// @notice Initializes the vesting contract.
    /// @dev Sets up EIP-712 domain separator and validates all addresses.
    /// @param _initialOwner Address that will own the contract.
    /// @param _token PlayAI token address to be vested.
    /// @param _vestingSigner Backend signer that authorizes unlocks based on milestones.
    constructor(
        address _initialOwner,
        address _token,
        address _vestingSigner
    )
        Ownable(_initialOwner)
        EIP712("Vesting", "1")
    {
        _token.requireNotAddressZero();
        _vestingSigner.requireNotAddressZero();

        i_token = IERC20(_token);
        s_vestingSigner = _vestingSigner;
    }

    /// @notice Updates the authorized vesting signer address.
    /// @dev Only callable by contract owner.
    /// @param _newVestingSigner New backend signer address to authorize.
    function setVestingSigner(address _newVestingSigner) external {
        _checkOwner();
        _newVestingSigner.requireNotAddressZero();

        s_vestingSigner = _newVestingSigner;

        emit VestingSignerSet(_newVestingSigner);
    }

    /// @notice Allows owner to withdraw tokens from the contract.
    /// @dev Emergency function to recover tokens.
    /// @param _token Address of the token to withdraw.
    /// @param _amount Amount of tokens to withdraw.
    function withdrawTokens(address _token, uint256 _amount) external {
        _checkOwner();

        IERC20 token = IERC20(_token);

        _token.requireNotAddressZero();
        _amount.requireNotValueZero();

        uint256 tokenBalance = token.balanceOf(address(this));
        if (tokenBalance < _amount) revert Vesting__InsufficientTokenBalance(_token, tokenBalance, _amount);

        token.safeTransfer(msg.sender, _amount);

        emit TokensWithdrawn(_token, msg.sender, _amount);
    }

    /// @notice Unlocks vested tokens based on milestone completion or time-based vesting.
    /// @dev Backend tracks 6-month vesting period and milestone achievements.
    /// @param _user The recipient of the vested tokens.
    /// @param _metadata String describing the unlock reason (e.g., "6-month cliff", "Completed 100 tasks").
    /// @param _amount Amount of vested tokens to unlock.
    /// @param _deadline Expiration timestamp for the signature.
    /// @param _signature EIP-712 signature from authorized backend signer.
    function unlock(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _deadline,
        bytes memory _signature
    )
        external
    {
        _user.requireNotAddressZero();
        bytes(_metadata).length.requireNotValueZero();
        _amount.requireNotValueZero();
        bytes(_signature).length.requireNotValueZero();
        _beforeDeadline(_deadline);

        uint256 nonce = ++s_nonces[_user];
        bytes32 messageHash = getUnlockStructHash(_user, _metadata, _amount, nonce, _deadline);
        address signer = messageHash.recover(_signature);

        if (s_usedMetadatas[keccak256(bytes(_metadata))]) {
            revert Vesting__MetadataAlreadyUsed(_metadata);
        }
        if (signer != s_vestingSigner) {
            revert Vesting__InvalidClaimSignature(messageHash, _signature, signer, s_vestingSigner);
        }

        s_usedMetadatas[keccak256(bytes(_metadata))] = true;
        s_unlockMetadata[_user][nonce] = _metadata;
        i_token.safeTransfer(_user, _amount);

        emit Unlocked(_user, _metadata, _amount, _deadline, nonce, _signature);
    }

    /// @notice Validates that deadline has not passed.
    /// @dev Reverts if current timestamp exceeds deadline.
    /// @param _deadline Timestamp to validate against current time.
    function _beforeDeadline(uint256 _deadline) internal view {
        if (_deadline < block.timestamp) revert Vesting__DeadlinePassed(_deadline, block.timestamp);
    }

    /// @notice Returns the address of the token being vested.
    /// @return Address of the PlayAI token being vested.
    function getVestingToken() external view returns (address) {
        return address(i_token);
    }

    /// @notice Returns the current authorized signer address.
    /// @return Address of the backend service that authorizes unlocks.
    function getVestingSigner() external view returns (address) {
        return address(s_vestingSigner);
    }

    /// @notice Returns the next nonce for a user.
    /// @dev Used to construct the next valid unlock signature.
    /// @param _user Address to query nonce for.
    /// @return Next nonce value that will be used for unlocking.
    function getNextNonce(address _user) external view returns (uint256) {
        return s_nonces[_user] + 1;
    }

    /// @notice Returns the unlock metadata for a specific unlock event.
    /// @dev Retrieves the reason/details for a past unlock.
    /// @param _user Address of the user who unlocked tokens.
    /// @param _nonce Nonce of the specific unlock event.
    /// @return Metadata string describing the unlock (e.g., milestone details).
    function getMetadata(address _user, uint256 _nonce) external view returns (string memory) {
        return s_unlockMetadata[_user][_nonce];
    }

    /// @notice Generates EIP-712 struct hash for unlock verification.
    /// @param _user Address of the user unlocking tokens.
    /// @param _metadata Metadata string describing the unlock (e.g., milestone details).
    /// @param _amount Amount of tokens being unlocked.
    /// @param _nonce Nonce for replay protection.
    /// @param _deadline Expiration timestamp for the unlock.
    /// @return EIP-712 compliant struct hash for the unlock.
    function getUnlockStructHash(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline
    )
        public
        view
        returns (bytes32)
    {
        bytes32 unlockStructHash = _hashTypedDataV4(
            keccak256(abi.encode(UNLOCK_TYPE_HASH, _user, keccak256(bytes(_metadata)), _amount, _nonce, _deadline))
        );

        return unlockStructHash;
    }
}
