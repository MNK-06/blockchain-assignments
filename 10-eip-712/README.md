# 10 - EIP-712 Typed Data

## What this is
EIP-712 hashes structured data with a domain separator. The domain ties a signature to a name, version, chain ID, and verifying contract so signatures cannot be freely replayed elsewhere.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 3 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Typed signature recovery, chain ID separation, and message-content binding.

## Project layout
- `src/TypedMail.sol` - domain and typed Mail digest/recovery.
- `test/TypedMail.t.sol` - local signature tests using `vm.sign`.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
Typed data includes both a domain and a typed structure. Both parts are hashed into the signed digest, so changing either invalidates the signature.
