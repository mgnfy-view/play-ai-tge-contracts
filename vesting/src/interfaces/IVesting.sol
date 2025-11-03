// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVesting {
    error Vesting__InsufficientTokenBalance(address _token, uint256 _currentBalance, uint256 _exepctedAmount);
    error Vesting__DeadlinePassed(uint256 _deadline, uint256 _currentTimestamp);
    error Vesting__InvalidClaimSignature(
        bytes32 _messageHash, bytes _signature, address _signer, address _expectedSigner
    );
    error Vesting__MetadataAlreadyUsed(string _metadata);

    event VestingSignerSet(address indexed newAirdropSigner);
    event TokensWithdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
    event Unlocked(
        address indexed claimer,
        string indexed metadata,
        uint256 indexed amount,
        uint256 deadline,
        uint256 nonce,
        bytes signature
    );

    function setVestingSigner(address _newAirdropSigner) external;
    function withdrawTokens(address _token, uint256 _amount) external;
    function unlock(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _deadline,
        bytes memory _signature
    )
        external;

    function getVestingToken() external view returns (address);
    function getVestingSigner() external view returns (address);
    function getNextNonce(address _user) external view returns (uint256);
    function getMetadata(address _user, uint256 _nonce) external view returns (string memory);
    function getUnlockStructHash(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline
    )
        external
        view
        returns (bytes32);
}
