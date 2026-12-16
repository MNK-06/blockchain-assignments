# 07 - EIP-191 Signed Message

## What this is
EIP-191 defines a prefix for signing an Ethereum message. This example hashes a message with the personal-sign prefix and recovers the signing address.

## How to check it
Run `forge build` and `forge test -vvv` here.

## Proof it works
Foundry 1.10.0, Solidity 0.8.39; forced build succeeded; 2 passed, 0 failed, 0 skipped. Full output is in `proof.txt`.

## What the tests check
A local `vm.sign` signature recovers the expected test address, and changing the message does not recover that signer.

## Project layout
- `src/MessageSigner.sol` - EIP-191 hash and recovery.
- `test/MessageSigner.t.sol` - tests using forge-std `Test`.
- `lib/forge-std/` and `remappings.txt` - test library and mapping.
- `proof.txt` - real Forge output.
- `LEARN.md` - study notes.

## What I learned
The signature must use the same prefixed digest that recovery checks. A signature is only valid for its original message.
