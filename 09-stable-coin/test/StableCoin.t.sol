// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {StableCoin} from "../src/StableCoin.sol";
import {Test} from "forge-std/Test.sol";
contract StableCoinTest is Test {
    StableCoin private coin;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    function setUp() public { coin = new StableCoin(); }
    function testOwnerMints() public { coin.mint(ALICE, 500); assertEq(coin.balanceOf(ALICE), 500); assertEq(coin.totalSupply(), 500); }
    function testNonOwnerCannotMint() public {
        vm.prank(ALICE); vm.expectRevert(abi.encodeWithSelector(StableCoin.NotOwner.selector)); coin.mint(ALICE, 1);
    }
    function testHolderBurnsOwnTokens() public {
        coin.mint(ALICE, 500); vm.prank(ALICE); coin.burn(120);
        assertEq(coin.balanceOf(ALICE), 380); assertEq(coin.totalSupply(), 380);
    }
    function testBurnAboveBalanceReverts() public {
        vm.expectRevert(abi.encodeWithSelector(StableCoin.InsufficientBalance.selector)); coin.burn(1);
    }
    function testOwnershipCanTransfer() public {
        coin.transferOwnership(ALICE); vm.prank(ALICE); coin.mint(BOB, 7);
        assertEq(coin.balanceOf(BOB), 7);
    }
}
