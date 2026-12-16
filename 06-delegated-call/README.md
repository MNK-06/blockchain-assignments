# 06 - Delegated Call

## What this is
`delegatecall` runs code from another contract while keeping the caller's storage, address, and original sender. Storage slots must match exactly or the logic can overwrite unrelated caller data.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build successful; 2 passed, 0 failed, 0 skipped. See `proof.txt`.

## What the tests check
A compatible host stores a value written by delegated logic, while the intentionally incompatible host has its admin and packed tag corrupted by a slot-zero write.

## Project layout
- `src/DelegatedCall.sol` - logic, compatible host, and broken layout host.
- `test/DelegatedCall.t.sol` - behavior and storage collision tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
With delegatecall, code comes from the target but storage belongs to the caller. Matching storage layout is essential for proxy and library patterns.
