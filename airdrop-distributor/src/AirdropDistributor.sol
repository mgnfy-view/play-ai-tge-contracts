// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/IERC20.sol";
import { IERC4626 } from "@openzeppelin-contracts-5.3.0/token/ERC20/extensions/ERC4626.sol";

import { Ownable } from "@openzeppelin-contracts-5.3.0/access/Ownable.sol";
import { SafeERC20 } from "@openzeppelin-contracts-5.3.0/token/ERC20/utils/SafeERC20.sol";
import { ECDSA } from "@openzeppelin-contracts-5.3.0/utils/cryptography/ECDSA.sol";
import { EIP712 } from "@openzeppelin-contracts-5.3.0/utils/cryptography/EIP712.sol";

import { IAirdropDistributor } from "@src/interfaces/IAirdropDistributor.sol";

import { SanityChecks } from "@src/libraries/SanityChecks.sol";

/// @title AirdropDistributor.
/// @author mgnfy-view.
/// @notice Distributes airdrop tokens to eligible users via EIP-712 signatures.
/// Uses EIP-712 signatures for gasless claiming and supports direct staking.
contract AirdropDistributor is Ownable, EIP712, IAirdropDistributor {
    using SafeERC20 for IERC20;
    using ECDSA for bytes32;
    using SanityChecks for address;
    using SanityChecks for uint256;

    /// @dev EIP-712 type hash for claim signatures. Keccak256 hash of
    /// "Claim(address user,string metadata,uint256 amount,uint256 nonce,uint256 deadline,bool stake)".
    bytes32 internal constant CLAIM_TYPE_HASH =
        keccak256(bytes("Claim(address user,string metadata,uint256 amount,uint256 nonce,uint256 deadline,bool stake)"));

    /// @dev The ERC20 token being distributed in the airdrop.
    IERC20 internal immutable i_airdropToken;
    /// @dev Address authorized to sign airdrop claim messages.
    /// Backend signer that validates user eligibility off-chain.
    address internal s_airdropSigner;
    /// @dev ERC4626 vault where users can directly stake claimed tokens for additional yield.
    IERC4626 internal s_stakingVault;
    /// @dev Tracks claim nonces for each user to prevent replay attacks.
    mapping(address user => uint256 nonce) internal s_nonces;
    /// @dev Tracks metadata string hashes that have already been used.
    mapping(bytes32 metadataHash => bool used) internal s_usedMetadatas;

    /// @dev Initializes the airdrop distributor contract.
    /// Sets up EIP-712 domain separator and validates all addresses.
    /// @param _initialOwner Address that will own the contract.
    /// @param _airdropToken ERC20 token to be distributed.
    /// @param _airdropSigner Authorized backend signer for claims.
    /// @param _stakingVault ERC4626 vault for optional direct staking.
    constructor(
        address _initialOwner,
        address _airdropToken,
        address _airdropSigner,
        address _stakingVault
    )
        Ownable(_initialOwner)
        EIP712("AirdropDistributor", "1")
    {
        _airdropToken.requireNotAddressZero();
        _airdropSigner.requireNotAddressZero();
        _stakingVault.requireNotAddressZero();
        if (IERC4626(_stakingVault).asset() != address(_airdropToken)) {
            revert AirdropDistributor__UnsupportedStakingVault();
        }

        i_airdropToken = IERC20(_airdropToken);
        s_airdropSigner = _airdropSigner;
        s_stakingVault = IERC4626(_stakingVault);
    }

    /// @notice Updates the authorized airdrop signer address.
    /// @dev Only callable by contract owner.
    /// @param _newAirdropSigner New signer address to authorize.
    function setAirdropSigner(address _newAirdropSigner) external {
        _checkOwner();
        _newAirdropSigner.requireNotAddressZero();

        s_airdropSigner = _newAirdropSigner;

        emit AirdropSignerSet(_newAirdropSigner);
    }

    /// @notice Updates the staking vault address.
    /// @dev Only callable by contract owner.
    /// @param _newStakingVault New ERC4626 vault for direct staking.
    function setStakingVault(address _newStakingVault) external {
        _checkOwner();
        _newStakingVault.requireNotAddressZero();
        if (IERC4626(_newStakingVault).asset() != address(i_airdropToken)) {
            revert AirdropDistributor__UnsupportedStakingVault();
        }

        s_stakingVault = IERC4626(_newStakingVault);

        emit StakingVaultSet(_newStakingVault);
    }

    /// @notice Allows owner to withdraw tokens from the contract.
    /// @param _token Address of the token to withdraw.
    /// @param _amount Amount of tokens to withdraw.
    function withdrawTokens(address _token, uint256 _amount) external {
        _checkOwner();

        IERC20 token = IERC20(_token);

        _token.requireNotAddressZero();
        _amount.requireNotValueZero();

        uint256 tokenBalance = token.balanceOf(address(this));
        if (tokenBalance < _amount) revert AirdropDistributor__InsufficientTokenBalance(_token, tokenBalance, _amount);

        token.safeTransfer(msg.sender, _amount);

        emit TokensWithdrawn(_token, msg.sender, _amount);
    }

    /// @notice Claims airdrop tokens using a valid signature.
    /// @dev Verifies EIP-712 signature and distributes tokens or stakes them.
    /// @param _user The airdrop recipient.
    /// @param _metadata Any metadata associated with this claim.
    /// @param _amount Amount of tokens authorized in the signature.
    /// @param _deadline Expiration timestamp for the signature.
    /// @param _signature EIP-712 signature from authorized signer.
    /// @param _stake If true, deposits tokens directly to staking vault.
    function claim(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _deadline,
        bytes memory _signature,
        bool _stake
    )
        external
    {
        _user.requireNotAddressZero();
        bytes(_metadata).length.requireNotValueZero();
        _amount.requireNotValueZero();
        bytes(_signature).length.requireNotValueZero();
        _beforeDeadline(_deadline);

        uint256 nonce = ++s_nonces[_user];
        bytes32 messageHash = getClaimStructHash(_user, _metadata, _amount, nonce, _deadline, _stake);
        address signer = messageHash.recover(_signature);

        if (s_usedMetadatas[keccak256(bytes(_metadata))]) {
            revert AirdropDistributor__MetadataAlreadyUsed(_metadata);
        }
        if (signer != s_airdropSigner) {
            revert AirdropDistributor__InvalidClaimSignature(messageHash, _signature, signer, s_airdropSigner);
        }

        s_usedMetadatas[keccak256(bytes(_metadata))] = true;
        if (_stake) {
            i_airdropToken.approve(address(s_stakingVault), _amount);
            s_stakingVault.deposit(_amount, _user);
        } else {
            i_airdropToken.safeTransfer(_user, _amount);
        }

        emit Claimed(_user, _amount, _deadline, nonce, _signature, _stake);
    }

    /// @dev Validates that deadline has not passed. Reverts if current timestamp exceeds deadline.
    /// @param _deadline Timestamp to validate against current time.
    function _beforeDeadline(uint256 _deadline) internal view {
        if (_deadline < block.timestamp) revert AirdropDistributor__DeadlinePassed(_deadline, block.timestamp);
    }

    /// @notice Returns the airdrop token address.
    /// @return Address of the ERC20 token being distributed.
    function getAirdropToken() external view returns (address) {
        return address(i_airdropToken);
    }

    /// @notice Returns the current authorized signer address.
    /// @return Address authorized to sign claim messages.
    function getAirdropSigner() external view returns (address) {
        return address(s_airdropSigner);
    }

    /// @notice Returns the current staking vault address.
    /// @return Address of the ERC4626 vault for direct staking.
    function getStakingVault() external view returns (address) {
        return address(s_stakingVault);
    }

    /// @notice Returns the next nonce for a user.
    /// @param _user Address to query nonce for.
    /// @return Next nonce value that will be used for claiming.
    function getNextNonce(address _user) external view returns (uint256) {
        return s_nonces[_user] + 1;
    }

    /// @notice Generates EIP-712 struct hash for claim verification.
    /// @param _user Address of the claiming user.
    /// @param _metadata Any metadata associated with this claim.
    /// @param _amount Amount of tokens in the claim.
    /// @param _nonce Nonce for replay protection.
    /// @param _deadline Expiration timestamp for the claim.
    /// @param _stake Whether to stake the claimed tokens or not.
    /// @return EIP-712 compliant struct hash for the claim.
    function getClaimStructHash(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline,
        bool _stake
    )
        public
        view
        returns (bytes32)
    {
        bytes32 claimStructHash = _hashTypedDataV4(
            keccak256(
                abi.encode(CLAIM_TYPE_HASH, _user, keccak256(bytes(_metadata)), _amount, _nonce, _deadline, _stake)
            )
        );

        return claimStructHash;
    }
}
