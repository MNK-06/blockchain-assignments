// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice EIP-712 typed Mail hashing and signer recovery example.
contract TypedMail {
    bytes32 private constant DOMAIN_TYPEHASH = keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 private constant MAIL_TYPEHASH = keccak256("Mail(address from,address to,string contents)");
    bytes32 private constant NAME_HASH = keccak256("TypedMail");
    bytes32 private constant VERSION_HASH = keccak256("1");

    function domainSeparator() public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_TYPEHASH, NAME_HASH, VERSION_HASH, block.chainid, address(this)));
    }

    function hashMail(address from, address to, string calldata contents) public pure returns (bytes32) {
        bytes32 structHash = keccak256(abi.encode(MAIL_TYPEHASH, from, to, keccak256(bytes(contents))));
        return structHash;
    }

    function digestMail(address from, address to, string calldata contents) external view returns (bytes32) {
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator(), hashMail(from, to, contents)));
    }

    function recoverMail(address from, address to, string calldata contents, uint8 v, bytes32 r, bytes32 s) external view returns (address) {
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator(), hashMail(from, to, contents)));
        return ecrecover(digest, v, r, s);
    }
}
