# 11 - MultiSig Wallet

## What this is
A fixed 2-of-3 multisig wallet has three owners. An owner submits a transaction; two distinct owners must confirm it before an owner can execute it. Owners can revoke confirmations before execution.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 6 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Two-owner execution, threshold enforcement, confirmation revocation, duplicate confirmation rejection, non-owner rejection, and failed target call rollback.

## Project layout
- `src/MultiSigWallet.sol` - fixed 3-owner, 2-confirmation wallet.
- `test/MultiSigWallet.t.sol` - local wallet behavior tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
A multisig separates transaction creation from authorization. Distinct owners must approve the same transaction before the wallet executes it.
