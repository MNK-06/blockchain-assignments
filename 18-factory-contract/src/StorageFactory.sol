// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {SimpleStorage} from "./SimpleStorage.sol";

/// @title StorageFactory
/// @notice A factory is a contract that deploys other contracts.
///         This one makes new SimpleStorage contracts in two ways:
///         1. `create`  - uses CREATE. The new address depends on the factory's nonce, so you only know it after.
///         2. `create2` - uses CREATE2 with a salt. The new address can be worked out BEFORE deploying.
///         It also keeps a list of every child and lets owners talk to their child through the factory.
contract StorageFactory {
    /// @notice Every SimpleStorage this factory has made, oldest first.
    SimpleStorage[] public children;
    /// @notice The owner of each child, so the factory can check who is allowed to change it.
    mapping(address child => address owner) public ownerOf;
    /// @notice All children belonging to one owner.
    mapping(address owner => address[] childList) private _childrenOf;

    error IndexOutOfRange();
    error NotChildOwner();

    event ChildCreated(address indexed child, address indexed owner, bool usedCreate2, bytes32 salt);

    /// @notice Deploy a new SimpleStorage with plain CREATE (the `new` keyword).
    function create() external returns (SimpleStorage child) {
        child = new SimpleStorage(msg.sender);
        _record(child, false, bytes32(0));
    }

    /// @notice Deploy a new SimpleStorage with CREATE2, so its address is known ahead of time.
    /// @dev Using the same salt twice from the same factory reverts, because the address is already used.
    function create2(bytes32 salt) external returns (SimpleStorage child) {
        child = new SimpleStorage{salt: salt}(msg.sender);
        _record(child, true, salt);
    }

    /// @notice Work out where `create2(salt)` will put the contract for `owner`, without deploying.
    /// @dev CREATE2 address = last 20 bytes of keccak256(0xff ++ factory ++ salt ++ keccak256(initCode)).
    ///      The init code includes the constructor argument, so a different owner gives a different address.
    function predictAddress(bytes32 salt, address owner) public view returns (address) {
        bytes memory initCode = abi.encodePacked(type(SimpleStorage).creationCode, abi.encode(owner));
        bytes32 hash = keccak256(abi.encodePacked(bytes1(0xff), address(this), salt, keccak256(initCode)));
        return address(uint160(uint256(hash)));
    }

    /// @notice Store a number in child number `index`. Only that child's owner may do this.
    function sfStore(uint256 index, uint256 number) external {
        SimpleStorage child = _child(index);
        if (ownerOf[address(child)] != msg.sender) revert NotChildOwner();
        child.store(number);
    }

    /// @notice Read the number saved in child number `index`.
    function sfGet(uint256 index) external view returns (uint256) {
        return _child(index).retrieve();
    }

    function childCount() external view returns (uint256) {
        return children.length;
    }

    function childrenOf(address owner) external view returns (address[] memory) {
        return _childrenOf[owner];
    }

    function _record(SimpleStorage child, bool usedCreate2, bytes32 salt) private {
        children.push(child);
        ownerOf[address(child)] = msg.sender;
        _childrenOf[msg.sender].push(address(child));
        emit ChildCreated(address(child), msg.sender, usedCreate2, salt);
    }

    function _child(uint256 index) private view returns (SimpleStorage) {
        if (index >= children.length) revert IndexOutOfRange();
        return children[index];
    }
}
