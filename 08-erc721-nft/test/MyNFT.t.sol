// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {MyNFT} from "../src/MyNFT.sol";
import {Test} from "forge-std/Test.sol";
contract NFTReceiver {
    function onERC721Received(address, address, uint256, bytes calldata) external pure returns (bytes4) { return 0x150b7a02; }
}
contract MyNFTTest is Test {
    MyNFT private nft;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    function setUp() public { nft = new MyNFT(); nft.mint(ALICE, 1); }

    function testMintAndTransfer() public {
        assertEq(nft.ownerOf(1), ALICE);
        assertEq(nft.balanceOf(ALICE), 1);
        vm.prank(ALICE); nft.transferFrom(ALICE, BOB, 1);
        assertEq(nft.ownerOf(1), BOB);
        assertEq(nft.balanceOf(ALICE), 0);
    }
    function testApprovedOperatorCanTransfer() public {
        vm.prank(ALICE); nft.approve(BOB, 1);
        vm.prank(BOB); nft.transferFrom(ALICE, BOB, 1);
        assertEq(nft.ownerOf(1), BOB);
        assertEq(nft.getApproved(1), address(0));
    }
    function testSafeTransferToReceiver() public {
        NFTReceiver receiver = new NFTReceiver();
        vm.prank(ALICE); nft.safeTransferFrom(ALICE, address(receiver), 1);
        assertEq(nft.ownerOf(1), address(receiver));
    }
    function testUnauthorizedTransferReverts() public {
        vm.expectRevert();
        nft.transferFrom(ALICE, BOB, 1);
    }
    function testMintRejectsNonOwner() public {
        vm.prank(ALICE); vm.expectRevert(abi.encodeWithSelector(MyNFT.NotMinter.selector)); nft.mint(BOB, 2);
    }
    function testOwnerOfRejectsMissingToken() public {
        vm.expectRevert(); nft.ownerOf(99);
    }
}
