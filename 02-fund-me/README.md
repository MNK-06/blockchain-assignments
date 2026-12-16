# 02 - Fund Me

## What this is
A contract where people can send ETH, but only if the ETH is worth at least $5.
The ETH price comes from a Chainlink price feed. Only the owner (the address
that deployed the contract) can withdraw the money.

## How to check it
1. Install Foundry (https://getfoundry.sh).
2. In this folder run:
   - `forge build`
   - `forge test -vvv`

## Proof it works
- Foundry 1.10.0, Solidity 0.8.39
- `forge test` result: 7 tests passed, 0 failed
- The tests use a mock price feed that always says 1 ETH = $2000, so the
  tests run on a local chain without internet
- Full output saved in `proof.txt`

## What the tests check
- The minimum is $5
- The deployer is the owner
- The price conversion is correct
- Funding below $5 is rejected
- Funding is recorded (funder and amount)
- Only the owner can withdraw
- Withdraw sends the ETH to the owner and resets the records

## Project layout
- `src/FundMe.sol` - the contract (fund, withdraw, receive, fallback)
- `test/FundMe.t.sol` - the tests and the mock price feed
- `remappings.txt` - shortcut so `@chainlink/contracts/` finds the Chainlink code in `lib/`

## What I learned
- How a contract gets the ETH price from a Chainlink price feed
- How `msg.value`, `payable` and `receive`/`fallback` work
- How an `onlyOwner` modifier and custom errors protect a function
- How to test a contract with a mock, `vm.prank` and `vm.expectRevert`