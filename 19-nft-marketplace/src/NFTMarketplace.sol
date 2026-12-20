// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title NFTMarketplace
/// @notice Owners list their NFTs for a price in ETH. Buyers pay that price and get the NFT.
/// @dev Key ideas:
///      - The NFT stays in the seller's wallet while it is listed. The seller only gives the marketplace
///        *approval* to move it. That means listing costs nothing to undo.
///      - Sellers are paid with the "pull" pattern: the price is added to `proceeds` and the seller
///        calls `withdrawProceeds` later. A seller contract that rejects ETH can't block a sale.
///      - A small marketplace fee (in basis points, 100 = 1%) goes to the marketplace owner.
contract NFTMarketplace is ReentrancyGuard {
    struct Listing {
        address seller;
        uint256 price; // in wei; 0 means "not listed"
    }

    /// @notice Highest allowed fee: 10%.
    uint256 public constant MAX_FEE_BPS = 1_000;

    address public immutable owner;
    uint256 public immutable feeBps;

    /// @notice nft contract => token id => listing
    mapping(address nft => mapping(uint256 tokenId => Listing)) private _listings;
    /// @notice ETH each address can withdraw (sellers' sales and the owner's fees).
    mapping(address account => uint256 amount) public proceeds;

    error FeeTooHigh();
    error PriceMustBeAboveZero();
    error NotNftOwner();
    error NotApprovedForMarketplace();
    error AlreadyListed();
    error NotListed();
    error NotSeller();
    error WrongPayment(uint256 expected, uint256 sent);
    error SellerNoLongerOwnsNft();
    error NoProceeds();
    error WithdrawFailed();

    event ItemListed(address indexed seller, address indexed nft, uint256 indexed tokenId, uint256 price);
    event ItemCanceled(address indexed seller, address indexed nft, uint256 indexed tokenId);
    event ItemBought(address indexed buyer, address indexed nft, uint256 indexed tokenId, uint256 price);
    event ProceedsWithdrawn(address indexed account, uint256 amount);

    constructor(uint256 _feeBps) {
        if (_feeBps > MAX_FEE_BPS) revert FeeTooHigh();
        owner = msg.sender;
        feeBps = _feeBps;
    }

    // ---------------------------------------------------------------------
    // Modifiers (checks shared by several functions)
    // ---------------------------------------------------------------------

    modifier isNftOwner(address nft, uint256 tokenId) {
        if (IERC721(nft).ownerOf(tokenId) != msg.sender) revert NotNftOwner();
        _;
    }

    modifier isListed(address nft, uint256 tokenId) {
        if (_listings[nft][tokenId].price == 0) revert NotListed();
        _;
    }

    // ---------------------------------------------------------------------
    // Seller actions
    // ---------------------------------------------------------------------

    /// @notice Put an NFT up for sale. First call `approve(marketplace, tokenId)` or `setApprovalForAll` on the NFT.
    function listItem(address nft, uint256 tokenId, uint256 price) external isNftOwner(nft, tokenId) {
        if (price == 0) revert PriceMustBeAboveZero();
        if (_listings[nft][tokenId].price != 0) revert AlreadyListed();
        _requireApproval(nft, tokenId);
        _listings[nft][tokenId] = Listing({seller: msg.sender, price: price});
        emit ItemListed(msg.sender, nft, tokenId, price);
    }

    /// @notice Change the price of your listing.
    function updateListing(address nft, uint256 tokenId, uint256 newPrice) external isListed(nft, tokenId) {
        if (_listings[nft][tokenId].seller != msg.sender) revert NotSeller();
        if (newPrice == 0) revert PriceMustBeAboveZero();
        _listings[nft][tokenId].price = newPrice;
        emit ItemListed(msg.sender, nft, tokenId, newPrice);
    }

    /// @notice Take your NFT off the market.
    function cancelListing(address nft, uint256 tokenId) external isListed(nft, tokenId) {
        if (_listings[nft][tokenId].seller != msg.sender) revert NotSeller();
        delete _listings[nft][tokenId];
        emit ItemCanceled(msg.sender, nft, tokenId);
    }

    // ---------------------------------------------------------------------
    // Buyer action
    // ---------------------------------------------------------------------

    /// @notice Pay exactly the listed price and receive the NFT.
    function buyItem(address nft, uint256 tokenId) external payable nonReentrant isListed(nft, tokenId) {
        Listing memory listing = _listings[nft][tokenId];
        if (msg.value != listing.price) revert WrongPayment(listing.price, msg.value);
        // The seller might have sent the NFT away after listing. Then the listing is stale.
        if (IERC721(nft).ownerOf(tokenId) != listing.seller) revert SellerNoLongerOwnsNft();

        // Effects first: remove the listing and record who is owed what.
        delete _listings[nft][tokenId];
        uint256 fee = (msg.value * feeBps) / 10_000;
        proceeds[owner] += fee;
        proceeds[listing.seller] += msg.value - fee;

        // Interaction last: move the NFT. safeTransferFrom checks a contract buyer can hold NFTs.
        IERC721(nft).safeTransferFrom(listing.seller, msg.sender, tokenId);
        emit ItemBought(msg.sender, nft, tokenId, listing.price);
    }

    // ---------------------------------------------------------------------
    // Getting paid
    // ---------------------------------------------------------------------

    /// @notice Withdraw all the ETH you are owed.
    function withdrawProceeds() external nonReentrant {
        uint256 amount = proceeds[msg.sender];
        if (amount == 0) revert NoProceeds();
        proceeds[msg.sender] = 0; // set to zero BEFORE sending
        (bool ok,) = msg.sender.call{value: amount}("");
        if (!ok) revert WithdrawFailed();
        emit ProceedsWithdrawn(msg.sender, amount);
    }

    // ---------------------------------------------------------------------
    // Views
    // ---------------------------------------------------------------------

    function getListing(address nft, uint256 tokenId) external view returns (Listing memory) {
        return _listings[nft][tokenId];
    }

    function _requireApproval(address nft, uint256 tokenId) private view {
        IERC721 token = IERC721(nft);
        if (token.getApproved(tokenId) != address(this) && !token.isApprovedForAll(msg.sender, address(this))) {
            revert NotApprovedForMarketplace();
        }
    }
}
