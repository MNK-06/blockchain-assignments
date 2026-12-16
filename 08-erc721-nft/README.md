# 08 - ERC-721 NFT

## What this is
An ERC-721 is a standard for unique, individually identified tokens. This project implements ownership, balances, approvals, transfers, and safe transfers. The deployer alone can mint tokens.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 6 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Mint and transfer, approved operator transfer and approval clearing, safe transfer to a compatible receiver, unauthorized transfer rejection, non-owner mint rejection, and lookup of a missing token.

## Project layout
- `src/MyNFT.sol` - minimal ERC-721 contract and receiver interface.
- `test/MyNFT.t.sol` - local tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, proof output, and notes.

## What I learned
ERC-721 tracks one owner per token ID. Approvals grant transfer permission, and safe transfers check that a contract recipient knows how to receive NFTs.
