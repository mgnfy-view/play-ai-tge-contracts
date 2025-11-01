// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAirdropDistributor {
    error AirdropDistributor__UnsupportedStakingVault();
    error AirdropDistributor__InsufficientTokenBalance(address _token, uint256 _currentBalance, uint256 _exepctedAmount);
    error AirdropDistributor__DeadlinePassed(uint256 _deadline, uint256 _currentTimestamp);
    error AirdropDistributor__InvalidClaimSignature(
        bytes32 _messageHash, bytes _signature, address _signer, address _expectedSigner
    );
    error AirdropDistributor__MetadataAlreadyUsed(string _metadata);

    event AirdropSignerSet(address indexed newAirdropSigner);
    event StakingVaultSet(address indexed newStakingVault);
    event TokensWithdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
    event Claimed(
        address indexed claimer,
        uint256 indexed amount,
        uint256 deadline,
        uint256 nonce,
        bytes signature,
        bool indexed stake
    );

    function setAirdropSigner(address _newAirdropSigner) external;
    function setStakingVault(address _newStakingVault) external;
    function withdrawTokens(address _token, uint256 _amount) external;
    function claim(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _deadline,
        bytes memory _signature,
        bool _stake
    )
        external;

    function getAirdropToken() external view returns (address);
    function getAirdropSigner() external view returns (address);
    function getStakingVault() external view returns (address);
    function getNextNonce(address _user) external view returns (uint256);
    function getClaimStructHash(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline,
        bool _stake
    )
        external
        view
        returns (bytes32);
}
