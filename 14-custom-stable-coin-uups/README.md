# 14 - Custom Stable Coin UUPS

## What this is
An upgradeable ERC-20 stablecoin-style token built with OpenZeppelin `ERC20Upgradeable`, `UUPSUpgradeable`, `OwnableUpgradeable`, and `ERC1967Proxy`. **Model chosen:** owner-controlled minting and holder-controlled burning; there is no collateral or on-chain peg enforcement.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Initial supply and owner mint, holder burn, unauthorized mint rejection, and V1-to-V2 upgrade while retaining balances, supply, and owner.

## Project layout
- `src/UpgradeableStableCoin.sol` - V1/V2 based on OpenZeppelin upgradeable contracts.
- `test/UpgradeableStableCoin.t.sol` - tests using forge-std `Test` and OpenZeppelin `ERC1967Proxy`.
- `lib/openzeppelin-contracts-upgradeable/`, `lib/openzeppelin-contracts/`, and `lib/forge-std/` - installed libraries.
- `remappings.txt` - library import aliases.
- `proof.txt` and `LEARN.md` - real output and learning notes.

## What I learned
A proxy keeps token balances in its storage while OpenZeppelin UUPS changes the implementation. Compatible storage layout lets V2 retain the token data.
