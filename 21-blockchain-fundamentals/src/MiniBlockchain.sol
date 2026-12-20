// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title MiniBlockchain
/// @notice A tiny "blockchain inside a smart contract" to show the basic ideas:
///         1. HASHING     - every block gets a fingerprint (keccak256). Change one letter, the fingerprint changes.
///         2. CHAINING    - each block stores the hash of the block before it, so blocks are linked.
///         3. MERKLE ROOT - all transactions in a block are squeezed into one hash (a Merkle tree root).
///         4. PROOF OF WORK - a block is only accepted if its hash starts with enough zero bits.
///                         Finding the right `nonce` takes many tries; checking it takes one.
///         5. TAMPER CHECK - re-computing hashes shows at once if any old block was changed.
/// @dev This is a teaching model. Ethereum itself now uses proof of stake, not proof of work.
contract MiniBlockchain {
    struct Block {
        uint256 index; // position in the chain (genesis = 0)
        uint256 timestamp; // when it was added
        string[] transactions; // the data in the block
        bytes32 merkleRoot; // one hash that stands for all transactions
        bytes32 prevHash; // hash of the previous block (the "chain")
        uint256 nonce; // the number the miner searched for
        bytes32 hash; // this block's own fingerprint
        address miner; // who added it
    }

    /// @notice How many leading zero bits a block hash must have. 8 bits = about 1 in 256 tries.
    uint8 public immutable difficulty;
    Block[] private _chain;

    error InvalidDifficulty();
    error NoTransactions();
    error NotEnoughWork(bytes32 hash);
    error NonceNotFound();

    event BlockAdded(uint256 indexed index, bytes32 indexed hash, bytes32 prevHash, uint256 nonce, address miner);

    /// @notice Creates the chain and its first block, the "genesis" block.
    /// @param _difficulty leading zero bits needed for every new block (max 32, to keep tests fast)
    constructor(uint8 _difficulty) {
        if (_difficulty > 32) revert InvalidDifficulty();
        difficulty = _difficulty;

        string[] memory genesisTxs = new string[](1);
        genesisTxs[0] = "genesis";
        bytes32 root = merkleRoot(genesisTxs);
        // The genesis block has no parent, so prevHash is zero. It does not need proof of work.
        bytes32 hash = calculateHash(0, bytes32(0), root, 0);
        _push(0, genesisTxs, root, bytes32(0), 0, hash);
    }

    // =========================================================================
    // Adding blocks
    // =========================================================================

    /// @notice Add a block. The caller must bring a nonce that makes the hash meet the difficulty.
    /// @dev Use `findNonce` (a free read call) to search for the nonce first, the way a miner would.
    function mineBlock(string[] calldata transactions, uint256 nonce) external returns (bytes32 hash) {
        if (transactions.length == 0) revert NoTransactions();
        Block storage last = _chain[_chain.length - 1];
        uint256 index = last.index + 1;
        bytes32 root = merkleRoot(transactions);
        hash = calculateHash(index, last.hash, root, nonce);
        if (!meetsDifficulty(hash)) revert NotEnoughWork(hash);
        _push(index, transactions, root, last.hash, nonce, hash);
    }

    /// @notice Search nonces from `start` until one works. This is the "work" in proof of work.
    function findNonce(string[] calldata transactions, uint256 start, uint256 maxTries)
        external
        view
        returns (uint256 nonce)
    {
        Block storage last = _chain[_chain.length - 1];
        bytes32 root = merkleRoot(transactions);
        for (nonce = start; nonce < start + maxTries; ++nonce) {
            if (meetsDifficulty(calculateHash(last.index + 1, last.hash, root, nonce))) return nonce;
        }
        revert NonceNotFound();
    }

    // =========================================================================
    // Core building blocks (pure functions: same input always gives same output)
    // =========================================================================

    /// @notice A block's fingerprint: keccak256 of everything that matters in the block.
    function calculateHash(uint256 index, bytes32 prevHash, bytes32 root, uint256 nonce) public pure returns (bytes32) {
        return keccak256(abi.encode(index, prevHash, root, nonce));
    }

    /// @notice True if the hash has at least `difficulty` zero bits at the front.
    function meetsDifficulty(bytes32 hash) public view returns (bool) {
        if (difficulty == 0) return true;
        return uint256(hash) >> (256 - difficulty) == 0;
    }

    /// @notice Build a Merkle root from a list of transactions.
    /// @dev Leaves are keccak256(tx). Each pair is hashed in sorted order (same rule as OpenZeppelin's
    ///      MerkleProof), so a proof does not need to say left or right. An odd node moves up unchanged.
    function merkleRoot(string[] memory transactions) public pure returns (bytes32) {
        uint256 n = transactions.length;
        if (n == 0) return bytes32(0);
        bytes32[] memory level = new bytes32[](n);
        for (uint256 i; i < n; ++i) {
            level[i] = keccak256(bytes(transactions[i]));
        }
        while (n > 1) {
            uint256 next = (n + 1) / 2;
            for (uint256 i; i < next; ++i) {
                uint256 left = 2 * i;
                level[i] = left + 1 < n ? hashPair(level[left], level[left + 1]) : level[left];
            }
            n = next;
        }
        return level[0];
    }

    /// @notice Check that one transaction is inside a block, using only a short list of hashes (the proof).
    function verifyTransaction(string calldata transaction, bytes32[] calldata proof, bytes32 root)
        external
        pure
        returns (bool)
    {
        bytes32 computed = keccak256(bytes(transaction));
        for (uint256 i; i < proof.length; ++i) {
            computed = hashPair(computed, proof[i]);
        }
        return computed == root;
    }

    function hashPair(bytes32 a, bytes32 b) public pure returns (bytes32) {
        return a < b ? keccak256(abi.encodePacked(a, b)) : keccak256(abi.encodePacked(b, a));
    }

    // =========================================================================
    // Checking the whole chain
    // =========================================================================

    /// @notice Check the chain stored in this contract.
    function isChainValid() external view returns (bool) {
        return validate(getChain());
    }

    /// @notice Check any copy of a chain. Tests change a copy to show that tampering is caught.
    function validate(Block[] memory chain) public view returns (bool) {
        for (uint256 i; i < chain.length; ++i) {
            Block memory b = chain[i];
            // 1. The stored Merkle root must match the transactions.
            if (b.merkleRoot != merkleRoot(b.transactions)) return false;
            // 2. The stored hash must match the block's contents.
            if (b.hash != calculateHash(b.index, b.prevHash, b.merkleRoot, b.nonce)) return false;
            if (i == 0) {
                if (b.prevHash != bytes32(0)) return false;
            } else {
                // 3. The block must point to the real previous block.
                if (b.prevHash != chain[i - 1].hash) return false;
                // 4. The block must carry enough proof of work.
                if (!meetsDifficulty(b.hash)) return false;
            }
        }
        return true;
    }

    // =========================================================================
    // Reading
    // =========================================================================

    function length() external view returns (uint256) {
        return _chain.length;
    }

    function getBlock(uint256 index) external view returns (Block memory) {
        return _chain[index];
    }

    function latestBlock() external view returns (Block memory) {
        return _chain[_chain.length - 1];
    }

    function getChain() public view returns (Block[] memory) {
        return _chain;
    }

    function _push(
        uint256 index,
        string[] memory transactions,
        bytes32 root,
        bytes32 prevHash,
        uint256 nonce,
        bytes32 hash
    ) private {
        Block storage b = _chain.push();
        b.index = index;
        b.timestamp = block.timestamp;
        for (uint256 i; i < transactions.length; ++i) {
            b.transactions.push(transactions[i]);
        }
        b.merkleRoot = root;
        b.prevHash = prevHash;
        b.nonce = nonce;
        b.hash = hash;
        b.miner = msg.sender;
        emit BlockAdded(index, hash, prevHash, nonce, msg.sender);
    }
}
