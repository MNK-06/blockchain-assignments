# Learn: EIP-712

EIP-712 signs structured data with named fields. Its domain separator identifies the app, version, network, and contract so a signature is harder to reuse in a different context.

## Contract functions in order
1. Type hashes describe the domain and `Mail` field types. Name and version are fixed hashes.
2. `domainSeparator` hashes the domain type with name, version, current chain ID, and this contract address.
3. `hashMail` hashes the exact type and fields. Dynamic string contents are hashed first.
4. `digestMail` combines the domain hash and message hash with the `0x1901` prefix.
5. `recoverMail` computes the same digest and calls `ecrecover` with the signature values.

## Test ideas
- `testTypedSignatureRecoversSigner`: a test signature for the typed digest recovers the expected address.
- `testDomainBindsChainId`: a changed chain ID produces a different digest.
- `testSignatureBindsMessageContents`: changed message text does not recover the original signer.

The tests inherit forge-std `Test`; `vm.sign`, `vm.addr`, and `vm.chainId` come from its cheatcode interface.

## Questions and answers
- **Why use a domain?** It binds a signature to its app, version, chain, and contract.
- **Why hash dynamic strings first?** EIP-712 encodes dynamic fields by hashing their contents.
- **What does `0x1901` mark?** An EIP-712 typed data digest.
- **How is this different from personal sign?** EIP-712 includes typed fields and a domain.

## Common mistakes and security traps
- Type string spelling, order, and field types must match exactly.
- Include chain ID and verifying contract to prevent cross-context replay.
- Raw `ecrecover` has signature malleability concerns; use careful validation or a vetted library in production.
- Changed message fields must not reuse an old signature as valid.
