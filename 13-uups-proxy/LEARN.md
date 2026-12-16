# Learn: UUPS Proxy

A proxy keeps an address and state while forwarding calls to implementation code. UUPS means the implementation contains the upgrade function. OpenZeppelin provides the standard proxy and upgrade contracts used here.

## Contract walk-through
1. `CounterBase` inherits OpenZeppelin `Initializable`, `OwnableUpgradeable`, and `UUPSUpgradeable`.
2. Its constructor calls `_disableInitializers` so the implementation itself cannot be initialized directly.
3. `initialize` runs once through the proxy, sets the owner, and writes the starting value into proxy storage.
4. `setValue` lets only the owner update the value.
5. `version` is abstract in the base, so each implementation supplies its own version number.
6. `_authorizeUpgrade` uses `onlyOwner`; OpenZeppelin calls it when an upgrade is requested.
7. `CounterV1.version` returns 1.
8. `CounterV2.version` returns 2 and keeps the same state layout.
9. OpenZeppelin `ERC1967Proxy` stores the implementation address in its reserved slot, runs initialization data through the proxy, and forwards later calls.
10. OpenZeppelin UUPS `upgradeToAndCall` checks proxy context, asks `_authorizeUpgrade`, verifies the new implementation, then updates the implementation slot.

## Test ideas
- `testUpgradeChangesCodeAndKeepsStorage`: after upgrading, V2 is active and the value and owner remain.
- `testOnlyOwnerCanUpgrade`: another account cannot upgrade.
- `testDirectImplementationCannotUpgrade`: calling the upgrade on V1 directly fails because it is not through the proxy.

The tests inherit forge-std `Test`, which provides `vm.prank`, `vm.expectRevert`, and assertions.

## Questions and answers
- **Where is the value stored?** In proxy storage.
- **What is the ERC-1967 slot?** A reserved storage location for the proxy implementation address.
- **Why use `onlyOwner` in `_authorizeUpgrade`?** To restrict implementation changes.
- **Why disable implementation initialization?** To prevent someone initializing the logic contract itself.

## Common mistakes and security traps
- Keep storage layout compatible between implementations.
- Initialize through the proxy exactly once.
- Always restrict `_authorizeUpgrade`.
- Test the actual proxy and data retention after an upgrade.
- Use OpenZeppelin's compatibility tooling and follow its upgrade safety guidance for real deployments.
