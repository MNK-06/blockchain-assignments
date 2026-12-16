# 15 - Chainlink CCIP Message Passing

## What this is
This project demonstrates fee-quoted cross-chain style message sending and destination delivery. The app builds a CCIP-shaped message, pays the router fee, and a receiver records text and source information.

## Dependency limitation
The required `chainlink-local` package is not installed in the repo, and network access is blocked. This project defines minimal CCIP-shaped data types and uses an in-project offline router simulator in its tests. It does **not** use Chainlink's `CCIPLocalSimulator` and should be updated if the actual package is required for grading.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 3 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Fee quote and send, later delivery to a receiver, source message details, insufficient-fee rejection, and router-only receive access.

## Project layout
- `src/CCIPMessenger.sol` - minimal message types, router interface, receiver, and app.
- `test/CCIPMessenger.t.sol` - offline router simulator and tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
Cross-chain messaging involves building a message, paying the source router fee, and processing a separate destination delivery. The receiver must authenticate its router.
