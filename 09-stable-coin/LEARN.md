# Learn: Stable Coin

A stablecoin aims to keep its market value near a reference value, often one US dollar. This assignment chooses a very simple token issuance model to study minting and access control. It does not itself guarantee a stable price.

## Contract functions in order
1. Name, symbol, decimals, owner, supply, balances, and allowances define token data.
2. The constructor makes the deployer the initial owner.
3. `onlyOwner` restricts administrative operations.
4. `transferOwnership` hands mint authority to a nonzero new owner and emits an event.
5. `mint` lets only the owner create tokens for a nonzero address and increase supply.
6. `burn` lets a holder destroy their own tokens, decreasing balance and total supply.
7. `transfer` moves tokens from the caller.
8. `approve` sets a spender limit.
9. `transferFrom` uses a spender limit and decreases finite allowances.
10. `_transfer` checks destination and balance before updating balances.

## Test ideas
- `testOwnerMints`: privileged supply creation works.
- `testNonOwnerCannotMint`: an ordinary address cannot mint.
- `testHolderBurnsOwnTokens`: holder burn reduces balance and supply.
- `testBurnAboveBalanceReverts`: over-burning fails.
- `testOwnershipCanTransfer`: new owner receives mint authority.

## Questions and answers
- **What model did you choose?** Owner-controlled minting and holder-controlled burning.
- **Does this token keep a dollar peg?** No. It has no collateral, redemption mechanism, or price control.
- **Why restrict minting?** Unrestricted minting could inflate supply without authorization.
- **Who can burn?** Each token holder can burn their own balance.

## Common traps
- A token name or symbol does not guarantee a stable market value.
- The owner key has strong mint authority and must be protected in a real system.
- Unclear collateral and redemption rules can undermine confidence in a real stablecoin.
- The assignment contract is educational and does not implement production governance or solvency controls.
