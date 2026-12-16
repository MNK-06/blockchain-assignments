# Learn: EIP-3009

EIP-3009 lets a holder sign permission for a token transfer so another account can submit it. EIP-712 signs the structured fields, while a nonce and time window limit reuse.

## Contract functions in order
1. Type hashes define the signature domain and transfer fields.
2. Token metadata, supply, balances, and authorization state store token and nonce data.
3. The constructor creates initial tokens for the deployer.
4. `transfer` moves tokens from the caller.
5. `domainSeparator` binds signatures to the token name, version, chain ID, and contract.
6. `transferWithAuthorization` checks time and nonce, hashes the signed fields, recovers the sender, marks the nonce used, checks balance, and transfers tokens.

## Test ideas
- `testValidAuthorizationTransfers`: a valid test signature transfers the authorized amount.
- `testAuthorizationCannotReplay`: a signer nonce cannot be used twice.
- `testAuthorizationMustBeWithinTimeWindow`: future and expired authorizations fail.
- `testInvalidSignatureReverts`: invalid signature values are rejected.

The tests inherit forge-std `Test` and use `vm.sign`, `vm.addr`, `vm.warp`, and `vm.expectRevert`.

## Questions and answers
- **Who submits the transfer?** Any relayer; the holder supplies a signature.
- **What is the nonce for?** It makes each authorization single-use.
- **Why include time bounds?** They limit when the relayer may use the permission.
- **What does the signature cover?** Sender, recipient, amount, bounds, nonce, and domain.

## Common mistakes and security traps
- Mark the nonce used before external interactions; a later revert rolls back the mark.
- Include chain ID and verifying contract to block cross-domain replay.
- Match the EIP-3009 time-bound inequalities exactly.
- Raw `ecrecover` needs malleability checks in production; use a vetted signature library.
- This teaching token omits the full ERC-20 allowance interface.
