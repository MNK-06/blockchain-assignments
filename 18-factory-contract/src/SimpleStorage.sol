// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleStorage
/// @notice The "child" contract that the factory makes copies of.
///         It saves one favourite number and a list of people with their numbers.
contract SimpleStorage {
    struct Person {
        string name;
        uint256 favoriteNumber;
    }

    /// @notice Who this copy belongs to (the person who asked the factory, not the factory itself).
    address public immutable owner;
    /// @notice The factory that deployed this copy. It may act for the owner.
    address public immutable factory;
    uint256 private _favoriteNumber;
    Person[] public people;
    mapping(string => uint256) public nameToFavoriteNumber;

    error NotOwner();

    event NumberStored(uint256 number);
    event PersonAdded(string name, uint256 favoriteNumber);

    constructor(address _owner) {
        owner = _owner;
        factory = msg.sender;
    }

    /// @notice Change the saved number. Only the owner, or the factory acting for the owner, may do it.
    /// @dev The factory itself checks that its caller is the owner before calling this.
    function store(uint256 number) external {
        if (msg.sender != owner && msg.sender != factory) revert NotOwner();
        _favoriteNumber = number;
        emit NumberStored(number);
    }

    function retrieve() external view returns (uint256) {
        return _favoriteNumber;
    }

    function addPerson(string calldata name, uint256 favoriteNumber) external {
        people.push(Person({name: name, favoriteNumber: favoriteNumber}));
        nameToFavoriteNumber[name] = favoriteNumber;
        emit PersonAdded(name, favoriteNumber);
    }

    function peopleCount() external view returns (uint256) {
        return people.length;
    }
}
