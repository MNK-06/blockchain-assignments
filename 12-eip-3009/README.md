# 12 - EIP-3009 Transfer Authorization

## What this is
EIP-3009 lets a token holder sign a transfer authorization that a relayer submits. This contract uses an EIP-712 domain, validity bounds, and a single-use nonce.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Valid authorization, replay rejection, future and expired validity bounds, and invalid signature rejection.

## Project layout
- `src/AuthorizationToken.sol` - token and signed transfer function.
- `test/AuthorizationToken.t.sol` - tests using forge-std `Test` and `vm.sign`.
- `lib/forge-std/` and `remappings.txt` - installed test library and import mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A relayer can submit a signature without holding the sender's key. The signed fields bind the transfer to the sender, recipient, amount, time window, nonce, chain, and token contract.
