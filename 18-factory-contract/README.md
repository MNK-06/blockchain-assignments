# 18 - Factory Contract

## What this is
A **factory** is a contract that deploys other contracts. `StorageFactory` makes new `SimpleStorage` contracts in two ways:
- `create()` uses normal CREATE (`new SimpleStorage(...)`). The new address depends on the factory's nonce.
- `create2(salt)` uses CREATE2 (`new SimpleStorage{salt: salt}(...)`). The new address can be worked out **before** deploying with `predictAddress(salt, owner)`.

The factory keeps a list of every child, remembers who owns each one, and lets owners store and read numbers through the factory (`sfStore`, `sfGet`).

## How to check it
Run `forge build` and `forge test -vvv` in this folder.

## Proof it works
Foundry 1.7.1, Solidity 0.8.39; forced build succeeded; 12 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
- `create` deploys a real child owned by the caller and records it
- Each child has its own separate storage
- The CREATE address matches the factory's nonce (`vm.computeCreateAddress`)
- The CREATE2 address matches `predictAddress` and forge-std's `vm.computeCreate2Address`
- A different owner gives a different CREATE2 address; the same salt twice reverts
- Only a child's owner can store through the factory or directly in the child
- A bad index reverts; `childrenOf` lists only that owner's children
- The child's people list (struct array + mapping) works
- Fuzz test: for any salt and owner, the prediction is always right

## Project layout
- `src/SimpleStorage.sol` - the child contract (favourite number, list of people).
- `src/StorageFactory.sol` - the factory (CREATE, CREATE2, address prediction, child list).
- `test/StorageFactory.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A contract can deploy contracts. CREATE gives an address from (deployer, nonce); CREATE2 gives an address from (deployer, salt, code), so it can be known in advance.
