# 04 - Wrapped Ethereum (WETH)

## What this is
`WETH` is an Ether-backed token built on OpenZeppelin `ERC20`. Depositing Ether mints the same number of WETH units; withdrawing burns WETH and returns the matching Ether.

## How to check it
Run `forge build` and `forge test -vvv` from this folder.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39. Forced build succeeded; 4 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
One-to-one deposits, direct Ether receipt, withdrawal and token burning, and rejection of withdrawal above the caller's token balance.

## Project layout
- `src/WETH.sol` - WETH behavior layered on OpenZeppelin `ERC20`.
- `test/WETH.t.sol` - tests using forge-std `Test` and `vm`.
- `lib/openzeppelin-contracts/` - installed OpenZeppelin Contracts.
- `lib/forge-std/` - installed Foundry test library.
- `remappings.txt` - aliases for the installed libraries.
- `proof.txt` - real Forge output.
- `LEARN.md` - study notes.

## What I learned
The contract mints one token unit for each wei deposited and burns tokens before returning Ether. OpenZeppelin handles the standard token accounting.
