# 21 - Blockchain Fundamentals

## What this is
A tiny blockchain built inside a smart contract, to show how a blockchain works under the hood:
1. **Hashing** - each block gets a keccak256 fingerprint. Change one letter and the fingerprint changes completely.
2. **Chaining** - each block stores the previous block's hash, so the blocks are linked.
3. **Merkle root** - all transactions in a block are combined into one hash, and a short proof shows one transaction is inside.
4. **Proof of work** - a block is accepted only if its hash starts with enough zero bits. Finding the nonce takes many tries; checking it takes one.
5. **Tamper detection** - `validate` recomputes every hash and link, so changing any old block is caught.

`LEARN.md` also has short notes on the bigger ideas: decentralisation, nodes, consensus, accounts, gas and signatures.

## How to check it
Run `forge build` and `forge test -vvv` in this folder.

## Proof it works
Foundry 1.7.1, Solidity 0.8.39; forced build succeeded; 12 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
- The genesis block is correct and the chain starts valid
- Mined blocks link to the previous block's hash
- A mined hash really has 8 leading zero bits
- A wrong nonce and an empty block are rejected
- Changing an old transaction is detected
- Changing a block and recomputing its hash still breaks the link to the next block
- Merkle roots for 0, 1 and 2 items, and Merkle proofs for a 3-item block
- Difficulty 0 accepts any nonce; difficulty above 32 is rejected
- Fuzz test: two different inputs always give different block hashes

## Project layout
- `src/MiniBlockchain.sol` - blocks, hashing, Merkle tree, proof of work, chain validation.
- `test/MiniBlockchain.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A blockchain is hard to change because every block's hash depends on the one before it. Changing an old block means redoing the work for that block and every block after it.
