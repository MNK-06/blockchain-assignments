# Learn: MultiSig Wallet

A multisig wallet needs approval from several owners before it can act. This wallet has three fixed owners and needs two confirmations for each transaction.

## Contract functions in order
1. `Transaction` stores the recipient, Ether amount, call data, executed flag, and confirmation count.
2. Owner arrays and mappings track the three owners and each transaction's approvals.
3. The constructor checks for three distinct, nonzero owners.
4. `onlyOwner` restricts wallet operations.
5. `receive` lets the wallet hold Ether.
6. `submit` adds a recipient, amount, and call data as a pending transaction.
7. `confirm` records one owner's approval once.
8. `revoke` removes that owner's approval before execution.
9. `execute` requires two approvals, marks the transaction executed, and calls the recipient. A failed call reverts the state update.
10. `transactionCount` reports the number of transactions.
11. `getTransaction` returns stored details and status.
12. `_get` rejects invalid transaction IDs.

## Test ideas
- `testTwoOwnersExecuteCall`: two owners confirm and the wallet calls a target.
- `testNeedsTwoConfirmations`: one approval is insufficient.
- `testOwnerCanRevokeConfirmation`: revocation reduces the count.
- `testDuplicateConfirmationReverts`: an owner cannot count twice.
- `testNonOwnerCannotSubmit`: an outsider has no wallet authority.
- `testRejectedExecutionRevertsAndStaysUnexecuted`: failed execution does not mark the transaction complete.

The tests use forge-std `Test` for assertions and `vm.prank` / `vm.expectRevert`.

## Questions and answers
- **How many approvals are needed?** Two of the three fixed owners.
- **Can the submitter execute alone?** No, two owners must confirm.
- **Can an owner change a vote?** Yes, they can revoke before execution.
- **What is call data?** Encoded function information sent to a contract recipient.

## Common mistakes and security traps
- Prevent duplicate confirmations and enforce the threshold.
- Validate owner addresses and transaction IDs.
- Mark a transaction executed before the external call to block repeats; a revert restores the mark if execution fails.
- Owners must verify destination and call data because the wallet can call arbitrary contracts.
- This wallet has no owner replacement, expiry, or pause mechanism.
