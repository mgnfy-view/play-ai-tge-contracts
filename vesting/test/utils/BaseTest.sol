// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test } from "forge-std-1.10.0/src/Test.sol";

import { Vesting } from "@src/Vesting.sol";
import { Token } from "@test/mocks/Token.sol";

contract BaseTest is Test {
    address internal s_owner;
    address internal s_vestingSigner;
    uint256 internal s_vestingSignerPrivateKey;
    address internal s_user;
    Token internal s_token;
    Vesting internal s_vesting;

    function setUp() public virtual {
        s_owner = makeAddr("owner");
        (s_vestingSigner, s_vestingSignerPrivateKey) = makeAddrAndKey("airdropSigner");
        s_user = makeAddr("user");
        s_token = new Token("Mock Token", "MT");
        s_vesting = new Vesting(s_owner, address(s_token), s_vestingSigner);
    }

    function _getUnlockSignature(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline
    )
        internal
        view
        returns (bytes memory)
    {
        bytes32 messageHash = s_vesting.getUnlockStructHash(_user, _metadata, _amount, _nonce, _deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(s_vestingSignerPrivateKey, messageHash);
        bytes memory signature = abi.encodePacked(r, s, v);

        return signature;
    }
}
