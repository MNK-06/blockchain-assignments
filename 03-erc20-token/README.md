# 03 - ERC-20 Token

## What this is
`MyToken` is a fixed-supply ERC-20 token built on OpenZeppelin's `ERC20` contract. The constructor creates the initial supply for the deployer. No further minting or burning is included.

## How to check it
From this folder run:

```sh
forge build
forge test -vvv
```

## Proof it works
- Foundry 1.10.0, Solidity 0.8.39.
- `forge build --force` completed successfully.
- `forge test -vvv`: 6 passed, 0 failed, 0 skipped.
- Full real output is saved in `proof.txt`.

## What the tests check
- The initial supply belongs to the deployer.
- Transfers update sender and recipient balances.
- An approved spender transfers tokens and the allowance decreases.
- Zero-address transfers, spending above the balance, and transfers without enough allowance revert.

## Project layout
- `src/MyToken.sol` - small extension of OpenZeppelin `ERC20`.
- `test/MyToken.t.sol` - tests using forge-std `Test` and `vm`.
- `lib/openzeppelin-contracts/` - installed OpenZeppelin Contracts package.
- `lib/forge-std/` - installed Foundry test library.
- `remappings.txt` - import aliases for the installed libraries.
- `proof.txt` - version, forced build, and test output.
- `LEARN.md` - concept notes and questions.

## What I learned
OpenZeppelin supplies a standard ERC-20 implementation. My contract only chooses the token name, symbol, and initial supply; the library handles balances, transfers, approvals, and allowance checks.
