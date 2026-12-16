# Learn: Wrapped Ether

Wrapped Ether (WETH) is a token representation of Ether. Tokens make Ether usable by applications that expect an ERC-20 style balance and transfer interface. Each WETH unit in this example is backed by one wei of Ether.

## Contract functions in order
1. Public name, symbol, decimals, supply, balances, and allowances expose token information. A mapping is a key-value lookup.
2. `deposit` credits the caller with exactly `msg.value` token units and records the Ether in the contract.
3. `receive` runs when plain Ether is sent to the contract; it routes that payment through `deposit`.
4. `withdraw` checks the caller's token balance, burns the requested units, then sends the matching Ether. If the send fails, the whole transaction reverts and restores state.
5. `transfer` moves tokens from the caller.
6. `approve` sets an amount another address may spend.
7. `transferFrom` spends an allowance for another wallet and reduces finite allowances.
8. `_transfer` checks the recipient and sender balance before moving tokens and emitting a log event.

## Test ideas
- `testDepositMintsOneForOne` checks minted tokens equal the Ether received.
- `testReceiveAlsoWrapsEther` checks the plain-Ether path.
- `testWithdrawReturnsEtherAndBurns` checks Ether returns and supply falls.
- `testWithdrawRejectsMoreThanBalance` checks an invalid withdrawal fails.

## Questions and answers
- **Why wrap Ether?** Many applications use a standard token interface; Ether itself has no ERC-20 balance function.
- **What backs WETH here?** Ether held by this contract.
- **What if the Ether send fails?** The transaction reverts, including the earlier token burn.
- **Why update state before sending?** It follows checks-effects-interactions and reduces reentrancy risk.

## Common traps
- Minting a different amount than the Ether deposited breaks backing.
- Sending Ether before updating balances can allow reentrant calls.
- A failed Ether send must revert, or tokens could be burned without paying Ether.
- This teaching contract does not include pause controls, permit signatures, or rescue functions.
