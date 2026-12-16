# Learn: ERC-721 NFT

ERC-721 is a token standard for unique items. A token ID identifies one NFT, and each ID has one owner. OpenZeppelin's `ERC721` provides the standard ownership and transfer behavior.

## Contract functions in order
1. The import brings in OpenZeppelin `ERC721`.
2. `minter` stores the deploying address; `NotMinter` reports unauthorized mint attempts.
3. The constructor sets the collection name and symbol and records the minter.
4. `mint` checks the caller and uses `_safeMint`, which creates the NFT and checks contract recipients can receive it.

The inherited OpenZeppelin functions include `ownerOf`, `balanceOf`, `approve`, `setApprovalForAll`, `transferFrom`, and `safeTransferFrom`.

## Test ideas
- `testMintAndTransfer`: token ownership and balances change correctly.
- `testApprovedOperatorCanTransfer`: token approval allows transfer and is cleared afterward.
- `testSafeTransferToReceiver`: a compatible contract receiver accepts an NFT.
- `testUnauthorizedTransferReverts`: an unrelated account cannot transfer.
- `testMintRejectsNonOwner`: only the configured minter can mint.
- `testOwnerOfRejectsMissingToken`: an unknown token ID is rejected.

The tests inherit forge-std `Test` for assertions and `vm.prank`.

## Questions and answers
- **How is an NFT different from a fungible token?** Each token ID is unique rather than interchangeable.
- **Who can mint in this example?** The deploying address.
- **What is token approval?** Permission to transfer one token or all of an owner's tokens.
- **Why safe transfer?** It checks that a contract recipient can handle an NFT.

## Common mistakes and security traps
- Use safe minting when a contract may receive a token.
- Keep the minter rule clear; mint authority can create new NFTs.
- Verify the receiver callback selector when implementing a custom receiver.
- OpenZeppelin handles ownership bookkeeping; avoid duplicating its mappings or transfer logic.
