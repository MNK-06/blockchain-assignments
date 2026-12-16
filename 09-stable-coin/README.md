# 09 - Stable Coin

## What this is
**Model chosen:** this educational stablecoin uses centralized owner-controlled minting and lets each holder burn their own tokens. It has no collateral, oracle, or on-chain peg enforcement, so it is not a production dollar-backed stablecoin.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 5 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Owner minting, rejection of unauthorized minting, holder burning, rejection of burning above balance, and ownership transfer.

## Project layout
- `src/StableCoin.sol` - token and admin-controlled mint model.
- `test/StableCoin.t.sol` - local behavior and failure tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, run output, and notes.

## What I learned
Mint authority changes supply, while burning removes tokens. The word “stablecoin” alone does not create a peg; a real design needs a mechanism and backing model.
