# 14 - Custom Stable Coin UUPS

## What this is
An upgradeable ERC-20 style stablecoin with owner-controlled minting and holder-controlled burning. It uses the educational UUPS proxy core from assignment 13. **Model chosen:** centralized admin minting and holder burning; no collateral or on-chain dollar peg is implemented.

## Dependency limitation
OpenZeppelin was unavailable offline, so this project uses a local copy of assignment 13's handwritten UUPS proxy code. This is not OpenZeppelin `UUPSUpgradeable` or `ERC1967Proxy`. Replace it with the requested OpenZeppelin libraries if those are required for grading.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Initial supply and admin mint, holder burn, unauthorized mint rejection, and V1-to-V2 upgrade while retaining owner, balances, and supply.

## Project layout
- `src/UpgradeableStableCoin.sol` - token V1/V2 logic.
- `src/UUPSProxy.sol` - local copy of assignment 13's proxy core for standalone builds.
- `test/UpgradeableStableCoin.t.sol` - token and upgrade tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and study notes.

## What I learned
Upgradeability moves state to the proxy. New code must preserve earlier storage layout; tests verify token data remains after the implementation changes.
