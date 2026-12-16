// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken private token;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);

    function setUp() public {
        token = new MyToken(1000);
    }

    function testInitialSupplyBelongsToDeployer() public view {
        assertEq(token.totalSupply(), 1000);
        assertEq(token.balanceOf(address(this)), 1000);
    }

    function testTransfer() public {
        assertTrue(token.transfer(ALICE, 120));
        assertEq(token.balanceOf(ALICE), 120);
        assertEq(token.balanceOf(address(this)), 880);
    }

    function testTransferFromUsesAllowance() public {
        token.approve(ALICE, 100);
        vm.prank(ALICE);
        token.transferFrom(address(this), BOB, 40);
        assertEq(token.balanceOf(BOB), 40);
        assertEq(token.allowance(address(this), ALICE), 60);
    }

    function testTransferRejectsZeroAddress() public {
        vm.expectRevert();
        token.transfer(address(0), 1);
    }

    function testTransferRejectsInsufficientBalance() public {
        vm.expectRevert();
        token.transfer(ALICE, 1001);
    }

    function testTransferFromRejectsInsufficientAllowance() public {
        vm.expectRevert();
        token.transferFrom(address(this), BOB, 1);
    }
}
