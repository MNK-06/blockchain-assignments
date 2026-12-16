// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {MessageSigner} from "../src/MessageSigner.sol";
interface Vm { function addr(uint256 privateKey) external returns (address); function sign(uint256 privateKey, bytes32 digest) external returns (uint8 v, bytes32 r, bytes32 s); }

contract MessageSignerTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 private constant TEST_KEY = 0xA11CE;
    MessageSigner private signer;
    function setUp() public { signer = new MessageSigner(); }

    function testRecoverPersonalSignAddress() public {
        bytes32 messageHash = keccak256(bytes("hello from EIP-191"));
        bytes32 digest = signer.toEthSignedMessageHash(messageHash);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        require(signer.recover(messageHash, v, r, s) == vm.addr(TEST_KEY), "wrong signer");
    }

    function testDifferentMessageDoesNotRecoverSigner() public {
        bytes32 messageHash = keccak256(bytes("original"));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, signer.toEthSignedMessageHash(messageHash));
        require(signer.recover(keccak256(bytes("changed")), v, r, s) != vm.addr(TEST_KEY), "message not bound");
    }
}
