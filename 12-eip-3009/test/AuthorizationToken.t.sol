// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {AuthorizationToken} from "../src/AuthorizationToken.sol";
import {Test} from "forge-std/Test.sol";
contract AuthorizationTokenTest is Test {
    uint256 private constant KEY = 0xC0FFEE;
    AuthorizationToken private token;
    address private signer;
    address private constant RECIPIENT = address(0xBEEF);
    function setUp() public { token = new AuthorizationToken(1000); signer = vm.addr(KEY); token.transfer(signer, 500); vm.warp(100); }
    function digest(uint256 validAfter, uint256 validBefore, bytes32 nonce) private view returns (bytes32) {
        bytes32 typeHash = keccak256("TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)");
        bytes32 structHash = keccak256(abi.encode(typeHash, signer, RECIPIENT, 100, validAfter, validBefore, nonce));
        return keccak256(abi.encodePacked("\x19\x01", token.domainSeparator(), structHash));
    }
    function submit(uint256 validAfter, uint256 validBefore, bytes32 nonce) private {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, digest(validAfter, validBefore, nonce));
        token.transferWithAuthorization(signer, RECIPIENT, 100, validAfter, validBefore, nonce, v, r, s);
    }
    function testValidAuthorizationTransfers() public {
        submit(50, 200, bytes32(uint256(1)));
        assertEq(token.balanceOf(RECIPIENT), 100);
        assertEq(token.balanceOf(signer), 400);
    }
    function testAuthorizationCannotReplay() public {
        bytes32 nonce = bytes32(uint256(2));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(KEY, digest(50, 200, nonce));
        token.transferWithAuthorization(signer, RECIPIENT, 100, 50, 200, nonce, v, r, s);
        vm.expectRevert(abi.encodeWithSelector(AuthorizationToken.AuthorizationAlreadyUsed.selector));
        token.transferWithAuthorization(signer, RECIPIENT, 100, 50, 200, nonce, v, r, s);
    }
    function testAuthorizationMustBeWithinTimeWindow() public {
        bytes32 futureNonce = bytes32(uint256(3));
        (uint8 vFuture, bytes32 rFuture, bytes32 sFuture) = vm.sign(KEY, digest(100, 200, futureNonce));
        vm.expectRevert(abi.encodeWithSelector(AuthorizationToken.NotYetValid.selector));
        token.transferWithAuthorization(signer, RECIPIENT, 100, 100, 200, futureNonce, vFuture, rFuture, sFuture);
        bytes32 expiredNonce = bytes32(uint256(4));
        (uint8 vExpired, bytes32 rExpired, bytes32 sExpired) = vm.sign(KEY, digest(50, 200, expiredNonce));
        vm.warp(200);
        vm.expectRevert(abi.encodeWithSelector(AuthorizationToken.Expired.selector));
        token.transferWithAuthorization(signer, RECIPIENT, 100, 50, 200, expiredNonce, vExpired, rExpired, sExpired);
    }
    function testInvalidSignatureReverts() public {
        vm.expectRevert(abi.encodeWithSelector(AuthorizationToken.InvalidSignature.selector));
        token.transferWithAuthorization(signer, RECIPIENT, 100, 50, 200, bytes32(uint256(5)), 27, bytes32(0), bytes32(0));
    }
}
