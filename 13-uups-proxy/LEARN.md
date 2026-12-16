# Learn: UUPS Proxy

A proxy keeps an address and storage while forwarding calls to implementation code. UUPS means the implementation contains the function that changes the proxy's implementation. EIP-1967 reserves a special storage slot for that address.

This folder uses a short handwritten teaching version because OpenZeppelin could not be installed offline. It is not a replacement for audited OpenZeppelin contracts.

## Contract walk-through
1. `ERC1967Proxy` stores the implementation address in the EIP-1967 slot.
2. Its constructor checks code exists and optionally delegatecalls initialization data.
3. `fallback` and `receive` forward calls and Ether to `_delegate`.
4. `_delegate` copies call data, delegates to the implementation, then returns or reverts with the implementation result.
5. `UUPSBase` stores owner in ordinary proxy storage and keeps its own implementation address as an immutable value in implementation code.
6. `onlyProxy` allows upgrade functions only when called through a proxy using this implementation.
7. `onlyOwner` protects administrative functions.
8. `initialize` sets the proxy owner once; `_initializeOwner` is the shared one-time setup helper.
9. `proxiableUUID` reports the EIP-1967 slot when called directly on implementation code.
10. `upgradeToAndCall` checks the caller, checks the new implementation's code and UUID, writes the new implementation slot, emits an event, and optionally delegates setup data.
11. `_implementation` reads the stored implementation address.
12. `CounterV1` and `CounterV2` store a value and return different versions to show changed logic.

## Test ideas
- `testUpgradeChangesCodeAndKeepsStorage`: the proxy reports V2 and retains value and owner.
- `testOnlyOwnerCanUpgrade`: an outsider cannot change the implementation.
- `testDirectImplementationCannotUpgrade`: an implementation cannot be upgraded outside a proxy.

## Questions and answers
- **Where is proxy state?** In the proxy's storage.
- **What is the EIP-1967 slot for?** It stores the implementation address outside ordinary application variables.
- **Why check `proxiableUUID`?** To ensure the new implementation expects the same implementation slot.
- **Why is this only a teaching version?** It is hand-written and lacks OpenZeppelin's complete review and safety checks.

## Common traps
- A storage-layout change can corrupt proxy state.
- An unsafe upgrade can permanently brick a proxy.
- Initialization must run through the proxy and only once.
- Protect upgrades with appropriate authorization.
- Do not deploy this hand-written teaching code for real funds; use a vetted implementation and independent review.
