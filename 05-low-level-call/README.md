# 05 - Low-Level Calls

## What this is
This project demonstrates Solidity's low-level `call`, `staticcall`, and value-bearing `call`. Each returns a success flag and return data, so the caller must inspect failure instead of assuming the call worked.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build successful; 5 passed, 0 failed, 0 skipped. Full output: `proof.txt`.

## What the tests check
State-changing call, read-only static call, target revert reporting, successful Ether payment, and rejected Ether payment with failure data.

## Project layout
- `src/LowLevelCall.sol` - examples plus test target contracts.
- `test/LowLevelCall.t.sol` - tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, run output, and study notes.

## What I learned
Low-level calls do not automatically bubble up a target's revert. The caller receives a boolean and bytes and must choose how to handle them. `staticcall` prevents state changes for the duration of the call.
