// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {MyNFT, IERC721Receiver} from "../src/MyNFT.sol";
interface Vm { function prank(address sender) external; function expectRevert(bytes calldata data) external; }
contract NFTReceiver is IERC721Receiver {
    function onERC721Received(address, address, uint256, bytes calldata) external pure returns (bytes4) { return IERC721Receiver.onERC721Received.selector; }
}
contract MyNFTTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    MyNFT private nft;
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    function setUp() public { nft = new MyNFT(); nft.mint(ALICE, 1); }

    function testMintAndTransfer() public {
        require(nft.ownerOf(1) == ALICE && nft.balanceOf(ALICE) == 1, "mint");
        vm.prank(ALICE); nft.transferFrom(ALICE, BOB, 1);
        require(nft.ownerOf(1) == BOB && nft.balanceOf(ALICE) == 0, "transfer");
    }
    function testApprovedOperatorCanTransfer() public {
        vm.prank(ALICE); nft.approve(BOB, 1);
        vm.prank(BOB); nft.transferFrom(ALICE, BOB, 1);
        require(nft.ownerOf(1) == BOB && nft.getApproved(1) == address(0), "approved transfer");
    }
    function testSafeTransferToReceiver() public {
        NFTReceiver receiver = new NFTReceiver();
        vm.prank(ALICE); nft.safeTransferFrom(ALICE, address(receiver), 1);
        require(nft.ownerOf(1) == address(receiver), "safe transfer");
    }
    function testUnauthorizedTransferReverts() public {
        vm.expectRevert(abi.encodeWithSelector(MyNFT.NotAuthorized.selector));
        nft.transferFrom(ALICE, BOB, 1);
    }
    function testMintRejectsNonOwner() public {
        vm.prank(ALICE); vm.expectRevert(abi.encodeWithSelector(MyNFT.NotOwner.selector)); nft.mint(BOB, 2);
    }
    function testOwnerOfRejectsMissingToken() public {
        vm.expectRevert(abi.encodeWithSelector(MyNFT.NonexistentToken.selector)); nft.ownerOf(99);
    }
}
