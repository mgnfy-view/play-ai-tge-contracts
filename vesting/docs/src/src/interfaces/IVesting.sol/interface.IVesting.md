# IVesting
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/991030074c89244575885386ad99852af5ea27f7/src/interfaces/IVesting.sol)


## Functions
### setVestingSigner


```solidity
function setVestingSigner(address _newAirdropSigner) external;
```

### withdrawTokens


```solidity
function withdrawTokens(address _token, uint256 _amount) external;
```

### unlock


```solidity
function unlock(string memory _metadata, uint256 _amount, uint256 _deadline, bytes memory _signature) external;
```

### getVestingToken


```solidity
function getVestingToken() external view returns (address);
```

### getVestingSigner


```solidity
function getVestingSigner() external view returns (address);
```

### getNextNonce


```solidity
function getNextNonce(address _user) external view returns (uint256);
```

### getMetadata


```solidity
function getMetadata(address _user, uint256 _nonce) external view returns (string memory);
```

### getUnlockStructHash


```solidity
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
```

## Events
### VestingSignerSet

```solidity
event VestingSignerSet(address indexed newAirdropSigner);
```

### TokensWithdrawn

```solidity
event TokensWithdrawn(address indexed token, address indexed recipient, uint256 indexed amount);
```

### Unlocked

```solidity
event Unlocked(
    address indexed claimer,
    string indexed metadata,
    uint256 indexed amount,
    uint256 deadline,
    uint256 nonce,
    bytes signature
);
```

## Errors
### Vesting__InsufficientTokenBalance

```solidity
error Vesting__InsufficientTokenBalance(address _token, uint256 _currentBalance, uint256 _exepctedAmount);
```

### Vesting__DeadlinePassed

```solidity
error Vesting__DeadlinePassed(uint256 _deadline, uint256 _currentTimestamp);
```

### Vesting__InvalidClaimSignature

```solidity
error Vesting__InvalidClaimSignature(bytes32 _messageHash, bytes _signature, address _signer, address _expectedSigner);
```

