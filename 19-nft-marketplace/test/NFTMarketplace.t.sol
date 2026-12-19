// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";
import {MarketNFT} from "../src/MarketNFT.sol";

/// @dev A contract that cannot hold NFTs (no onERC721Received), used to test safe transfers.
contract NoReceiver {
    function buy(NFTMarketplace market, address nft, uint256 id) external payable {
        market.buyItem{value: msg.value}(nft, id);
    }
}

/// @dev A seller that tries to withdraw twice by calling back in when it receives ETH.
contract GreedySeller {
    NFTMarketplace private immutable market;
    bool public secondWithdrawWorked;

    constructor(NFTMarketplace _market) {
        market = _market;
    }

    function onERC721Received(address, address, uint256, bytes calldata) external pure returns (bytes4) {
        return this.onERC721Received.selector;
    }

    function mintApproveList(MarketNFT nft, uint256 price) external returns (uint256 id) {
        id = nft.mint();
        nft.approve(address(market), id);
        market.listItem(address(nft), id, price);
    }

    function withdraw() external {
        market.withdrawProceeds();
    }

    receive() external payable {
        try market.withdrawProceeds() {
            secondWithdrawWorked = true;
        } catch {}
    }
}

contract NFTMarketplaceTest is Test {
    NFTMarketplace private market;
    MarketNFT private nft;
    address private constant OWNER = address(0xFEE5);
    address private constant SELLER = address(0x5E11);
    address private constant BUYER = address(0xB0B);
    uint256 private constant PRICE = 1 ether;
    uint256 private constant FEE_BPS = 250; // 2.5%
    uint256 private tokenId;

    function setUp() public {
        vm.prank(OWNER);
        market = new NFTMarketplace(FEE_BPS);
        nft = new MarketNFT();
        vm.prank(SELLER);
        tokenId = nft.mint();
        vm.deal(BUYER, 10 ether);
    }

    function _list() private {
        vm.startPrank(SELLER);
        nft.approve(address(market), tokenId);
        market.listItem(address(nft), tokenId, PRICE);
        vm.stopPrank();
    }

    function testListKeepsNftWithSeller() public {
        _list();
        NFTMarketplace.Listing memory listing = market.getListing(address(nft), tokenId);
        assertEq(listing.seller, SELLER);
        assertEq(listing.price, PRICE);
        assertEq(nft.ownerOf(tokenId), SELLER); // not moved, only approved
    }

    function testListNeedsApproval() public {
        vm.prank(SELLER);
        vm.expectRevert(NFTMarketplace.NotApprovedForMarketplace.selector);
        market.listItem(address(nft), tokenId, PRICE);
    }

    function testListWorksWithApprovalForAll() public {
        vm.startPrank(SELLER);
        nft.setApprovalForAll(address(market), true);
        market.listItem(address(nft), tokenId, PRICE);
        vm.stopPrank();
        assertEq(market.getListing(address(nft), tokenId).price, PRICE);
    }

    function testOnlyOwnerCanList() public {
        vm.prank(BUYER);
        vm.expectRevert(NFTMarketplace.NotNftOwner.selector);
        market.listItem(address(nft), tokenId, PRICE);
    }

    function testZeroPriceRejected() public {
        vm.startPrank(SELLER);
        nft.approve(address(market), tokenId);
        vm.expectRevert(NFTMarketplace.PriceMustBeAboveZero.selector);
        market.listItem(address(nft), tokenId, 0);
        vm.stopPrank();
    }

    function testCannotListTwice() public {
        _list();
        vm.prank(SELLER);
        vm.expectRevert(NFTMarketplace.AlreadyListed.selector);
        market.listItem(address(nft), tokenId, PRICE);
    }

    function testBuyMovesNftAndSplitsMoney() public {
        _list();
        vm.prank(BUYER);
        market.buyItem{value: PRICE}(address(nft), tokenId);
        assertEq(nft.ownerOf(tokenId), BUYER);
        uint256 fee = (PRICE * FEE_BPS) / 10_000;
        assertEq(market.proceeds(OWNER), fee);
        assertEq(market.proceeds(SELLER), PRICE - fee);
        assertEq(market.getListing(address(nft), tokenId).price, 0); // listing removed
    }

    function testBuyWithWrongAmountReverts() public {
        _list();
        vm.prank(BUYER);
        vm.expectRevert(abi.encodeWithSelector(NFTMarketplace.WrongPayment.selector, PRICE, PRICE - 1));
        market.buyItem{value: PRICE - 1}(address(nft), tokenId);
    }

    function testBuyUnlistedReverts() public {
        vm.prank(BUYER);
        vm.expectRevert(NFTMarketplace.NotListed.selector);
        market.buyItem{value: PRICE}(address(nft), tokenId);
    }

    function testCannotBuySameItemTwice() public {
        _list();
        vm.prank(BUYER);
        market.buyItem{value: PRICE}(address(nft), tokenId);
        vm.prank(BUYER);
        vm.expectRevert(NFTMarketplace.NotListed.selector);
        market.buyItem{value: PRICE}(address(nft), tokenId);
    }

    function testStaleListingAfterSellerMovesNft() public {
        _list();
        vm.prank(SELLER);
        nft.transferFrom(SELLER, address(0xCAFE), tokenId);
        vm.prank(BUYER);
        vm.expectRevert(NFTMarketplace.SellerNoLongerOwnsNft.selector);
        market.buyItem{value: PRICE}(address(nft), tokenId);
    }

    function testBuyerContractWithoutReceiverReverts() public {
        _list();
        NoReceiver noReceiver = new NoReceiver();
        vm.expectRevert(); // ERC721InvalidReceiver from OpenZeppelin
        noReceiver.buy{value: PRICE}(market, address(nft), tokenId);
        assertEq(nft.ownerOf(tokenId), SELLER);
    }

    function testUpdateAndCancel() public {
        _list();
        vm.prank(SELLER);
        market.updateListing(address(nft), tokenId, 2 ether);
        assertEq(market.getListing(address(nft), tokenId).price, 2 ether);
        vm.prank(BUYER);
        vm.expectRevert(NFTMarketplace.NotSeller.selector);
        market.cancelListing(address(nft), tokenId);
        vm.prank(SELLER);
        market.cancelListing(address(nft), tokenId);
        assertEq(market.getListing(address(nft), tokenId).seller, address(0));
    }

    function testSellerAndOwnerWithdraw() public {
        _list();
        vm.prank(BUYER);
        market.buyItem{value: PRICE}(address(nft), tokenId);
        uint256 fee = (PRICE * FEE_BPS) / 10_000;
        vm.prank(SELLER);
        market.withdrawProceeds();
        vm.prank(OWNER);
        market.withdrawProceeds();
        assertEq(SELLER.balance, PRICE - fee);
        assertEq(OWNER.balance, fee);
        assertEq(address(market).balance, 0);
        vm.prank(SELLER);
        vm.expectRevert(NFTMarketplace.NoProceeds.selector);
        market.withdrawProceeds();
    }

    function testReentrantWithdrawGetsPaidOnce() public {
        GreedySeller greedy = new GreedySeller(market);
        uint256 id = greedy.mintApproveList(nft, PRICE);
        vm.prank(BUYER);
        market.buyItem{value: PRICE}(address(nft), id);
        greedy.withdraw();
        uint256 fee = (PRICE * FEE_BPS) / 10_000;
        assertFalse(greedy.secondWithdrawWorked());
        assertEq(address(greedy).balance, PRICE - fee);
        assertEq(address(market).balance, fee); // owner's fee is still there
    }

    function testFeeAboveMaxRejected() public {
        vm.expectRevert(NFTMarketplace.FeeTooHigh.selector);
        new NFTMarketplace(1_001);
    }

    function testFuzzMoneyAlwaysAddsUp(uint96 price) public {
        vm.assume(price > 0);
        vm.startPrank(SELLER);
        nft.approve(address(market), tokenId);
        market.listItem(address(nft), tokenId, price);
        vm.stopPrank();
        vm.deal(BUYER, price);
        vm.prank(BUYER);
        market.buyItem{value: price}(address(nft), tokenId);
        // Seller's share + owner's fee is exactly what the buyer paid, no wei lost or created.
        assertEq(market.proceeds(SELLER) + market.proceeds(OWNER), price);
        assertEq(address(market).balance, price);
    }
}
