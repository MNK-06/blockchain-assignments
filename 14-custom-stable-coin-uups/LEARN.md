# Learn: Custom Stable Coin UUPS

This project combines an upgradeable token with an OpenZeppelin UUPS proxy. The proxy keeps state while implementation code can change. The chosen token model has owner minting and holder burning; it does not guarantee a market price.

## Contract functions in order
1. `StableCoinV1` uses OpenZeppelin `Initializable`, `ERC20Upgradeable`, `OwnableUpgradeable`, and `UUPSUpgradeable`.
2. The constructor disables initialization on the implementation contract.
3. `initializeStableCoin` runs once through the proxy, sets token metadata and owner, and mints the initial supply to the caller.
4. `mint` lets only the owner create tokens.
5. `burn` lets a holder destroy their own tokens.
6. `version` returns 1 in V1.
7. `_authorizeUpgrade` restricts OpenZeppelin's UUPS upgrade function to the owner.
8. `StableCoinV2` overrides `version` to return 2 and adds no storage.
9. OpenZeppelin `ERC1967Proxy` stores the implementation address and delegates calls to it.
10. Inherited OpenZeppelin ERC-20 functions provide `transfer`, `approve`, `transferFrom`, balances, and supply accounting.

## Test ideas
- `testInitialSupplyAndOwnerMint`: initialization creates the supply and owner mint works.
- `testHolderCanBurn`: the holder's balance and total supply decrease.
- `testNonOwnerCannotMint`: minting is restricted.
- `testUpgradePreservesTokenData`: V2 is active and owner, balance, and supply remain.

The tests inherit forge-std `Test` and use its assertions and `vm` cheatcodes.

## Questions and answers
- **Where are balances kept during an upgrade?** In the proxy's storage.
- **Who can mint?** The proxy owner.
- **Who can burn?** Any holder can burn their own tokens.
- **Does this token enforce a dollar price?** No; it has no collateral or peg system.

## Common mistakes and security traps
- Keep inherited storage layout compatible between versions.
- Initialize through the proxy exactly once.
- Protect `_authorizeUpgrade`; otherwise an attacker could replace token logic.
- The owner has powerful mint authority.
- Follow OpenZeppelin upgrade safety checks before production use.
