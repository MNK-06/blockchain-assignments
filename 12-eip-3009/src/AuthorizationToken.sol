// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice ERC-20 style token with EIP-3009 transferWithAuthorization.
contract AuthorizationToken {
    bytes32 private constant DOMAIN_TYPEHASH = keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");
    bytes32 private constant AUTH_TYPEHASH = keccak256("TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)");
    bytes32 private constant NAME_HASH = keccak256("AuthorizationToken");
    bytes32 private constant VERSION_HASH = keccak256("1");
    string public constant name = "AuthorizationToken";
    string public constant symbol = "AUT";
    uint8 public constant decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(bytes32 => bool)) public authorizationState;
    error ZeroAddress(); error InsufficientBalance(); error AuthorizationAlreadyUsed(); error NotYetValid(); error Expired(); error InvalidSignature();
    event Transfer(address indexed from, address indexed to, uint256 value);
    event AuthorizationUsed(address indexed authorizer, bytes32 indexed nonce);

    constructor(uint256 initialSupply) { totalSupply = initialSupply; balanceOf[msg.sender] = initialSupply; emit Transfer(address(0), msg.sender, initialSupply); }
    function transfer(address to, uint256 value) external returns (bool) {
        if (to == address(0)) revert ZeroAddress();
        if (balanceOf[msg.sender] < value) revert InsufficientBalance();
        balanceOf[msg.sender] -= value; balanceOf[to] += value; emit Transfer(msg.sender, to, value); return true;
    }
    function domainSeparator() public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_TYPEHASH, NAME_HASH, VERSION_HASH, block.chainid, address(this)));
    }
    function transferWithAuthorization(address from, address to, uint256 value, uint256 validAfter, uint256 validBefore, bytes32 nonce, uint8 v, bytes32 r, bytes32 s) external {
        if (block.timestamp <= validAfter) revert NotYetValid();
        if (block.timestamp >= validBefore) revert Expired();
        if (authorizationState[from][nonce]) revert AuthorizationAlreadyUsed();
        bytes32 structHash = keccak256(abi.encode(AUTH_TYPEHASH, from, to, value, validAfter, validBefore, nonce));
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", domainSeparator(), structHash));
        if (ecrecover(digest, v, r, s) != from || from == address(0) || to == address(0)) revert InvalidSignature();
        authorizationState[from][nonce] = true;
        if (balanceOf[from] < value) revert InsufficientBalance();
        balanceOf[from] -= value; balanceOf[to] += value;
        emit Transfer(from, to, value); emit AuthorizationUsed(from, nonce);
    }
}
