# 13 - UUPS Proxy Upgrade

## What this is
A UUPS proxy stores its implementation address in the EIP-1967 slot and delegates calls to that implementation. The implementation controls upgrade authorization. This folder contains a small educational implementation of that pattern, with V1 and V2 counters.

## Dependency limitation
OpenZeppelin could not be installed because this environment has no network access, and no OpenZeppelin UUPS files are present in the repository. `src/UUPSProxy.sol` is a hand-written learning implementation, not OpenZeppelin's `UUPSUpgradeable` or `ERC1967Proxy`. Use the OpenZeppelin version for a teacher requirement that names those exact libraries.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 3 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Upgrade from V1 to V2, retention of owner and value, rejection of an unauthorized upgrade, and rejection of upgrade calls made directly to an implementation.

## Project layout
- `src/UUPSProxy.sol` - minimal EIP-1967 proxy, UUPS base, and V1/V2 counters.
- `test/UUPSProxy.t.sol` - upgrade and access-control tests.
- `foundry.toml`, `proof.txt`, `LEARN.md` - settings, output, and notes.

## What I learned
The proxy keeps state while delegatecalling implementation code. A UUPS implementation checks that upgrades happen through the proxy and validates the new implementation's expected storage slot.
