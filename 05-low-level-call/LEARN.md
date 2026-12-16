# Learn: Low-Level Calls

A low-level call invokes another address using raw bytes. It is useful for generic interactions and proxies, but Solidity does less safety checking than a typed contract call. Return data is a byte array that often needs decoding.

## Contract functions in order
1. `callTarget` sends arbitrary encoded data to a target. It returns whether the EVM call succeeded and the raw return bytes.
2. `staticCallTarget` performs a read-only call; the EVM rejects state changes during it.
3. `sendEther` sends the attached Ether using `call` and returns the success flag and any returned bytes. A false flag means the send failed; this demo exposes the result so the caller can decide.
4. `CallTarget.setValue` changes a number; it gives the tests a state-changing target.
5. `CallTarget.fail` always reverts to demonstrate how a failed low-level call is reported.
6. `RejectEther.receive` rejects incoming Ether to demonstrate failed payment handling.

## Test ideas
- `testCallChangesTargetState`: `call` reaches a state-changing function.
- `testStaticcallReadsWithoutChangingState`: return bytes can be decoded after a read-only call.
- `testCallTargetFailureReturnsFalseAndRevertData`: a target revert returns false and data.
- `testEtherCallTransfersValue`: a payable recipient gets the sent Ether.
- `testEtherCallReportsRejectedPayment`: a rejecting recipient makes the low-level send return false.

## Questions and answers
- **What does the success boolean mean?** Whether that EVM call completed without reverting.
- **What is the return data?** Raw bytes returned by the target, including revert data on failure.
- **How does `staticcall` differ?** It forbids state changes during the target execution.
- **Why is an unchecked low-level call risky?** The call can fail while the caller continues as if it succeeded.

## Common traps
- Always inspect the success flag and decode or bubble up return data as appropriate.
- Verify target addresses and function selectors when accepting arbitrary call data.
- Sending Ether to arbitrary user-controlled addresses can be risky; this sample is intentionally unrestricted to demonstrate the primitive.
- Reentrancy can occur when control is handed to another contract.
