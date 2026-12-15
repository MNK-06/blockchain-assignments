# 01 - Foundry Setup

## What this is
Foundry is a toolkit for writing, testing and deploying Solidity smart contracts.
This folder is a working Foundry project created with `forge init`.

## How to check it
1. Install Foundry (https://getfoundry.sh).
2. Open a terminal in this folder and run:
   - `forge build`
   - `forge test -vvv`

## Proof it works
- Foundry version: 1.10.0, Solidity compiler 0.8.39
- `forge build` finished with "Compiler run successful"
- `forge test` result: 2 tests passed, 0 failed
- Full output saved in `proof.txt`

## Project layout
- `src/Counter.sol` - the sample contract
- `test/Counter.t.sol` - its tests
- `script/Counter.s.sol` - deploy script
- `foundry.toml` - project settings

## What I learned
- How to install Foundry and create a project
- How to compile a contract with `forge build`
- How to run tests with `forge test` and read the pass/fail result