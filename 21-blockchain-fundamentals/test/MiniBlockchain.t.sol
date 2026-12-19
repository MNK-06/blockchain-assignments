// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MiniBlockchain} from "../src/MiniBlockchain.sol";

contract MiniBlockchainTest is Test {
    MiniBlockchain private chain;
    uint8 private constant DIFFICULTY = 8; // about 1 in 256 hashes is good enough
    address private constant MINER = address(0x3141);

    function setUp() public {
        chain = new MiniBlockchain(DIFFICULTY);
    }

    function _txs(string memory a, string memory b) private pure returns (string[] memory list) {
        list = new string[](2);
        list[0] = a;
        list[1] = b;
    }

    /// Helper: search for a nonce (the "work") and add the block.
    function _mine(string[] memory txs) private returns (bytes32 hash) {
        uint256 nonce = chain.findNonce(txs, 0, 100_000);
        vm.prank(MINER);
        hash = chain.mineBlock(txs, nonce);
    }

    function testGenesisBlock() public view {
        assertEq(chain.length(), 1);
        MiniBlockchain.Block memory g = chain.getBlock(0);
        assertEq(g.index, 0);
        assertEq(g.prevHash, bytes32(0));
        assertEq(g.transactions[0], "genesis");
        assertEq(g.hash, chain.calculateHash(0, bytes32(0), g.merkleRoot, 0));
        assertTrue(chain.isChainValid());
    }

    function testMinedBlockLinksToPrevious() public {
        bytes32 genesisHash = chain.getBlock(0).hash;
        bytes32 h1 = _mine(_txs("Alice pays Bob 5", "Bob pays Carol 2"));
        bytes32 h2 = _mine(_txs("Carol pays Dan 1", "Dan pays Eve 1"));
        assertEq(chain.length(), 3);
        assertEq(chain.getBlock(1).prevHash, genesisHash);
        assertEq(chain.getBlock(2).prevHash, h1);
        assertEq(chain.latestBlock().hash, h2);
        assertEq(chain.getBlock(1).miner, MINER);
        assertTrue(chain.isChainValid());
    }

    function testProofOfWorkHashHasLeadingZeros() public {
        bytes32 h = _mine(_txs("a", "b"));
        // The first byte (8 bits) of the hash must be zero.
        assertEq(uint256(h) >> (256 - DIFFICULTY), 0);
        assertEq(uint8(h[0]), 0);
    }

    function testWrongNonceIsRejected() public {
        string[] memory txs = _txs("a", "b");
        uint256 good = chain.findNonce(txs, 0, 100_000);
        // Find a nonce that does NOT work (most do not).
        uint256 bad = good + 1;
        while (chain.meetsDifficulty(chain.calculateHash(1, chain.getBlock(0).hash, chain.merkleRoot(txs), bad))) {
            ++bad;
        }
        vm.expectRevert(); // NotEnoughWork(hash)
        chain.mineBlock(txs, bad);
        assertEq(chain.length(), 1);
    }

    function testEmptyBlockRejected() public {
        string[] memory none = new string[](0);
        vm.expectRevert(MiniBlockchain.NoTransactions.selector);
        chain.mineBlock(none, 0);
    }

    function testTamperedTransactionIsDetected() public {
        _mine(_txs("Alice pays Bob 5", "Bob pays Carol 2"));
        _mine(_txs("Carol pays Dan 1", "Dan pays Eve 1"));
        MiniBlockchain.Block[] memory copy = chain.getChain();
        assertTrue(chain.validate(copy));
        copy[1].transactions[0] = "Alice pays Bob 500"; // change one old transaction
        assertFalse(chain.validate(copy));
    }

    function testRehashingOneBlockBreaksTheNextLink() public {
        _mine(_txs("Alice pays Bob 5", "Bob pays Carol 2"));
        _mine(_txs("Carol pays Dan 1", "Dan pays Eve 1"));
        MiniBlockchain.Block[] memory copy = chain.getChain();
        // A cheater changes block 1 AND fixes its Merkle root and hash...
        copy[1].transactions[0] = "Alice pays Bob 500";
        copy[1].merkleRoot = chain.merkleRoot(copy[1].transactions);
        copy[1].hash = chain.calculateHash(copy[1].index, copy[1].prevHash, copy[1].merkleRoot, copy[1].nonce);
        // ...but block 2 still points at the OLD hash, so the chain is still broken.
        assertFalse(chain.validate(copy));
    }

    function testMerkleRootBasics() public view {
        string[] memory one = new string[](1);
        one[0] = "only";
        assertEq(chain.merkleRoot(one), keccak256(bytes("only")));

        bytes32 a = keccak256(bytes("a"));
        bytes32 b = keccak256(bytes("b"));
        assertEq(chain.merkleRoot(_txs("a", "b")), chain.hashPair(a, b));
        // Sorted pairs: the order of two items does not change their pair hash.
        assertEq(chain.hashPair(a, b), chain.hashPair(b, a));
        assertEq(chain.merkleRoot(new string[](0)), bytes32(0));
    }

    function testMerkleProofForThreeTransactions() public view {
        string[] memory txs = new string[](3);
        txs[0] = "t0";
        txs[1] = "t1";
        txs[2] = "t2";
        bytes32 root = chain.merkleRoot(txs);
        bytes32 l0 = keccak256(bytes("t0"));
        bytes32 l1 = keccak256(bytes("t1"));
        bytes32 l2 = keccak256(bytes("t2"));

        bytes32[] memory proof0 = new bytes32[](2);
        proof0[0] = l1;
        proof0[1] = l2; // t2 had no partner, so it moved up a level unchanged
        assertTrue(chain.verifyTransaction("t0", proof0, root));

        bytes32[] memory proof2 = new bytes32[](1);
        proof2[0] = chain.hashPair(l0, l1);
        assertTrue(chain.verifyTransaction("t2", proof2, root));

        assertFalse(chain.verifyTransaction("t9", proof2, root)); // not in the block
    }

    function testDifficultyZeroAcceptsAnyNonce() public {
        MiniBlockchain easy = new MiniBlockchain(0);
        easy.mineBlock(_txs("x", "y"), 12345);
        assertEq(easy.length(), 2);
        assertTrue(easy.isChainValid());
    }

    function testDifficultyAboveLimitRejected() public {
        vm.expectRevert(MiniBlockchain.InvalidDifficulty.selector);
        new MiniBlockchain(33);
    }

    function testFuzzTinyChangeGivesDifferentHash(string memory a, string memory b) public view {
        vm.assume(keccak256(bytes(a)) != keccak256(bytes(b)));
        bytes32 prev = chain.getBlock(0).hash;
        string[] memory one = new string[](1);
        string[] memory two = new string[](1);
        one[0] = a;
        two[0] = b;
        bytes32 h1 = chain.calculateHash(1, prev, chain.merkleRoot(one), 7);
        bytes32 h2 = chain.calculateHash(1, prev, chain.merkleRoot(two), 7);
        assertTrue(h1 != h2);
    }
}
