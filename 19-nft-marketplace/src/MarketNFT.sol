// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @title MarketNFT
/// @notice A simple NFT collection to sell on the marketplace. Anyone can mint the next token to themself.
contract MarketNFT is ERC721 {
    uint256 public nextTokenId;

    constructor() ERC721("Market NFT", "MNFT") {}

    /// @notice Mint the next token id to the caller.
    function mint() external returns (uint256 tokenId) {
        tokenId = nextTokenId++;
        _safeMint(msg.sender, tokenId);
    }
}
