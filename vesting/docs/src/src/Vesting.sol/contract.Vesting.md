# Vesting
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/991030074c89244575885386ad99852af5ea27f7/src/Vesting.sol)

**Inherits:**
Ownable, EIP712, [IVesting](/home/sahil/Projects/freelance/evm/play-ai-tge-contracts/vesting/docs/src/src/interfaces/IVesting.sol/interface.IVesting.md)

**Author:**
mgnfy-view

Manages vesting schedules and milestone-based token unlocks for PlayAI airdrop recipients

*Uses EIP-712 signatures to authorize token unlocks based on platform activity and time-based vesting*


## State Variables
### UNLOCK_TYPE_HASH
EIP-712 type hash for unlock signatures

*Keccak256 hash of "Unlock(address user,uint256 amount,uint256 nonce,uint256 deadline)"*


```solidity
bytes32 internal constant UNLOCK_TYPE_HASH =
    keccak256(bytes("Unlock(address user,uint256 amount,uint256 nonce,uint256 deadline)"));
```


### i_token
The PlayAI token being vested

*Immutable to prevent token switching after deployment*


```solidity
IERC20 internal immutable i_token;
```


### s_vestingSigner
Address authorized to sign vesting unlock messages

*Backend service that tracks vesting schedules and milestone completion*


```solidity
address internal s_vestingSigner;
```


### s_nonces
Tracks unlock nonces for each user to prevent replay attacks

*Incremented with each successful unlock*


```solidity
mapping(address user => uint256 nonce) internal s_nonces;
```


### s_unlockMetadata
Stores metadata for each unlock (e.g., milestone details, unlock reason)

*Maps user address => nonce => metadata string*


```solidity
mapping(address user => mapping(uint256 nonce => string)) internal s_unlockMetadata;
```


## Functions
### constructor

Initializes the vesting contract

*Sets up EIP-712 domain separator and validates all addresses*


```solidity
constructor(
    address _initialOwner,
    address _token,
    address _vestingSigner
)
    Ownable(_initialOwner)
    EIP712("Vesting", "1");
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_initialOwner`|`address`|Address that will own the contract|
|`_token`|`address`|PlayAI token address to be vested|
|`_vestingSigner`|`address`|Backend signer that authorizes unlocks based on milestones|


### setVestingSigner

Updates the authorized vesting signer address

*Only callable by contract owner*


```solidity
function setVestingSigner(address _newVestingSigner) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_newVestingSigner`|`address`|New backend signer address to authorize|


### withdrawTokens

Allows owner to withdraw tokens from the contract

*Emergency function to recover tokens*


```solidity
function withdrawTokens(address _token, uint256 _amount) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_token`|`address`|Address of the token to withdraw|
|`_amount`|`uint256`|Amount of tokens to withdraw|


### unlock

Unlocks vested tokens based on milestone completion or time-based vesting

*Backend tracks 6-month vesting period and milestone achievements*


```solidity
function unlock(string memory _metadata, uint256 _amount, uint256 _deadline, bytes memory _signature) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_metadata`|`string`|String describing the unlock reason (e.g., "6-month cliff", "Completed 100 tasks")|
|`_amount`|`uint256`|Amount of vested tokens to unlock|
|`_deadline`|`uint256`|Expiration timestamp for the signature|
|`_signature`|`bytes`|EIP-712 signature from authorized backend signer|


### _beforeDeadline

Validates that deadline has not passed

*Reverts if current timestamp exceeds deadline*


```solidity
function _beforeDeadline(uint256 _deadline) internal view;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_deadline`|`uint256`|Timestamp to validate against current time|


### getVestingToken

Returns the address of the token being vested


```solidity
function getVestingToken() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|Address of the PlayAI token being vested|


### getVestingSigner

Returns the current authorized signer address


```solidity
function getVestingSigner() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|Address of the backend service that authorizes unlocks|


### getNextNonce

Returns the next nonce for a user

*Used to construct the next valid unlock signature*


```solidity
function getNextNonce(address _user) external view returns (uint256);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address to query nonce for|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|Next nonce value that will be used for unlocking|


### getMetadata

Returns the unlock metadata for a specific unlock event.

*Retrieves the reason/details for a past unlock.*


```solidity
function getMetadata(address _user, uint256 _nonce) external view returns (string memory);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address of the user who unlocked tokens.|
|`_nonce`|`uint256`|Nonce of the specific unlock event.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`string`|Metadata string describing the unlock (e.g., milestone details).|


### getUnlockStructHash

Generates EIP-712 struct hash for unlock verification.


```solidity
function getUnlockStructHash(
    address _user,
    string memory _metadata,
    uint256 _amount,
    uint256 _nonce,
    uint256 _deadline
)
    public
    view
    returns (bytes32);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address of the user unlocking tokens.|
|`_metadata`|`string`|Metadata string describing the unlock (e.g., milestone details).|
|`_amount`|`uint256`|Amount of tokens being unlocked.|
|`_nonce`|`uint256`|Nonce for replay protection.|
|`_deadline`|`uint256`|Expiration timestamp for the unlock.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`bytes32`|EIP-712 compliant struct hash for the unlock.|


