// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {StorageFactory} from "../src/StorageFactory.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";

contract StorageFactoryTest is Test {
    StorageFactory private factory;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);

    function setUp() public {
        factory = new StorageFactory();
    }

    function testCreateDeploysChildOwnedByCaller() public {
        vm.prank(ALICE);
        SimpleStorage child = factory.create();
        assertEq(factory.childCount(), 1);
        assertEq(address(factory.children(0)), address(child));
        assertEq(child.owner(), ALICE);
        assertEq(child.factory(), address(factory));
        assertEq(factory.ownerOf(address(child)), ALICE);
        assertGt(address(child).code.length, 0); // real code lives at the new address
    }

    function testEachChildHasItsOwnStorage() public {
        vm.prank(ALICE);
        factory.create();
        vm.prank(BOB);
        factory.create();
        vm.prank(ALICE);
        factory.sfStore(0, 7);
        vm.prank(BOB);
        factory.sfStore(1, 42);
        assertEq(factory.sfGet(0), 7);
        assertEq(factory.sfGet(1), 42);
    }

    function testCreateAddressFollowsFactoryNonce() public {
        // A contract's first CREATE uses nonce 1. vm.computeCreateAddress does the RLP maths for us.
        address expected = vm.computeCreateAddress(address(factory), 1);
        vm.prank(ALICE);
        SimpleStorage child = factory.create();
        assertEq(address(child), expected);
    }

    function testCreate2LandsOnPredictedAddress() public {
        bytes32 salt = keccak256("my-salt");
        address predicted = factory.predictAddress(salt, ALICE);
        assertEq(predicted.code.length, 0); // nothing there yet
        vm.prank(ALICE);
        SimpleStorage child = factory.create2(salt);
        assertEq(address(child), predicted);
        // forge-std's own CREATE2 helper agrees with our maths.
        bytes memory initCode = abi.encodePacked(type(SimpleStorage).creationCode, abi.encode(ALICE));
        assertEq(predicted, vm.computeCreate2Address(salt, keccak256(initCode), address(factory)));
    }

    function testCreate2DifferentOwnerGivesDifferentAddress() public view {
        bytes32 salt = keccak256("same-salt");
        assertTrue(factory.predictAddress(salt, ALICE) != factory.predictAddress(salt, BOB));
    }

    function testCreate2SameSaltTwiceReverts() public {
        bytes32 salt = keccak256("once");
        vm.startPrank(ALICE);
        factory.create2(salt);
        vm.expectRevert(); // the address is already taken
        factory.create2(salt);
        vm.stopPrank();
    }

    function testOnlyChildOwnerCanStoreThroughFactory() public {
        vm.prank(ALICE);
        factory.create();
        vm.prank(BOB);
        vm.expectRevert(StorageFactory.NotChildOwner.selector);
        factory.sfStore(0, 1);
    }

    function testOutsiderCannotStoreDirectlyInChild() public {
        vm.prank(ALICE);
        SimpleStorage child = factory.create();
        vm.prank(BOB);
        vm.expectRevert(SimpleStorage.NotOwner.selector);
        child.store(1);
        vm.prank(ALICE); // the owner can also call the child directly
        child.store(5);
        assertEq(child.retrieve(), 5);
    }

    function testBadIndexReverts() public {
        vm.expectRevert(StorageFactory.IndexOutOfRange.selector);
        factory.sfGet(0);
    }

    function testChildrenOfListsOnlyThatOwner() public {
        vm.startPrank(ALICE);
        factory.create();
        factory.create2(bytes32(uint256(1)));
        vm.stopPrank();
        vm.prank(BOB);
        factory.create();
        address[] memory aliceChildren = factory.childrenOf(ALICE);
        assertEq(aliceChildren.length, 2);
        assertEq(factory.childrenOf(BOB).length, 1);
        assertEq(aliceChildren[0], address(factory.children(0)));
        assertEq(aliceChildren[1], address(factory.children(1)));
    }

    function testChildPeopleList() public {
        vm.prank(ALICE);
        SimpleStorage child = factory.create();
        child.addPerson("Numan", 7);
        child.addPerson("Ali", 3);
        assertEq(child.peopleCount(), 2);
        assertEq(child.nameToFavoriteNumber("Numan"), 7);
        (string memory name, uint256 number) = child.people(1);
        assertEq(name, "Ali");
        assertEq(number, 3);
    }

    function testFuzzPredictionAlwaysMatches(bytes32 salt, address owner) public {
        vm.assume(owner != address(0));
        address predicted = factory.predictAddress(salt, owner);
        vm.prank(owner);
        SimpleStorage child = factory.create2(salt);
        assertEq(address(child), predicted);
        assertEq(child.owner(), owner);
    }
}
