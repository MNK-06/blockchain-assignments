# 20 - Solidity Programming

## What this is
One small app, a **student registry**, written to use the core features of the Solidity language in one place. Students pay a fee to enroll, the teacher (owner) adds test scores, and the contract works out each student's grade. Every feature has a short comment next to it in the code.

Features shown: value types, `string`, `enum`, `struct`, dynamic and fixed arrays, mappings and nested mappings, `constant`, `immutable`, constructor, modifiers, custom errors, `require`, `revert`, `assert`, events, `payable`, `receive`, `fallback`, `view`, `pure`, `storage` / `memory` / `calldata`, `unchecked`, inheritance, `abstract`, `virtual` / `override` / `super`, interfaces, libraries with `using ... for`, calling another contract, `try` / `catch`, `abi.encode` and `keccak256`.

## How to check it
Run `forge build` and `forge test -vvv` in this folder.

## Proof it works
Foundry 1.7.1, Solidity 0.8.39; forced build succeeded; 14 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
- Constructor sets the owner, fee and constants
- Enrolling stores the struct, emits the event and keeps the fee
- Enroll checks: wrong fee, empty name, enrolling twice, class full at 100
- Scores update the average and the grade; score checks (owner only, max 100, one score per subject, enrolled only)
- The fixed-size grade counter stays correct, checked with `assert`
- The `pure` grade function's boundaries
- `receive` counts donations; `fallback` catches unknown calls
- Owner withdraws all ETH; others can't
- The overridden `transferOwnership` blocks the zero address
- `keccak256(abi.encode(...))` record id
- `try` / `catch` reader handles a reverting call
- Fuzz test: the library average matches plain maths

## Project layout
- `src/StudentRegistry.sol` - `GradeMath` library, `IGradebook` interface, `Owned` abstract contract, `StudentRegistry`, and `GradeReader`.
- `test/StudentRegistry.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
How the main Solidity features fit together in a real contract, and where each data location (`storage`, `memory`, `calldata`) is used.
