# Learn: CCIP Message Passing

Chainlink CCIP is a service for cross-chain messages and token transfers. A sender submits a structured message to a source router and pays a fee. A destination router later delivers it to an authenticated receiver.

This folder uses a small local test simulator because `chainlink-local` was unavailable offline. It is a teaching harness, not Chainlink's official local simulator.

## Contract walk-through
1. `Client` defines simplified EVM message data: receiver, bytes data, token list, fee token, and destination message information.
2. `IRouterClient` exposes fee quote and send functions.
3. `CCIPReceiver` stores the trusted router and rejects direct calls from any other address.
4. `CCIPMessenger` stores a chain selector and latest sent/received message details.
5. `sendMessage` builds a text message, asks the router for the fee, requires enough Ether, sends it, and saves the message ID.
6. `_ccipReceive` decodes the source sender and stores the received text and source selector.
7. `LocalRouterSimulator.getFee` returns a fixed local fee.
8. `ccipSend` records a message for later test delivery and returns its deterministic ID.
9. `deliver` creates a destination message and calls the receiver to simulate router delivery.

## Test ideas
- `testQuoteSendAndDeliverMessage`: source pays, simulator queues, and destination records the text/source.
- `testInsufficientFeeReverts`: a payment below the quote fails.
- `testOnlyRouterCanDeliver`: a direct outsider cannot call the receiver callback.

## Questions and answers
- **What is a chain selector?** A numeric identifier for a supported destination chain.
- **Why quote a fee?** Routers charge for processing and delivering cross-chain messages.
- **Why authenticate the router?** Otherwise anyone could forge a destination message.
- **Is this the official Chainlink local simulator?** No; it is a simplified local test harness because the package was unavailable.

## Common traps
- Validate the router and, in a real app, the expected source chain and sender too.
- Do not assume source transaction success means destination execution already happened.
- Include fee handling and reject underpayment.
- Use official Chainlink message types and local simulator when available; the local shapes here are intentionally minimal.
