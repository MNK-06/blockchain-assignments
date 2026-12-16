# 04 - Wrapped Ethereum (WETH)

## What this is
WETH wraps Ether in a token: depositing Ether mints the same number of WETH units, and withdrawing burns WETH and returns Ether. This project also provides the usual balance, transfer, and approval functions.

## How to check it
From this folder run `forge build` and `forge test -vvv`.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39. Forced build succeeded; 4 tests passed, 0 failed, 0 skipped. See `proof.txt` for the command output.

## What the tests check
One-to-one deposit and backing, direct Ether receipt, withdrawal and token burning, and rejection of a withdrawal above the caller's balance.

## Project layout
- `src/WETH.sol` - Ether-backed token.
- `test/WETH.t.sol` - local behavior and failure tests.
- `foundry.toml` - Foundry settings.
- `proof.txt` - real Forge output.
- `LEARN.md` - concept and function study notes.

## What I learned
Deposits create a token claim on Ether held by a contract. Withdrawals follow checks-effects-interactions: update token state before sending Ether, then revert if the send fails.
