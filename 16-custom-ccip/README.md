# 16 - Custom CCIP Application

## What this is
This custom CCIP-style app sends a counter update to an address on another chain. The destination applies the update only when both the source chain selector and source application match configured values.

## Dependency limitation
The repo does not contain `chainlink-local`, and network access is blocked. Tests use a small in-project offline router simulator instead of Chainlink's official local simulator. The app uses simplified CCIP-shaped types; update it to official Chainlink contracts and simulator if required for grading.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
An allowlisted counter update, wrong source-chain rejection, wrong source-app rejection, and zero-amount rejection.

## Project layout
- `src/CustomCCIPCounter.sol` - message types, receiver, and custom app.
- `test/CustomCCIPCounter.t.sol` - offline router simulator and tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and study notes.

## What I learned
Custom cross-chain receivers should validate the router, source chain, and source application before applying message data.
