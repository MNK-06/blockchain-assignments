# Blockchain Assignments Summary

| # | Assignment | What it teaches | Tests passed | Unfinished or uncertain |
|---|---|---|---:|---|
| 01 | Foundry Setup | Creating a Foundry project, compiling, and running tests | 2 | None reported; existing project. |
| 02 | Fund Me | Price feeds, payable functions, ownership, and withdrawals | 7 | None reported; existing project. |
| 03 | ERC-20 Token | Fungible token balances, transfers, approvals, and allowances | 6 | Fixed-supply teaching token; no OpenZeppelin dependency. |
| 04 | Wrapped Ethereum (WETH) | Ether-backed tokens, deposits, withdrawals, and safe call ordering | 4 | Minimal WETH implementation; no external library. |
| 05 | Low-Level Call | `call`, `staticcall`, return data, and failure flags | 5 | Intentionally exposes arbitrary targets and payment recipients for demonstration. |
| 06 | Delegated Call | Delegatecall storage context and layout collisions | 2 | Includes an intentionally broken layout test case. |
| 07 | EIP-191 | Ethereum personal-sign prefix and signer recovery | 2 | Uses raw `ecrecover`; notes explain signature malleability. |
| 08 | ERC-721 NFT | Unique token ownership, approvals, and safe transfers | 6 | Minimal implementation; does not include metadata extensions. |
| 09 | Stable Coin | Admin minting, holder burning, and supply access control | 5 | Model is explicitly centralized minting and holder burning; no collateral or peg enforcement. |
| 10 | EIP-712 | Typed data hashes, domain separators, and signature recovery | 3 | Uses raw `ecrecover`; notes explain signature malleability. |
| 11 | MultiSig Wallet | 2-of-3 submit, confirm, revoke, and execute workflow | 6 | Older `multisig-demo` was outside the authorized workspace and was not read. |
| 12 | EIP-3009 | Signed transfers, time bounds, and replay-resistant nonces | 4 | Minimal token omits the full ERC-20 allowance interface; uses raw `ecrecover`. |
| 13 | UUPS Proxy | EIP-1967 implementation slots, UUPS authorization, and upgrades | 3 | **Uses a handwritten teaching proxy, not the requested OpenZeppelin contracts.** Network access was unavailable and no OpenZeppelin files were found locally. |
| 14 | Custom Stable Coin UUPS | Upgradeable token storage, mint/burn rules, and upgrade state retention | 4 | **Uses a copy of assignment 13's handwritten proxy, not OpenZeppelin.** No collateral or peg enforcement. |
| 15 | Chainlink CCIP | Fee-quoted message sending and authenticated receiver callbacks | 3 | **Uses a local in-project simulator, not `chainlink-local`.** The required package was absent and network access was unavailable. |
| 16 | Custom CCIP | Custom payloads plus source-chain and source-app allowlisting | 4 | **Uses a local in-project simulator, not `chainlink-local`.** The required package was absent and network access was unavailable. |

Test counts for 01 and 02 come from their existing proof files. Counts for 03–16 come from the captured Forge proof outputs in each folder. All assignments 03–16 compiled and passed their recorded test suites with Foundry 1.10.0 and Solidity 0.8.39.

## Study order (easiest to hardest)

1. 03 ERC-20 Token
2. 04 Wrapped Ethereum
3. 09 Stable Coin
4. 05 Low-Level Call
5. 07 EIP-191
6. 08 ERC-721 NFT
7. 06 Delegated Call
8. 10 EIP-712
9. 12 EIP-3009
10. 11 MultiSig Wallet
11. 13 UUPS Proxy
12. 14 Custom Stable Coin UUPS
13. 15 Chainlink CCIP
14. 16 Custom CCIP

## Work status

All 14 new assignment folders have contracts, tests, `README.md`, `LEARN.md`, and real `proof.txt` output. Forge's attempted `forge init` and dependency installs could not reach GitHub, so the projects were assembled locally. One local commit was created for each assignment 03 through 16. No push was run.
