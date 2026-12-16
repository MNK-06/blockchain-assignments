# 06 - Delegated Call

## What this is
`delegatecall` runs another contract's code using the caller's storage, address, and original sender. This project shows a compatible storage layout and an intentionally broken one.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 2 passed, 0 failed, 0 skipped. Full output: `proof.txt`.

## What the tests check
The compatible host stores a delegated value; the incompatible host has its admin and packed tag corrupted by the same slot-zero write.

## Project layout
- `src/DelegatedCall.sol` - logic and the two storage layouts.
- `test/DelegatedCall.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - test library and import mapping.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
With delegatecall, code comes from the target, but storage belongs to the caller. The two storage layouts must match or the code can overwrite important caller data.
