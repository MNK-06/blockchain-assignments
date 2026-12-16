# Learn: EIP-191

EIP-191 is an Ethereum message-signing format. The personal-sign form adds a fixed prefix and message length before hashing. This separates a message signature from a raw transaction signature.

## Contract functions in order
1. `toEthSignedMessageHash` prefixes a 32-byte hash with `\x19Ethereum Signed Message:\n32` and hashes the result.
2. `recover` passes that digest and the signature values `v`, `r`, and `s` to `ecrecover`, which returns a signer address or zero for invalid data.

## Test ideas
- `testRecoverPersonalSignAddress` signs the digest with a local Foundry test key and compares the recovered address.
- `testDifferentMessageDoesNotRecoverSigner` confirms changed message content does not match the original signer.

The tests inherit forge-std `Test`; `vm.sign` and `vm.addr` come from its cheatcode interface. The key is used only inside local tests.

## Questions and answers
- **What does EIP-191 add?** A prefix that distinguishes a signed message from a transaction.
- **What does `ecrecover` do?** It returns the address for a valid ECDSA signature and digest.
- **What are `v`, `r`, and `s`?** Signature values used for recovery.
- **Is the test key real?** No. It is a fixed local-only test key.

## Common mistakes and security traps
- Use the same prefix and digest construction for signing and recovery.
- Bind signatures to the intended message and relevant context.
- Raw `ecrecover` does not reject malleable signatures; production systems need careful validation or a vetted library.
- Treat a zero recovered address as invalid.
