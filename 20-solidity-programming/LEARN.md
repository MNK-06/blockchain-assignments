# Learn: Solidity Programming

Solidity is the main language for Ethereum smart contracts. It looks a bit like JavaScript, but every variable has a fixed type, and storing data on the blockchain costs gas. This assignment puts the core features into one contract so you can see each one in use.

## Where each feature is in `StudentRegistry.sol`
| Feature | Where |
|---|---|
| Library + `using for` | `GradeMath.average`, used as `s.scores.average()` |
| `unchecked` | loop counter inside `GradeMath.average` |
| Interface | `IGradebook` |
| Enum | `IGradebook.Grade` |
| Abstract contract, constructor, modifier, `virtual` | `Owned` |
| Inheritance | `StudentRegistry is Owned, IGradebook` |
| Struct, `string`, `uint8`, `bool`, `uint64` | `Student` |
| `constant` / `immutable` | `MAX_STUDENTS`, `MAX_SCORE` / `enrollmentFee` |
| Mapping, nested mapping | `_students`, `scoredSubject` |
| Dynamic array / fixed array | `studentList` / `gradeCount[6]` |
| Custom errors with data | `WrongFee(expected, sent)` and others |
| Events with `indexed` | `Enrolled`, `ScoreAdded`, ... |
| `payable`, `msg.value`, `calldata` | `enroll` |
| `storage` pointer | `Student storage s` in `enroll` and `addScore` |
| Sending ETH with `call` | `withdraw` |
| `override`, `super`, `require` with message | `transferOwnership` |
| `receive` / `fallback` | bottom of the writing functions |
| `view` / `pure` | `gradeOf`, `getStudent` / `letterFor` |
| `memory` return | `getStudent` |
| `abi.encode` + `keccak256` | `recordId` |
| `assert` | `checkGradeCounts` |
| Calling another contract, `try` / `catch` | `GradeReader.safeGrade` |

## Data locations
- **storage** - saved on the blockchain. Expensive to write. State variables live here.
- **memory** - a temporary copy that disappears after the call.
- **calldata** - read-only function input. The cheapest place for external inputs like `string calldata name`.

## `require`, `revert` and `assert`
- `require(condition, "message")` - check inputs and conditions.
- `if (!condition) revert CustomError(...)` - same idea, cheaper, and can carry values.
- `assert(condition)` - for things that should **never** be false. If it fails, there is a bug in the code.

## `receive` vs `fallback`
- Plain ETH with empty data goes to `receive`.
- A call to a function that doesn't exist goes to `fallback`.

## Test ideas
- Check each revert with its exact custom error and arguments.
- Use `vm.expectEmit` to check an event.
- Use `vm.warp` to set `block.timestamp`.
- Send raw calls with `address(registry).call(...)` to reach `receive` and `fallback`.
- Fuzz scores with `bound` so they stay between 0 and 100.

## Questions and answers
- **Why can't I loop over a mapping?** A mapping doesn't keep a list of keys. Keep an array next to it (`studentList`).
- **Why `uint8` for age?** It's enough (0 to 255). Small types save space when packed inside a struct.
- **What does `immutable` save?** It's built into the deployed code, so reading it costs almost nothing.
- **Since 0.8, do I need SafeMath?** No. Overflow reverts by default. `unchecked` turns that check off where you know it's safe.

## Common mistakes
- Forgetting `payable` on a function that should receive ETH.
- Using `memory` when you meant to change storage (the change is lost).
- Using `tx.origin` for permissions instead of `msg.sender`.
- Unbounded loops over arrays that anyone can grow. Here `MAX_STUDENTS` keeps the list small.
