// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseTest } from "@test/utils/BaseTest.sol";

contract PermitTests is BaseTest {
    function test_gaslessApprovalSucceeds() external {
        address[] memory users = new address[](1);
        users[0] = s_user;
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 1_000e18;
        vm.startPrank(s_minter);
        s_token.mint(users, amounts);
        vm.stopPrank();

        address recipient = makeAddr("recipient");
        uint256 deadline = block.timestamp + 10 minutes;

        (uint8 v, bytes32 r, bytes32 s) =
            _createPermitSignature(s_user, recipient, amounts[0], s_token.nonces(s_user), deadline, s_userPrivateKey);
        s_token.permit(s_user, recipient, amounts[0], deadline, v, r, s);

        assertEq(s_token.allowance(s_user, recipient), amounts[0]);
        assertEq(s_token.nonces(s_user), 1);
    }

    function _createPermitSignature(
        address _owner,
        address _spender,
        uint256 _value,
        uint256 _nonce,
        uint256 _deadline,
        uint256 _privateKey
    )
        internal
        view
        returns (uint8, bytes32, bytes32)
    {
        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"),
                _owner,
                _spender,
                _value,
                _nonce,
                _deadline
            )
        );

        bytes32 hash = keccak256(abi.encodePacked("\x19\x01", s_token.DOMAIN_SEPARATOR(), structHash));

        return vm.sign(_privateKey, hash);
    }
}
