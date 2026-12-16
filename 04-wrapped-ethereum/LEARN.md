# Learn: Wrapped Ethereum

WETH is a token representation of Ether. It lets applications use Ether through a standard token balance and transfer interface. This version uses OpenZeppelin's ERC-20 implementation for token accounting.

## Contract functions in order
1. The import brings in OpenZeppelin `ERC20`, which provides balances, transfers, approvals, and supply accounting.
2. The constructor sets the token name and symbol.
3. `deposit` mints token units equal to the Ether sent with the call.
4. `receive` runs when plain Ether is sent and routes it through `deposit`.
5. `withdraw` burns the caller's tokens, then sends the same Ether amount. If the send fails, the transaction reverts and restores the token burn.

## Test ideas
- `testDepositMintsOneForOne`: minted tokens equal the Ether deposited.
- `testReceiveAlsoWrapsEther`: plain Ether uses the receive path and mints tokens.
- `testWithdrawReturnsEtherAndBurns`: Ether is returned and tokens are burned.
- `testWithdrawRejectsMoreThanBalance`: OpenZeppelin rejects burning above the caller's balance.

## Questions and answers
- **Why wrap Ether?** Some applications accept tokens through a standard ERC-20 interface.
- **What backs WETH here?** Ether held by the WETH contract.
- **What if the Ether send fails?** The call reverts, including the earlier token burn.
- **Why burn before sending?** It follows checks-effects-interactions and helps reduce reentrancy risk.

## Common mistakes and security traps
- Mint exactly the amount deposited so token supply stays backed.
- Update token state before sending Ether.
- Revert if the Ether transfer fails, or a holder could lose tokens without receiving Ether.
- This teaching contract does not add pause controls or other extensions.
