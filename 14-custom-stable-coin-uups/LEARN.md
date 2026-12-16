# Learn: Custom Stable Coin UUPS

This project combines a stablecoin-style token with a UUPS proxy pattern. The token logic is replaceable while the proxy keeps balances and supply. The chosen token model has admin minting and holder burning; it does not enforce a market price.

The local proxy code is a handwritten learning version copied from assignment 13 because OpenZeppelin could not be downloaded. It is not audited OpenZeppelin code.

## Contract walk-through
1. The inherited UUPS base provides the proxy owner and upgrade checks.
2. `name`, `symbol`, and `decimals` describe the token.
3. `totalSupply`, `balanceOf`, and `allowance` track token amounts and spending permission.
4. `initializeStableCoin` sets the owner once, creates an initial supply, and assigns it to the initializer caller.
5. `mint` lets only the proxy owner create tokens for a nonzero address.
6. `burn` lets a holder destroy their own tokens.
7. `transfer` sends tokens from the caller.
8. `approve` gives a spender a token limit.
9. `transferFrom` moves tokens for a holder using and reducing that limit.
10. `_transfer` validates recipient and balance before updating accounts.
11. `version` returns 1 in V1. V2 overrides it to return 2; no new state is added.
12. The inherited `upgradeToAndCall` authorizes an implementation upgrade through the proxy.

## Test ideas
- `testInitialSupplyAndOwnerMint`: initialization and privileged minting work.
- `testHolderCanBurn`: holder balance and total supply fall together.
- `testNonOwnerCannotMint`: only the configured owner can mint.
- `testUpgradePreservesTokenData`: new logic is active while supply, balance, and owner stay intact.

## Questions and answers
- **Where are balances stored after an upgrade?** In the proxy's storage.
- **Who can mint?** The proxy owner.
- **Who can burn?** Each holder can burn their own tokens.
- **Does it guarantee a dollar price?** No, it has no collateral or peg enforcement.

## Common traps
- Keep inherited storage order stable between versions.
- Initialize through the proxy exactly once; implementation constructors do not initialize proxy storage.
- Owner mint authority is powerful and needs careful key management in a real system.
- This handmade proxy is for learning, not production use; the exact OpenZeppelin requirement remains unfinished.
