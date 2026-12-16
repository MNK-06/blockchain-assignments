# 13 - UUPS Proxy Upgrade

## What this is
This Foundry project uses OpenZeppelin `UUPSUpgradeable` and `ERC1967Proxy`. V1 and V2 share the same storage layout. The proxy keeps the stored value while its implementation changes.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 3 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
A V1-to-V2 upgrade activates V2 while preserving the old value and owner. Separate tests reject an unauthorized upgrade and a direct upgrade call to the implementation.

## Project layout
- `src/Counter.sol` - V1/V2 implementations built with OpenZeppelin upgradeable contracts.
- `test/UUPSProxy.t.sol` - tests using forge-std `Test` and OpenZeppelin `ERC1967Proxy`.
- `lib/openzeppelin-contracts-upgradeable/`, `lib/openzeppelin-contracts/`, and `lib/forge-std/` - installed libraries.
- `remappings.txt` - imports for all three libraries.
- `proof.txt` and `LEARN.md` - real output and study notes.

## What I learned
The proxy stores state while delegatecalling implementation code. UUPS puts upgrade authorization in the implementation, and OpenZeppelin checks the new implementation's compatibility.
