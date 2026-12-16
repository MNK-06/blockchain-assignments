# 03 - ERC-20 Token

## What this is
`MyToken` is a small fixed-supply ERC-20 style token. It follows the standard balance, transfer, approval, and delegated transfer interface. The initial supply goes to the deployer; no later minting or burning is provided.

## How to check it
From this folder run:

```sh
forge build
forge test -vvv
```

## Proof it works
- Foundry 1.10.0 with Solidity 0.8.39.
- `forge build --force` completed successfully.
- `forge test -vvv`: 6 passed, 0 failed, 0 skipped.
- Full command output is saved in `proof.txt`.

## What the tests check
- The initial supply belongs to the deployer.
- Transfers update sender and recipient balances.
- An approved spender can transfer tokens and the allowance decreases.
- Transfers to the zero address, spending too much balance, and spending without allowance revert.

## Project layout
- `src/MyToken.sol` - token contract.
- `test/MyToken.t.sol` - local tests and minimal cheatcode interface.
- `foundry.toml` - Foundry project settings.
- `proof.txt` - output from the version, forced build, and test commands.
- `LEARN.md` - concept explanation, function walk-through, tests, and study questions.

## What I learned
- ERC-20 standardizes how wallets and apps read balances and move fungible tokens.
- Allowances let another address transfer a limited amount on a holder's behalf.
- Events make token creation, transfers, and approvals visible to off-chain tools.
