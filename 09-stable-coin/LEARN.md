# Learn: Stable Coin

A stablecoin aims to keep its market value near a reference value, often one US dollar. This assignment chooses a simple token model to study supply and access control. It does not guarantee a stable price.

## Contract functions in order
1. Token name, symbol, decimals, owner, supply, balances, and allowances describe the token state.
2. The constructor makes the deployer the initial owner.
3. `onlyOwner` restricts administrative functions.
4. `transferOwnership` changes the owner to a nonzero address.
5. `mint` lets only the owner create tokens for a nonzero address.
6. `burn` lets each holder destroy tokens from their own balance.
7. `transfer`, `approve`, and `transferFrom` implement token movement and spending permission.
8. `_transfer` checks the destination and sender balance before moving tokens.

## Test ideas
- `testOwnerMints`: owner minting increases a recipient balance and total supply.
- `testNonOwnerCannotMint`: an ordinary account cannot mint.
- `testHolderBurnsOwnTokens`: burning reduces both balance and supply.
- `testBurnAboveBalanceReverts`: burning more than owned fails.
- `testOwnershipCanTransfer`: a new owner receives mint authority.

The tests inherit forge-std `Test`, which supplies assertions and `vm` cheatcodes.

## Questions and answers
- **What model did you choose?** Owner-controlled minting and holder-controlled burning.
- **Does it hold a dollar peg?** No; it has no collateral, redemption path, or price control.
- **Why restrict minting?** Unrestricted creation could inflate supply without authorization.
- **Who can burn?** A holder can burn their own tokens.

## Common mistakes and security traps
- A name or symbol does not keep a stable price.
- The owner has powerful mint authority.
- A real stablecoin needs clear collateral, redemption, and solvency rules.
- This educational token does not implement production governance.
