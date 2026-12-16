# Learn: MultiSig Wallet

A multisig wallet needs signatures or approvals from several owners before it can act. This wallet has three fixed owners and needs two confirmations for each submitted transaction.

## Contract functions in order
1. `Transaction` stores recipient, Ether value, call data, execution state, and confirmation count.
2. `owners`, `isOwner`, `_transactions`, and `confirmed` store the three owners and transaction approvals.
3. The constructor checks three distinct nonzero owners.
4. `onlyOwner` restricts wallet management.
5. `receive` allows the wallet to hold Ether.
6. `submit` adds a recipient, value, and call data as a new pending transaction.
7. `confirm` records one owner's approval once.
8. `revoke` removes that owner's earlier approval before execution.
9. `execute` requires two approvals, marks the transaction executed, and calls the recipient. A failed call reverts the state change too.
10. `transactionCount` reports how many transactions exist.
11. `getTransaction` returns the stored details and status.
12. `_get` rejects an invalid transaction ID.

## Test ideas
- `testTwoOwnersExecuteCall`: two owners authorize and the wallet calls the target.
- `testNeedsTwoConfirmations`: one approval is insufficient.
- `testOwnerCanRevokeConfirmation`: revoking reduces the approval count.
- `testDuplicateConfirmationReverts`: one owner cannot count twice.
- `testNonOwnerCannotSubmit`: an outsider has no wallet authority.
- `testRejectedExecutionRevertsAndStaysUnexecuted`: a failed target call does not mark the transaction complete.

## Questions and answers
- **How many approvals are needed?** Two of the three fixed owners.
- **Can the submitter execute immediately?** No, two owner confirmations are required.
- **Can an owner change their vote?** They can revoke it before execution.
- **What is call data?** Encoded function information sent to the transaction recipient.

## Common traps
- Prevent duplicate confirmations and enforce the threshold.
- Validate owner addresses and transaction IDs.
- Mark execution before the external call to block reentrant repeats; a failed call reverts that mark.
- Wallet calls can transfer assets and call arbitrary code, so owners must verify the recipient and call data.
- This small wallet has no owner replacement, transaction expiry, or emergency pause.
