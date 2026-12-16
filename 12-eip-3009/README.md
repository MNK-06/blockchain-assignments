# 12 - EIP-3009 Transfer Authorization

## What this is
EIP-3009 lets a token holder sign an off-chain authorization for a relayer to transfer tokens. This example uses an EIP-712 domain, time bounds, and a per-signer nonce to block replay.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Valid signed transfer, replay rejection, not-yet-valid and expired windows, and invalid signature rejection.

## Project layout
- `src/AuthorizationToken.sol` - token and signed transfer function.
- `test/AuthorizationToken.t.sol` - local EIP-712 signatures and failure tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and learning notes.

## What I learned
A relayer can submit a signature without holding the sender's key. The signed fields bind the transfer to a recipient, amount, time window, nonce, chain, and token contract.
