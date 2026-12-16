# 08 - ERC-721 NFT

## What this is
`MyNFT` is an NFT collection built on OpenZeppelin `ERC721`. Each token ID is unique. The deployer is the only address allowed to mint.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 6 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Mint and transfer, approved operator transfer and approval clearing, safe transfer to a compatible receiver, unauthorized transfer rejection, non-minter rejection, and missing token lookup.

## Project layout
- `src/MyNFT.sol` - small collection extension of OpenZeppelin `ERC721`.
- `test/MyNFT.t.sol` - tests using forge-std `Test`.
- `lib/openzeppelin-contracts/` and `lib/forge-std/` - installed libraries.
- `remappings.txt` - library import aliases.
- `proof.txt` - real Forge output.
- `LEARN.md` - study notes.

## What I learned
OpenZeppelin ERC-721 handles unique ownership, balances, approvals, and safe transfers. The collection contract only adds its name, symbol, and minter rule.
