// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {WETH} from "../src/WETH.sol";

interface Vm { function deal(address account, uint256 balance) external; function expectRevert(bytes calldata data) external; }

contract WETHTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    WETH private token;

    function setUp() public { token = new WETH(); vm.deal(address(this), 10 ether); }
    receive() external payable {}

    function testDepositMintsOneForOne() public {
        token.deposit{value: 1 ether}();
        require(token.balanceOf(address(this)) == 1 ether, "minted amount");
        require(address(token).balance == 1 ether, "backing ether");
    }

    function testReceiveAlsoWrapsEther() public {
        (bool ok,) = address(token).call{value: 2 ether}("");
        require(ok && token.balanceOf(address(this)) == 2 ether, "receive deposit");
    }

    function testWithdrawReturnsEtherAndBurns() public {
        token.deposit{value: 3 ether}();
        uint256 beforeBalance = address(this).balance;
        token.withdraw(2 ether);
        require(address(this).balance == beforeBalance + 2 ether, "ether returned");
        require(token.balanceOf(address(this)) == 1 ether, "remaining token");
        require(token.totalSupply() == 1 ether, "supply burned");
    }

    function testWithdrawRejectsMoreThanBalance() public {
        vm.expectRevert(abi.encodeWithSelector(WETH.InsufficientBalance.selector));
        token.withdraw(1);
    }
}
