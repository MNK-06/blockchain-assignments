# 19 - NFT Marketplace

## What this is
A marketplace where NFT owners list their tokens for a price in ETH and buyers pay that price to get them. Built with OpenZeppelin `IERC721` and `ReentrancyGuard`.
- The NFT **stays in the seller's wallet** while listed. The seller only gives the marketplace approval to move it.
- Sellers are paid with the **pull** pattern: their money is added to `proceeds`, and they call `withdrawProceeds()` when they want it.
- The marketplace owner earns a small fee, set at deploy time in basis points (100 = 1%, max 10%).

`MarketNFT` is a small OpenZeppelin ERC-721 collection used to have something to sell.

## How to check it
Run `forge build` and `forge test -vvv` in this folder.

## Proof it works
Foundry 1.7.1, Solidity 0.8.39; forced build succeeded; 17 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
- Listing keeps the NFT with the seller; listing needs `approve` or `setApprovalForAll`
- Only the NFT owner can list; zero price and double listing are rejected
- Buying moves the NFT to the buyer and splits the money between seller and fee
- Wrong payment, unlisted items and buying twice are rejected
- A stale listing (the seller moved the NFT away) can't be bought
- A buyer contract that can't hold NFTs is rejected by `safeTransferFrom`
- Update price and cancel; only the seller can do either
- Seller and owner withdraw their proceeds; withdrawing again reverts
- A seller contract that tries to withdraw twice (re-entrancy) is paid once
- A fee above 10% is rejected
- Fuzz test: seller share + fee always equals the price, no wei lost

## Project layout
- `src/NFTMarketplace.sol` - list, update, cancel, buy, withdraw.
- `src/MarketNFT.sol` - small ERC-721 collection built on OpenZeppelin.
- `test/NFTMarketplace.t.sol` - tests using forge-std `Test`, plus helper contracts for the attack cases.
- `lib/openzeppelin-contracts/` and `lib/forge-std/` - installed libraries.
- `remappings.txt` - library import aliases.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A marketplace never needs to hold the NFT: an approval is enough. Paying sellers by letting them withdraw (pull) is safer than sending ETH during the sale (push).
