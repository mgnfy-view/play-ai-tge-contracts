# IAirdropDistributor
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/f4fa043946a85652bbc9b8f00e5a0b7e374510a3/src/interfaces/IAirdropDistributor.sol)


## Functions
### setAirdropSigner


```solidity
function setAirdropSigner(address _newAirdropSigner) external;
```

### setStakingVault


```solidity
function setStakingVault(address _newStakingVault) external;
```

### withdrawTokens


```solidity
function withdrawTokens(address _token, uint256 _amount) external;
```

### claim


```solidity
function claim(uint256 _amount, uint256 _deadline, bytes memory _signature, bool _stake) external;
```

### getAirdropToken


```solidity
function getAirdropToken() external view returns (address);
```

### getAirdropSigner


```solidity
function getAirdropSigner() external view returns (address);
```

### getStakingVault


```solidity
function getStakingVault() external view returns (address);
```

### getNextNonce


```solidity
function getNextNonce(address _user) external view returns (uint256);
```

### getClaimStructHash


```solidity
function getClaimStructHash(
    address _user,
    uint256 _amount,
    uint256 _nonce,
    uint256 _deadline
)
    external
    view
    returns (bytes32);
```

## Events
### AirdropSignerSet

```solidity
event AirdropSignerSet(address indexed newAirdropSigner);
```

### StakingVaultSet

```solidity
event StakingVaultSet(address indexed newStakingVault);
```

### TokensWithdrawn

```solidity
event TokensWithdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
```

### Claimed

```solidity
event Claimed(
    address indexed claimer,
    uint256 indexed amount,
    uint256 deadline,
    uint256 nonce,
    bytes signature,
    bool indexed stake
);
```

## Errors
### AirdropDistributor__UnsupportedStakingVault

```solidity
error AirdropDistributor__UnsupportedStakingVault();
```

### AirdropDistributor__InsufficientTokenBalance

```solidity
error AirdropDistributor__InsufficientTokenBalance(address _token, uint256 _currentBalance, uint256 _exepctedAmount);
```

### AirdropDistributor__DeadlinePassed

```solidity
error AirdropDistributor__DeadlinePassed(uint256 _deadline, uint256 _currentTimestamp);
```

### AirdropDistributor__InvalidClaimSignature

```solidity
error AirdropDistributor__InvalidClaimSignature(
    bytes32 _messageHash, bytes _signature, address _signer, address _expectedSigner
);
```

