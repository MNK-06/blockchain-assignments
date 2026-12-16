# Learn: EIP-191

EIP-191 is an Ethereum message-signing format. The familiar personal-sign form adds a fixed text prefix and the message length before hashing. This makes a signed message different from a transaction payload.

## Contract functions in order
1. `toEthSignedMessageHash` prefixes a 32-byte hash with `\x19Ethereum Signed Message:\n32`, then hashes the result. The prefix is part of the signed data.
2. `recover` runs `ecrecover` on that digest and the signature pieces `v`, `r`, and `s`. It returns the address that produced the signature, or zero for invalid signature data.

## Test ideas
- `testRecoverPersonalSignAddress` signs the exact digest using Foundry's local test key and checks the recovered address.
- `testDifferentMessageDoesNotRecoverSigner` verifies that signature data cannot be reused for a different message.

## Questions and answers
- **What does EIP-191 add?** A prefix that separates signed messages from transactions.
- **What is `ecrecover`?** A Solidity precompile that returns the address for a valid ECDSA signature and hash.
- **What are `v`, `r`, and `s`?** The three signature values needed for ECDSA recovery.
- **Is the test key real?** No. `vm.sign` uses a fixed local-only key during tests.

## Common traps
- Recovering an unprefixed digest when the wallet signed a prefixed one gives the wrong result.
- Bind signatures to the intended message and any relevant contract or user context to prevent reuse.
- Raw `ecrecover` does not enforce low-s signature malleability rules; production systems should validate signatures carefully or use a vetted library.
- A recovered zero address is not a valid authenticated signer.
