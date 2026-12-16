# Learn: ERC-721 NFT

ERC-721 is a token standard for unique items. A token ID identifies one NFT, and each ID has one owner. It exists so wallets and marketplaces can use a shared way to inspect and transfer NFTs.

## Contract functions in order
1. `name`, `symbol`, owner and mappings hold collection information and token records.
2. `supportsInterface` reports support for the ERC-721 and ERC-165 interface identifiers.
3. `ownerOf` returns the owner or reverts if the token does not exist.
4. `mint` lets only the deployer create a new token for a nonzero address.
5. `approve` authorizes one address to transfer a particular token.
6. `setApprovalForAll` authorizes or revokes an operator for all the caller's NFTs.
7. `transferFrom` checks current ownership and approval, changes balances and owner, clears the old token approval, and emits `Transfer`.
8. The two `safeTransferFrom` versions support transfers with or without extra data.
9. `_safeTransfer` performs the transfer and, for contract recipients, calls `onERC721Received`; a missing or incorrect response reverts.

## Test ideas
- `testMintAndTransfer`: owner and balances update.
- `testApprovedOperatorCanTransfer`: a single-token approval works and is cleared.
- `testSafeTransferToReceiver`: a contract returning the required receiver selector accepts an NFT.
- `testUnauthorizedTransferReverts`: an unrelated address cannot transfer.
- `testMintRejectsNonOwner`: minting is restricted.
- `testOwnerOfRejectsMissingToken`: unknown IDs are rejected.

## Questions and answers
- **How is an NFT different from a fungible token?** Each token ID is unique rather than interchangeable.
- **What is token approval?** Permission for one address to transfer one token.
- **Why safe transfer?** It prevents sending an NFT to a contract that cannot handle it.
- **Who can mint in this example?** Only the deploying owner.

## Common traps
- Keep balances and ownership mappings consistent on every transfer.
- Clear per-token approval after a transfer.
- Check the recipient is not zero.
- A contract recipient must return the exact receiver callback selector for safe transfer.
- This compact educational implementation does not cover every metadata or marketplace extension.
