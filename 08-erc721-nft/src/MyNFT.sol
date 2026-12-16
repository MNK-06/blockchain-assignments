// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @notice NFT collection using OpenZeppelin ERC721 with deployer-only minting.
contract MyNFT is ERC721 {
    address public immutable minter;
    error NotMinter();

    constructor() ERC721("Assignment NFT", "ANFT") {
        minter = msg.sender;
    }

    function mint(address to, uint256 tokenId) external {
        if (msg.sender != minter) revert NotMinter();
        _safeMint(to, tokenId);
    }
}
