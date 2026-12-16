# Learn: ERC-20 Token

An ERC-20 is a common set of rules for fungible tokens: every unit has the same value and wallets can use the same balance, transfer, and approval interface. It lets wallets and apps work with many tokens in a consistent way.

## Contract walk-through

1. `name`, `symbol`, and `decimals` describe the token. A decimal is a display convention; this example stores whole units directly.
2. `totalSupply` is the number of created tokens. `owner` remembers the deployer and cannot change.
3. `balanceOf` maps each wallet to its token amount. `allowance` records how much a spender may move for an owner.
4. The constructor sets the deployer as owner, creates the initial supply, credits it to that wallet, and emits `Transfer` from the zero address to mark creation.
5. `transfer` sends the caller's tokens and returns true when successful.
6. `approve` sets the caller's spending limit for a spender and emits `Approval`.
7. `transferFrom` spends an approved amount on behalf of another wallet. The maximum `uint256` allowance is treated as unlimited; other allowances decrease after use.
8. `_transfer` is an internal helper used by both transfer functions. It rejects a zero recipient and a sender without enough tokens, then updates both balances and emits `Transfer`.

## Test ideas

- `testInitialSupplyBelongsToDeployer`: creation makes supply and deployer balance match.
- `testTransfer`: balances move by exactly the requested amount.
- `testTransferFromUsesAllowance`: an approved spender can move tokens and the allowance falls by the amount used.
- `testTransferRejectsZeroAddress`: tokens cannot be sent to the unusable zero address.
- `testTransferRejectsInsufficientBalance`: a wallet cannot spend tokens it does not own.
- `testTransferFromRejectsInsufficientAllowance`: a spender cannot move more than approved.

## Questions a teacher may ask

1. **What makes an ERC-20 fungible?** Each unit is interchangeable with another unit of the same token.
2. **What is an allowance?** A limit that lets another address move tokens for the token owner.
3. **Why emit events?** Wallets and off-chain programs can track transfers and approvals from transaction logs.
4. **What does `decimals` do?** It tells interfaces how to display fractional units; it does not change Solidity integer arithmetic.

## Common mistakes and security traps

- Forgetting to check the sender balance or allowing arithmetic to wrap. Solidity 0.8 checks arithmetic, and this contract checks before subtraction.
- Forgetting to reduce an allowance after spending it.
- Approving a zero address or sending tokens to it, which can make tokens inaccessible.
- Changing a nonzero allowance directly can create a transaction-ordering risk for some integrations. Users can set it to zero before setting a new value.
- This teaching token has no mint or burn function after construction; its supply stays fixed.
