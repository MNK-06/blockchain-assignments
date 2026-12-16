# 09 - Stable Coin

## What this is
**Model chosen:** centralized owner-controlled minting and holder-controlled burning. This educational token has no collateral, oracle, or on-chain dollar peg enforcement.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 5 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Owner minting, rejection of unauthorized minting, holder burning, rejection of burning above balance, and ownership transfer.

## Project layout
- `src/StableCoin.sol` - token and access control.
- `test/StableCoin.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - installed test library and import mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
Minting increases supply; burning removes tokens. A token contract does not create a price peg by itself.
