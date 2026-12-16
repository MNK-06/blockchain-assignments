# 10 - EIP-712 Typed Data

## What this is
EIP-712 hashes structured data with a domain separator. The domain binds a signature to an app name, version, chain ID, and verifying contract.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 3 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
Typed signature recovery, chain ID separation, and message-content binding.

## Project layout
- `src/TypedMail.sol` - typed data hashing and signer recovery.
- `test/TypedMail.t.sol` - tests using forge-std `Test` and `vm.sign`.
- `lib/forge-std/` and `remappings.txt` - installed test library and mapping.
- `proof.txt` and `LEARN.md` - run output and study notes.

## What I learned
A typed signature includes both the domain and message fields. Changing either changes the signed digest.
