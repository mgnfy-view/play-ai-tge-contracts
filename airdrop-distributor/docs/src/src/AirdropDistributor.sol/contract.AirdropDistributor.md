# AirdropDistributor
[Git Source](https://github.com/mgnfy-view/play-ai-tge-contracts/blob/f4fa043946a85652bbc9b8f00e5a0b7e374510a3/src/AirdropDistributor.sol)

**Inherits:**
Ownable, EIP712, [IAirdropDistributor](/home/sahil/Projects/freelance/evm/play-ai-tge-contracts/airdrop-distributor/docs/src/src/interfaces/IAirdropDistributor.sol/interface.IAirdropDistributor.md)

**Author:**
mgnfy-view.

Distributes airdrop tokens to eligible users via EIP-712 signatures.
Uses EIP-712 signatures for gasless claiming and supports direct staking.


## State Variables
### CLAIM_TYPE_HASH
*EIP-712 type hash for claim signatures. Keccak256 hash of
"Claim(address user,uint256 amount,uint256 nonce,uint256 deadline)".*


```solidity
bytes32 internal constant CLAIM_TYPE_HASH =
    keccak256(bytes("Claim(address user,uint256 amount,uint256 nonce,uint256 deadline)"));
```


### i_airdropToken
*The ERC20 token being distributed in the airdrop.*


```solidity
IERC20 internal immutable i_airdropToken;
```


### s_airdropSigner
*Address authorized to sign airdrop claim messages.
Backend signer that validates user eligibility off-chain.*


```solidity
address internal s_airdropSigner;
```


### s_stakingVault
*ERC4626 vault where users can directly stake claimed tokens for additional yield.*


```solidity
IERC4626 internal s_stakingVault;
```


### s_nonces
*Tracks claim nonces for each user to prevent replay attacks.*


```solidity
mapping(address user => uint256 nonce) internal s_nonces;
```


## Functions
### constructor

*Initializes the airdrop distributor contract.
Sets up EIP-712 domain separator and validates all addresses.*


```solidity
constructor(
    address _initialOwner,
    address _airdropToken,
    address _airdropSigner,
    address _stakingVault
)
    Ownable(_initialOwner)
    EIP712("AirdropDistributor", "1");
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_initialOwner`|`address`|Address that will own the contract.|
|`_airdropToken`|`address`|ERC20 token to be distributed.|
|`_airdropSigner`|`address`|Authorized backend signer for claims.|
|`_stakingVault`|`address`|ERC4626 vault for optional direct staking.|


### setAirdropSigner

Updates the authorized airdrop signer address.

*Only callable by contract owner.*


```solidity
function setAirdropSigner(address _newAirdropSigner) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_newAirdropSigner`|`address`|New signer address to authorize.|


### setStakingVault

Updates the staking vault address.

*Only callable by contract owner.*


```solidity
function setStakingVault(address _newStakingVault) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_newStakingVault`|`address`|New ERC4626 vault for direct staking.|


### withdrawTokens

Allows owner to withdraw tokens from the contract.


```solidity
function withdrawTokens(address _token, uint256 _amount) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_token`|`address`|Address of the token to withdraw.|
|`_amount`|`uint256`|Amount of tokens to withdraw.|


### claim

Claims airdrop tokens using a valid signature.

*Verifies EIP-712 signature and distributes tokens or stakes them.*


```solidity
function claim(uint256 _amount, uint256 _deadline, bytes memory _signature, bool _stake) external;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_amount`|`uint256`|Amount of tokens authorized in the signature.|
|`_deadline`|`uint256`|Expiration timestamp for the signature.|
|`_signature`|`bytes`|EIP-712 signature from authorized signer.|
|`_stake`|`bool`|If true, deposits tokens directly to staking vault.|


### _beforeDeadline

*Validates that deadline has not passed. Reverts if current timestamp exceeds deadline.*


```solidity
function _beforeDeadline(uint256 _deadline) internal view;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_deadline`|`uint256`|Timestamp to validate against current time.|


### getAirdropToken

Returns the airdrop token address.


```solidity
function getAirdropToken() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|Address of the ERC20 token being distributed.|


### getAirdropSigner

Returns the current authorized signer address.


```solidity
function getAirdropSigner() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|Address authorized to sign claim messages.|


### getStakingVault

Returns the current staking vault address.


```solidity
function getStakingVault() external view returns (address);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`address`|Address of the ERC4626 vault for direct staking.|


### getNextNonce

Returns the next nonce for a user.


```solidity
function getNextNonce(address _user) external view returns (uint256);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`_user`|`address`|Address to query nonce for.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`uint256`|Next nonce value that will be used for claiming.|


### getClaimStructHash

Generates EIP-712 struct hash for claim verification.


```solidity
function getClaimStructHash(
    address _user,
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
|`_user`|`address`|Address of the claiming user.|
|`_amount`|`uint256`|Amount of tokens in the claim.|
|`_nonce`|`uint256`|Nonce for replay protection.|
|`_deadline`|`uint256`|Expiration timestamp for the claim.|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`bytes32`|EIP-712 compliant struct hash for the claim.|


