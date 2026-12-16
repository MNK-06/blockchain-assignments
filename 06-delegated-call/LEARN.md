# Learn: Delegatecall

`delegatecall` executes another contract's instructions using the caller's storage. It keeps the original caller and contract address. This enables proxy contracts, but makes layout mistakes dangerous.

## Contract walk-through
1. `NumberLogic.number` is stored in slot zero. `setNumber` writes that slot.
2. `NumberHost.number` is also in slot zero. Its constructor records the logic address as an immutable (stored in bytecode, not a regular storage slot).
3. `NumberHost.setThroughDelegatecall` runs the logic code against the host's storage, so the host's number changes.
4. `BrokenLayoutHost.admin` and `tag` are packed into slot zero. Its logic address is immutable.
5. `BrokenLayoutHost.setThroughDelegatecall` calls the same logic, which writes a full uint256 into slot zero, replacing the admin and tag.

## Test ideas
- `testDelegatecallUsesHostStorage` proves the compatible host changes while the logic contract's own storage stays zero.
- `testWrongLayoutCorruptsAdmin` proves a wrong layout corrupts both packed fields in the caller.

## Questions and answers
- **What context stays with delegatecall?** The caller's storage, address, and original `msg.sender`.
- **Why use it?** Proxies can keep an address and storage while using replaceable implementation code.
- **What is the key danger?** A slot mismatch can overwrite ownership, balances, or other important state.
- **Why are logic addresses immutable here?** The example fixes the target when deploying the host so the demonstration cannot change it later.

## Common traps
- Keep implementation and proxy storage order and types compatible.
- Avoid constructors for state that must exist in proxy storage; initialize that state through the proxy instead.
- Treat delegatecall targets as trusted code: they can write every slot in the caller.
- The storage corruption in the second test is intentional and demonstrates a vulnerability.
