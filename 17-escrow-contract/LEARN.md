# Learn: Escrow Contract

"Escrow" means a trusted middle place that holds money until a deal is done. Here the middle place is a smart contract, so nobody (not even the arbiter) can take the money for themself. The contract only lets it go to the buyer or the seller.

## Contract parts in order
1. `State` enum: `None`, `Funded`, `Disputed`, `Released`, `Refunded`. Every deal is in exactly one state.
2. `Deal` struct: buyer, seller, arbiter, amount, state.
3. `_deals` mapping and `dealCount`: many deals in one contract, ids start at 0.
4. Custom errors (`NotBuyer`, `WrongState`, ...) explain exactly why a call failed and cost less gas than text messages.
5. `createDeal(seller, arbiter)` is `payable`. The buyer sends the ETH in the same call. It checks the three people are real and different.
6. `confirmDelivery(id)` - buyer only, state must be `Funded`. Pays the seller.
7. `refundBuyer(id)` - seller only, state must be `Funded`. Returns the ETH to the buyer.
8. `raiseDispute(id)` - buyer or seller, state must be `Funded`. Moves the deal to `Disputed`.
9. `resolveDispute(id, payToSeller)` - arbiter only, state must be `Disputed`.
10. `_release` / `_refund` set the final state **first**, then call `_send`, which uses `call` and reverts if the payment fails.

## The state machine
```
createDeal ──> Funded ──confirmDelivery──> Released
                 │  └────refundBuyer─────> Refunded
                 └─raiseDispute─> Disputed ──resolveDispute(true)──> Released
                                       └─────resolveDispute(false)─> Refunded
```

## Test ideas
- Happy path: create, confirm, seller balance goes up by the price.
- Every role check: buyer-only, seller-only, arbiter-only, buyer-or-seller.
- Every state check: you can't confirm twice, can't confirm while disputed, arbiter can't act early.
- `ReentrantSeller`: its `receive` tries `refundBuyer` again. The state is already `Released`, so it fails.
- `RejectingSeller`: its `receive` reverts, so `confirmDelivery` reverts and the deal stays `Funded`.
- Fuzz: two deals with random amounts stay separate.

## Questions and answers
- **Can the arbiter steal the money?** No. The arbiter can only choose buyer or seller.
- **Why do we need a dispute state?** So one side can't rush to finish the deal once there's a disagreement.
- **Why `call` and not `transfer`?** `transfer` only forwards 2300 gas, which can break for smart-contract wallets. `call` is the current recommendation, as long as you protect against re-entrancy.
- **What is re-entrancy?** When the receiver of ETH calls back into your contract before your function finished. If the state wasn't updated yet, it could be paid twice.

## Common mistakes and security traps
- Sending ETH before changing the state (opens re-entrancy).
- Forgetting to check who is calling (anyone could release the money).
- Forgetting to check the state (a deal could be paid twice).
- If the seller is a contract that always rejects ETH, the buyer can't confirm. A real system might use a "pull" payment (the seller withdraws) to avoid this. Assignment 19 uses that pattern.
- This version has no deadline. A real escrow often lets the buyer get a refund if the seller does nothing for a long time.
