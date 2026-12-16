// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Recovers the signer of a personal-sign style EIP-191 message hash.
contract MessageSigner {
    function toEthSignedMessageHash(bytes32 messageHash) public pure returns (bytes32) {
        return keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", messageHash));
    }

    function recover(bytes32 messageHash, uint8 v, bytes32 r, bytes32 s) external pure returns (address) {
        return ecrecover(toEthSignedMessageHash(messageHash), v, r, s);
    }
}
