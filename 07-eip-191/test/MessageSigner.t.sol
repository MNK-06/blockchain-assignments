// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {MessageSigner} from "../src/MessageSigner.sol";
import {Test} from "forge-std/Test.sol";

contract MessageSignerTest is Test {
    uint256 private constant TEST_KEY = 0xA11CE;
    MessageSigner private signer;
    function setUp() public { signer = new MessageSigner(); }

    function testRecoverPersonalSignAddress() public {
        bytes32 messageHash = keccak256(bytes("hello from EIP-191"));
        bytes32 digest = signer.toEthSignedMessageHash(messageHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        assertEq(signer.recover(messageHash, v, r, s), vm.addr(TEST_KEY));
    }

    function testDifferentMessageDoesNotRecoverSigner() public {
        bytes32 messageHash = keccak256(bytes("original"));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, signer.toEthSignedMessageHash(messageHash));
        assertNotEq(signer.recover(keccak256(bytes("changed")), v, r, s), vm.addr(TEST_KEY));
    }
}
