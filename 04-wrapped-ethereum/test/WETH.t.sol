// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {WETH} from "../src/WETH.sol";
import {Test} from "forge-std/Test.sol";

contract WETHTest is Test {
    WETH private token;

    function setUp() public { token = new WETH(); vm.deal(address(this), 10 ether); }
    receive() external payable {}

    function testDepositMintsOneForOne() public {
        token.deposit{value: 1 ether}();
        assertEq(token.balanceOf(address(this)), 1 ether);
        assertEq(address(token).balance, 1 ether);
    }

    function testReceiveAlsoWrapsEther() public {
        (bool ok,) = address(token).call{value: 2 ether}("");
        assertTrue(ok);
        assertEq(token.balanceOf(address(this)), 2 ether);
    }

    function testWithdrawReturnsEtherAndBurns() public {
        token.deposit{value: 3 ether}();
        uint256 beforeBalance = address(this).balance;
        token.withdraw(2 ether);
        assertEq(address(this).balance, beforeBalance + 2 ether);
        assertEq(token.balanceOf(address(this)), 1 ether);
        assertEq(token.totalSupply(), 1 ether);
    }

    function testWithdrawRejectsMoreThanBalance() public {
        vm.expectRevert();
        token.withdraw(1);
    }
}
