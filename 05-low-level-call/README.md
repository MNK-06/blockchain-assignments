# 05 - Low-Level Calls

## What this is
This project demonstrates Solidity's low-level `call`, `staticcall`, and value-bearing `call`. The examples return the EVM success flag and raw return data so the caller can handle failures.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 5 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
State-changing calls, read-only static calls, target revert reporting, successful Ether payment, and rejected Ether payment reporting.

## Project layout
- `src/LowLevelCall.sol` - call examples and test targets.
- `test/LowLevelCall.t.sol` - tests using forge-std `Test` and `vm`.
- `lib/forge-std/` - installed test library.
- `remappings.txt` - forge-std import path.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and study notes.

## What I learned
A low-level call returns a status flag that the caller must inspect. `staticcall` prevents state changes for the duration of a call.
