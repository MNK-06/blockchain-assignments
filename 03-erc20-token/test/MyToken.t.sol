// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MyToken} from "../src/MyToken.sol";

interface Vm {
    function prank(address sender) external;
    function expectRevert(bytes calldata data) external;
}

contract MyTokenTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    MyToken private token;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);

    function setUp() public { token = new MyToken(1000); }

    function testInitialSupplyBelongsToDeployer() public view {
        require(token.totalSupply() == 1000, "supply");
        require(token.balanceOf(address(this)) == 1000, "owner balance");
    }

    function testTransfer() public {
        require(token.transfer(ALICE, 120), "return value");
        require(token.balanceOf(ALICE) == 120, "recipient balance");
        require(token.balanceOf(address(this)) == 880, "sender balance");
    }

    function testTransferFromUsesAllowance() public {
        token.approve(ALICE, 100);
        vm.prank(ALICE);
        token.transferFrom(address(this), BOB, 40);
        require(token.balanceOf(BOB) == 40, "recipient balance");
        require(token.allowance(address(this), ALICE) == 60, "remaining allowance");
    }

    function testTransferRejectsZeroAddress() public {
        vm.expectRevert(abi.encodeWithSelector(MyToken.ZeroAddress.selector));
        token.transfer(address(0), 1);
    }

    function testTransferRejectsInsufficientBalance() public {
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientBalance.selector));
        token.transfer(ALICE, 1001);
    }

    function testTransferFromRejectsInsufficientAllowance() public {
        vm.expectRevert(abi.encodeWithSelector(MyToken.InsufficientAllowance.selector));
        token.transferFrom(address(this), BOB, 1);
    }
}
