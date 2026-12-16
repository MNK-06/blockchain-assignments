// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {TypedMail} from "../src/TypedMail.sol";
import {Test} from "forge-std/Test.sol";
contract TypedMailTest is Test {
    uint256 private constant TEST_KEY = 0xB0B;
    TypedMail private mail;
    function setUp() public { mail = new TypedMail(); }
    function testTypedSignatureRecoversSigner() public {
        address from = vm.addr(TEST_KEY); address to = address(0xA11CE);
        bytes32 digest = mail.digestMail(from, to, "Hello typed data");
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        assertEq(mail.recoverMail(from, to, "Hello typed data", v, r, s), from);
    }
    function testDomainBindsChainId() public {
        bytes32 first = mail.digestMail(address(1), address(2), "same message");
        vm.chainId(block.chainid + 1);
        bytes32 second = mail.digestMail(address(1), address(2), "same message");
        assertNotEq(first, second);
    }
    function testSignatureBindsMessageContents() public {
        address from = vm.addr(TEST_KEY); address to = address(0xA11CE);
        bytes32 digest = mail.digestMail(from, to, "before");
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(TEST_KEY, digest);
        assertNotEq(mail.recoverMail(from, to, "after", v, r, s), from);
    }
}
