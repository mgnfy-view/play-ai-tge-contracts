// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test } from "forge-std-1.10.0/src/Test.sol";

import { AirdropDistributor } from "@src/AirdropDistributor.sol";
import { StakingVault } from "@test/mocks/StakingVault.sol";
import { Token } from "@test/mocks/Token.sol";

contract BaseTest is Test {
    address internal s_owner;
    address internal s_airdropSigner;
    uint256 internal s_airdropSignerPrivateKey;
    address internal s_user;
    Token internal s_token;
    StakingVault internal s_stakingVault;
    AirdropDistributor internal s_distributor;

    function setUp() public virtual {
        s_owner = makeAddr("owner");
        (s_airdropSigner, s_airdropSignerPrivateKey) = makeAddrAndKey("airdropSigner");
        s_user = makeAddr("user");
        s_token = new Token("Mock Token", "MT");
        s_stakingVault = new StakingVault(s_token, "Staking Vault", "STKV");
        s_distributor = new AirdropDistributor(s_owner, address(s_token), s_airdropSigner, address(s_stakingVault));
    }

    function _getClaimSignature(
        address _user,
        string memory _metadata,
        uint256 _amount,
        uint256 _nonce,
        uint256 _deadline,
        bool _stake
    )
        internal
        view
        returns (bytes memory)
    {
        bytes32 messageHash = s_distributor.getClaimStructHash(_user, _metadata, _amount, _nonce, _deadline, _stake);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(s_airdropSignerPrivateKey, messageHash);
        bytes memory signature = abi.encodePacked(r, s, v);

        return signature;
    }
}
