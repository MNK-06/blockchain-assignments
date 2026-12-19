# 17 - Escrow Contract

## What this is
An escrow holds money for two people who don't fully trust each other. A buyer locks ETH in the contract for a seller. The money only moves when:
- the buyer confirms the goods arrived (the seller gets paid), or
- the seller cancels (the buyer gets a refund), or
- either side raises a dispute and a neutral **arbiter** decides who gets the money.

One `Escrow` contract can hold many deals at once. Each deal has its own id.

## How to check it
Run `forge build` and `forge test -vvv` in this folder.

## Proof it works
Foundry 1.7.1, Solidity 0.8.39; forced build succeeded; 17 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
- A new deal stores buyer, seller, arbiter and amount, and the contract holds the ETH
- Zero-value deals and bad parties (zero address, buyer = seller, arbiter = seller) are rejected
- Buyer confirmation pays the seller; only the buyer can confirm
- Seller refund returns the ETH to the buyer; the buyer cannot refund themself
- A finished deal can't be paid twice
- Disputes: the arbiter can pay the seller or refund the buyer; only the arbiter can decide
- During a dispute the buyer and seller can't settle on their own
- Outsiders can't raise disputes; the arbiter can't act without a dispute
- A seller contract that tries to re-enter (call back in to get paid twice) gets nothing extra
- If the payment fails, nothing changes and the money stays safe
- Fuzz test: paying one deal never touches another deal's money

## Project layout
- `src/Escrow.sol` - the escrow contract (create, confirm, refund, dispute, resolve).
- `test/Escrow.t.sol` - tests using forge-std `Test`, plus a re-entering seller and a seller that rejects ETH.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
An escrow is a small state machine: each deal moves from Funded to Released or Refunded, maybe through Disputed. Changing the state before sending ETH ("checks, effects, interactions") stops re-entrancy attacks.
