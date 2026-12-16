# Learn: ERC-20 Token

An ERC-20 is a shared set of rules for fungible tokens. Fungible means each unit is interchangeable with another unit of the same token. OpenZeppelin Contracts is a library: reusable, reviewed code that provides a standard token implementation.

## Contract walk-through
1. The import brings in OpenZeppelin's `ERC20` implementation.
2. `MyToken` inherits that implementation, so it gets standard supply, balance, transfer, approval, and delegated-transfer behavior.
3. The constructor sets the token name and ticker symbol through the parent constructor.
4. `_mint` creates the requested initial supply and credits it to the deploying address. This token has no later mint or burn function.

## Test ideas
- `testInitialSupplyBelongsToDeployer`: creation sets total supply and deployer balance.
- `testTransfer`: holder balances change by the transferred amount.
- `testTransferFromUsesAllowance`: an approved spender can transfer, and the allowance decreases.
- `testTransferRejectsZeroAddress`: OpenZeppelin rejects an unusable zero recipient.
- `testTransferRejectsInsufficientBalance`: a holder cannot spend more tokens than they own.
- `testTransferFromRejectsInsufficientAllowance`: a spender cannot transfer more than approved.

The tests inherit forge-std `Test`, which provides assertions and `vm` cheatcodes. A cheatcode is a local testing command that Foundry exposes to tests, such as changing the sender with `vm.prank`.

## Questions a teacher may ask

1. **What makes ERC-20 tokens fungible?** Each unit has the same value and rules as another unit of that token.
2. **What is an allowance?** Permission for a spender address to move up to a set amount for a holder.
3. **What does `_mint` do?** It creates token units, increases total supply, and credits a balance.
4. **Why use OpenZeppelin?** It provides a common implementation so the assignment does not need to reimplement token accounting.

## Common mistakes and security traps

- A direct allowance change can have transaction-ordering risks for integrations; a user can set it to zero before setting a new nonzero value.
- Never add a public mint function without deciding who is allowed to create new supply.
- `decimals` changes display conventions, not Solidity's integer arithmetic.
- Keep the library import remapping pointed at the installed package path.
