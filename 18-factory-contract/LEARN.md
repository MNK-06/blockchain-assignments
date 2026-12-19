# Learn: Factory Contract

The factory pattern means one contract creates many copies of another contract. Real examples: Uniswap's factory makes one pair contract per token pair; wallet apps make one smart wallet per user.

## Contract parts in order
### SimpleStorage (the child)
1. `Person` struct and `people` array, `nameToFavoriteNumber` mapping.
2. `owner` (immutable) - the person who asked the factory for this copy.
3. `factory` (immutable) - `msg.sender` in the constructor, which is the factory itself.
4. `store(number)` - only the owner, or the factory acting for the owner.
5. `retrieve`, `addPerson`, `peopleCount`.

### StorageFactory
1. `children` array - every child, oldest first.
2. `ownerOf` mapping and `_childrenOf` - who owns which child.
3. `create()` - `new SimpleStorage(msg.sender)`. Uses the CREATE opcode.
4. `create2(salt)` - `new SimpleStorage{salt: salt}(msg.sender)`. Uses the CREATE2 opcode.
5. `predictAddress(salt, owner)` - does the CREATE2 maths by hand.
6. `sfStore(index, number)` - checks the caller owns that child, then calls `child.store`.
7. `sfGet`, `childCount`, `childrenOf` - reading helpers.

## How the two addresses are made
- **CREATE:** `address = keccak256(rlp(deployer, nonce))[12:]`. A contract's nonce starts at 1 and goes up with each contract it creates, so you only know the address once you know the nonce.
- **CREATE2:** `address = keccak256(0xff ++ deployer ++ salt ++ keccak256(initCode))[12:]`. `initCode` is the contract's creation code plus its constructor arguments. Same inputs always give the same address, on any chain.

## Test ideas
- Compare our `predictAddress` with forge-std's `vm.computeCreate2Address`.
- Compare `create()` with `vm.computeCreateAddress(factory, 1)`.
- Deploy twice with the same salt: the second fails because the address already has code.
- Fuzz random salts and owners.

## Questions and answers
- **Why use a factory?** To deploy many similar contracts in a standard way and keep a list of them on chain.
- **Why does the owner go into the constructor?** Inside the child, `msg.sender` is the factory, not the user. Passing the user in keeps the real owner.
- **Why is CREATE2 useful?** You can give someone an address (for example to receive funds) before the contract exists, then deploy it later.
- **Why does a different owner change the CREATE2 address?** The owner is a constructor argument, so it is part of `initCode`.

## Common mistakes and security traps
- Trusting `msg.sender` inside the child: it is the factory. That's why the child keeps both `owner` and `factory`.
- Letting anyone call `sfStore`: the factory must check the caller owns that child.
- Reusing a CREATE2 salt: it reverts.
- Deploying full copies is expensive. For many copies, "minimal proxy clones" (EIP-1167, OpenZeppelin `Clones`) are much cheaper. That is a good next step after this assignment.
