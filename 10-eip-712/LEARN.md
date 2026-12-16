# Learn: EIP-712

EIP-712 is a format for signing structured data such as a message with named fields. Its domain separator identifies the app, version, network, and contract. This makes signatures easier to understand and harder to reuse in another context.

## Contract functions in order
1. Type hashes describe the exact domain and `Mail` field types. Name and version hashes are constants.
2. `domainSeparator` hashes the domain type and values, including current chain ID and this contract address.
3. `hashMail` hashes the type and fields. Dynamic strings are hashed first as required by EIP-712.
4. `digestMail` combines the domain and struct hash with the `0x1901` prefix.
5. `recoverMail` computes the same digest and asks `ecrecover` for the signer.

## Test ideas
- `testTypedSignatureRecoversSigner`: a signature for the typed Mail digest recovers the key's address.
- `testDomainBindsChainId`: changing chain ID changes the digest.
- `testSignatureBindsMessageContents`: changed contents do not recover the original signer.

## Questions and answers
- **Why is a domain used?** To tie a signature to its app, version, chain, and contract.
- **Why hash the string contents first?** EIP-712 encodes dynamic fields by hashing their contents.
- **What does `0x1901` do?** It marks the digest as EIP-712 typed data.
- **How is EIP-712 different from personal sign?** It encodes typed fields and a domain instead of signing one unstructured message.

## Common traps
- A mismatch in type string, field order, field types, domain values, or chain ID changes the digest.
- Include the verifying contract in the domain to prevent cross-contract replay.
- Raw `ecrecover` has signature malleability concerns; production code should validate signatures with a vetted library.
- A changed message must never reuse a previous signature as if it were valid.
