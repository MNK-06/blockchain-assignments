# Learn: EIP-3009

EIP-3009 is a token authorization format. A holder signs permission for a transfer, and another account can submit it. EIP-712 signs the structured fields, while a nonce and time window limit reuse.

## Contract functions in order
1. Type hashes define the EIP-712 domain and transfer authorization format.
2. Token name, symbol, supply, balances, authorization state, errors, and events define the token and nonce records.
3. The constructor creates the initial supply for the deployer.
4. `transfer` moves tokens from the caller.
5. `domainSeparator` binds the signature to name, version, chain ID, and this contract.
6. `transferWithAuthorization` checks the time window and nonce, hashes all signed fields, recovers the signer, marks the nonce used, checks balance, and transfers tokens.

## Test ideas
- `testValidAuthorizationTransfers`: a valid local signature can move the authorized amount.
- `testAuthorizationCannotReplay`: the same signer nonce cannot be used twice.
- `testAuthorizationMustBeWithinTimeWindow`: future and expired signatures fail.
- `testInvalidSignatureReverts`: bad signature components are rejected.

## Questions and answers
- **Who submits the transfer?** Any relayer can submit it; the holder signs it.
- **What is the nonce for?** It gives each authorization a unique single-use identifier.
- **Why include time bounds?** The holder can limit when a relayer may use the permission.
- **What does the signature cover?** Sender, recipient, amount, bounds, nonce, and EIP-712 domain.

## Common traps
- Mark a nonce used before making external interactions so replays cannot race; a later revert rolls back the nonce mark.
- Include chain and verifying contract in the domain to block cross-chain and cross-token replay.
- Check the exact time-bound inequalities expected by the standard.
- Raw `ecrecover` needs malleability checks in production; prefer a vetted signature library.
- This small example intentionally omits the full ERC-20 allowance interface.
