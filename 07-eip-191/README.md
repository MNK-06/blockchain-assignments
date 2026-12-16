# 07 - EIP-191 Signed Message

## What this is
EIP-191 defines a prefix for signing a message so it is distinguishable from a raw transaction hash. This example hashes a 32-byte message hash with the personal-sign prefix and recovers the signing address.

## How to check it
Run `forge build` and `forge test -vvv`.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build successful; 2 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
A signature made with `vm.sign` recovers the expected test address, and changing the message invalidates that signer match.

## Project layout
- `src/MessageSigner.sol` - EIP-191 hash and `ecrecover` logic.
- `test/MessageSigner.t.sol` - deterministic local signing tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and study notes.

## What I learned
A signature only proves a signer for the exact digest that was signed. Prefixing the message hash prevents it from being confused with a transaction signature.
