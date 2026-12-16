// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {StableCoin} from "../src/StableCoin.sol";
interface Vm { function prank(address sender) external; function expectRevert(bytes calldata data) external; }
contract StableCoinTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    StableCoin private coin;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    function setUp() public { coin = new StableCoin(); }
    function testOwnerMints() public { coin.mint(ALICE, 500); require(coin.balanceOf(ALICE) == 500 && coin.totalSupply() == 500, "mint"); }
    function testNonOwnerCannotMint() public {
        vm.prank(ALICE); vm.expectRevert(abi.encodeWithSelector(StableCoin.NotOwner.selector)); coin.mint(ALICE, 1);
    }
    function testHolderBurnsOwnTokens() public {
        coin.mint(ALICE, 500); vm.prank(ALICE); coin.burn(120);
        require(coin.balanceOf(ALICE) == 380 && coin.totalSupply() == 380, "burn");
    }
    function testBurnAboveBalanceReverts() public {
        vm.expectRevert(abi.encodeWithSelector(StableCoin.InsufficientBalance.selector)); coin.burn(1);
    }
    function testOwnershipCanTransfer() public {
        coin.transferOwnership(ALICE); vm.prank(ALICE); coin.mint(BOB, 7);
        require(coin.balanceOf(BOB) == 7, "new owner mint");
    }
}
