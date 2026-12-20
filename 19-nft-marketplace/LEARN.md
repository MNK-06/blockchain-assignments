# Learn: NFT Marketplace

An NFT marketplace (like OpenSea) connects people who own NFTs with people who want to buy them. The smart contract makes the swap safe: the buyer's ETH and the seller's NFT change hands in one transaction, or nothing happens.

## Contract parts in order
1. `Listing` struct: `seller` and `price`. A price of 0 means "not listed".
2. `owner` and `feeBps` (immutable): who gets the fee and how big it is. `MAX_FEE_BPS` = 10%.
3. `_listings[nft][tokenId]`: a nested mapping, because the marketplace works with **any** ERC-721 contract.
4. `proceeds[account]`: ETH each address can withdraw.
5. Modifiers `isNftOwner` and `isListed` hold checks used by several functions.
6. `listItem` - the owner lists; the marketplace must be approved first (`_requireApproval`).
7. `updateListing` and `cancelListing` - seller only.
8. `buyItem` - `payable` and `nonReentrant`. Checks the exact price and that the seller still owns the NFT. Then deletes the listing, records proceeds and fee, and finally calls `safeTransferFrom`.
9. `withdrawProceeds` - sets the balance to zero **before** sending ETH.

## Flow
1. Seller: `nft.approve(marketplace, tokenId)`
2. Seller: `marketplace.listItem(nft, tokenId, price)`
3. Buyer: `marketplace.buyItem{value: price}(nft, tokenId)` - NFT moves to the buyer
4. Seller: `marketplace.withdrawProceeds()` - ETH moves to the seller

## Test ideas
- Happy path: list, buy, withdraw, check every balance.
- Each check: owner only, approval needed, price > 0, exact payment, listed or not.
- Stale listing: the seller transfers the NFT elsewhere after listing.
- `NoReceiver` contract: OpenZeppelin's safe transfer refuses to send an NFT to a contract that can't handle it.
- `GreedySeller`: tries to call `withdrawProceeds` again from `receive`. `nonReentrant` and the zeroed balance stop it.
- Fuzz the price to check the fee maths never loses or creates wei.

## Questions and answers
- **Why not move the NFT into the marketplace when listing?** Approval is enough, costs less gas, and the seller keeps their NFT until it sells.
- **Why pull payments?** If the seller is a contract that rejects ETH, a push payment would make every purchase fail. With pull, the sale works and the seller withdraws later.
- **What are basis points?** Hundredths of a percent. 250 bps = 2.5%.
- **What does `ReentrancyGuard` do?** It blocks a function from being entered again while it is still running.

## Common mistakes and security traps
- Not checking the seller still owns the NFT (stale listings).
- Sending ETH before updating balances (re-entrancy).
- Accepting `msg.value` greater than the price without refunding the extra. This contract asks for the exact amount.
- Fee rounding: the fee rounds down, and the seller gets the rest, so nothing is lost.
- Front-running: a seller could raise the price just before a buyer's transaction lands. Real marketplaces often let the buyer pass a maximum price.
