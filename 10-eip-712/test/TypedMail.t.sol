// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {TypedMail} from "../src/TypedMail.sol";
interface Vm { function addr(uint256 privateKey) external returns (address); function sign(uint256 privateKey, bytes32 digest) external returns (uint8 v, bytes32 r, bytes32 s); function chainId(uint256 newChainId) external; }
contract TypedMailTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    uint256 private constant TEST_KEY = 0xB0B;
    TypedMail private mail;
    function setUp() public { mail = new TypedMail(); }
    function testTypedSignatureRecoversSigner() public {
        address from = vm.addr(TEST_KEY); address to = address(0xA11CE);
        bytes32 digest = mail.digestMail(from, to, "Hello typed data");
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        require(mail.recoverMail(from, to, "Hello typed data", v, r, s) == from, "wrong signer");
    }
    function testDomainBindsChainId() public {
        bytes32 first = mail.digestMail(address(1), address(2), "same message");
        vm.chainId(block.chainid + 1);
        bytes32 second = mail.digestMail(address(1), address(2), "same message");
        require(first != second, "chain id missing from domain");
    }
    function testSignatureBindsMessageContents() public {
        address from = vm.addr(TEST_KEY); address to = address(0xA11CE);
        bytes32 digest = mail.digestMail(from, to, "before");
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        require(mail.recoverMail(from, to, "after", v, r, s) != from, "contents not bound");
    }
}
