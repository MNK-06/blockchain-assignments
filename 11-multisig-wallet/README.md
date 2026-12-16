# 11 - MultiSig Wallet

## What this is
A fixed 2-of-3 wallet has three owners. One owner submits a transaction; two distinct owners confirm it before an owner can execute it. An owner may revoke a confirmation before execution.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 6 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Two-owner execution, confirmation threshold, revocation, duplicate confirmation rejection, non-owner rejection, and failed-call rollback.

## Project layout
- `src/MultiSigWallet.sol` - fixed 3-owner, 2-confirmation wallet.
- `test/MultiSigWallet.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A multisig separates transaction submission from authorization. Two different owners approve the same transaction before execution.
