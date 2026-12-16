# Learn: Low-Level Calls

A low-level call invokes another address using raw bytes. It is useful for generic interactions and proxies, but Solidity does less safety checking than a typed contract call. Return data is a byte array that may need decoding.

## Contract walk-through
1. `callTarget` sends encoded data to a target and returns the success flag and raw return bytes.
2. `staticCallTarget` performs a read-only call; the EVM rejects state changes during it.
3. `sendEther` sends the attached Ether using `call` and returns the status and data.
4. `CallTarget.setValue` gives tests a state-changing target.
5. `CallTarget.fail` reverts to demonstrate failure reporting.
6. `RejectEther.receive` rejects payments to test the low-level status result.

## Test ideas
- `testCallChangesTargetState`: `call` reaches a state-changing function.
- `testStaticcallReadsWithoutChangingState`: returned bytes can be decoded after a read-only call.
- `testCallTargetFailureReturnsFalseAndRevertData`: the target revert is visible in the result.
- `testEtherCallTransfersValue`: a payable recipient receives Ether.
- `testEtherCallReportsRejectedPayment`: a rejecting recipient makes the call return false.

The tests inherit forge-std `Test`, which supplies assertions and the `vm` cheatcodes used to set test balances.

## Questions and answers
- **What does the success flag mean?** Whether the EVM call completed without reverting.
- **What is return data?** Raw bytes returned by the target, including revert data on failure.
- **How does `staticcall` differ?** It forbids state changes during the target execution.
- **Why is an unchecked low-level call risky?** It can fail while the caller continues as if it succeeded.

## Common mistakes and security traps
- Inspect the success flag and decode or bubble up return data as appropriate.
- Verify target addresses and function selectors when accepting arbitrary call data.
- Sending Ether to arbitrary destinations can be risky; this example is intentionally unrestricted to demonstrate the primitive.
- Handing control to another contract can expose reentrancy risks.
