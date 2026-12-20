# Learn: Blockchain Fundamentals

## The big ideas in plain words
- **Blockchain** - a list of blocks. Each block holds transactions and the hash of the block before it.
- **Decentralised** - thousands of computers (nodes) keep their own copy. No single company controls it.
- **Hash** - a fixed-size fingerprint of any data. Ethereum uses keccak256. Same input always gives the same hash, a tiny change gives a totally different hash, and you can't work backwards from the hash.
- **Consensus** - how nodes agree on the next block. Bitcoin uses **proof of work** (miners burn computing power to find a hash). Ethereum switched to **proof of stake** in 2022 (validators lock ETH and lose some if they cheat).
- **Immutability** - changing an old block changes its hash, which breaks the link from the next block. The cheater would have to redo every later block faster than everyone else.
- **Accounts** - Ethereum has normal accounts (controlled by a private key) and contract accounts (controlled by code).
- **Signatures** - a private key signs a transaction; anyone can check it with the public address (see assignment 07, EIP-191).
- **Gas** - the fee for running code and storing data on Ethereum. It stops endless loops and spam.
- **Merkle tree** - a tree of hashes. The top hash (root) stands for every transaction, and a short proof shows one transaction is included without sending them all.

## Contract parts in order
1. `Block` struct: index, timestamp, transactions, merkleRoot, prevHash, nonce, hash, miner.
2. `difficulty` (immutable): how many leading zero bits a hash needs.
3. Constructor: builds the **genesis** block (index 0, prevHash = 0, no work needed).
4. `mineBlock(transactions, nonce)`: builds the block hash and accepts it only if it meets the difficulty.
5. `findNonce`: tries nonces one by one. This is the "work". It's a free `view` call, like a miner working off-chain.
6. `calculateHash`: `keccak256(abi.encode(index, prevHash, merkleRoot, nonce))`.
7. `meetsDifficulty`: shifts the hash right so only the first `difficulty` bits remain, then checks they are zero.
8. `merkleRoot`: hashes each transaction, then hashes pairs level by level until one hash is left.
9. `verifyTransaction`: rebuilds the root from one transaction and its proof.
10. `validate(chain)`: for each block checks the Merkle root, the hash, the link to the previous block, and the proof of work.

## Test ideas
- Mine two blocks and check the links.
- Change a transaction in a **copy** of the chain and see `validate` return false.
- Change a block **and** fix its hash: the next block's `prevHash` still doesn't match.
- Build a Merkle proof by hand for a 3-transaction block.

## Questions and answers
- **Why does difficulty 8 need about 256 tries?** Each bit is 0 half the time, so 8 zero bits happen about 1 time in 2^8 = 256.
- **Why include the previous hash in the new hash?** That's what links the blocks. Change block 1 and block 2's link breaks.
- **Why sort the pair before hashing in the Merkle tree?** Then a proof doesn't need to say left or right. OpenZeppelin's `MerkleProof` uses the same rule.
- **Is this how Ethereum really works?** The ideas are the same, but Ethereum uses proof of stake, more complex trees (Merkle Patricia tries) and real networking between nodes.

## Limits of this model
- It runs inside one contract, so there is only one copy of the chain and no real network.
- Difficulty is fixed (real chains adjust it).
- Timestamps come from Ethereum's own blocks.
