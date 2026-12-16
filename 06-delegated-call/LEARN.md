# Learn: Delegatecall

`delegatecall` executes another contract's instructions using the caller's storage. It preserves the caller's address and original sender. This is used by proxy contracts, but layout mistakes are dangerous.

## Contract walk-through
1. `NumberLogic.number` is stored in slot zero. `setNumber` writes it.
2. `NumberHost.number` also occupies slot zero, so delegated logic updates the host's number.
3. `NumberHost.setThroughDelegatecall` invokes that logic against host storage.
4. `BrokenLayoutHost.admin` and `tag` are packed into slot zero. The same logic writes a full integer to that slot and corrupts both values.
5. `BrokenLayoutHost.setThroughDelegatecall` demonstrates the mismatch.

## Test ideas
- `testDelegatecallUsesHostStorage` proves the compatible host changes while the logic contract's storage remains unchanged.
- `testWrongLayoutCorruptsAdmin` proves the wrong layout corrupts the admin and packed tag.

The tests inherit forge-std `Test` for assertions.

## Questions and answers
- **What context stays with delegatecall?** The caller's storage, address, and original sender.
- **Why use it?** Proxies keep an address and storage while running implementation code.
- **What is the key danger?** A slot mismatch can overwrite ownership or balances.
- **Why is the layout test intentionally broken?** It demonstrates how a slot collision damages caller state.

## Common mistakes and security traps
- Keep implementation and proxy storage order and types compatible.
- Constructors do not initialize proxy storage; initialize state through the proxy.
- A delegatecall target can write every storage slot in the caller.
- The broken layout in this project is for demonstration and must not be copied into a real contract.
