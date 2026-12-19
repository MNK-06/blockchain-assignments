// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// =============================================================================
// Solidity Programming: one small "student registry" app that uses the core
// features of the language. Each feature has a short comment next to it.
// =============================================================================

/// @notice LIBRARY: reusable functions with no storage of their own.
///         `using GradeMath for uint256[]` (below) lets us call them like methods.
library GradeMath {
    /// @notice Average of a list of numbers, rounded down. Returns 0 for an empty list.
    function average(uint256[] memory values) internal pure returns (uint256) {
        if (values.length == 0) return 0;
        uint256 total;
        for (uint256 i; i < values.length;) {
            total += values[i];
            // UNCHECKED: `i` can never overflow here, so we skip the safety check to save gas.
            unchecked {
                ++i;
            }
        }
        return total / values.length;
    }
}

/// @notice INTERFACE: only function signatures. Other contracts can talk to us through it.
interface IGradebook {
    /// @notice ENUM inside an interface, shared by every contract that uses it.
    enum Grade {
        None,
        F,
        D,
        C,
        B,
        A
    }

    function gradeOf(address student) external view returns (Grade);
}

/// @notice ABSTRACT CONTRACT: cannot be deployed alone; other contracts INHERIT from it.
abstract contract Owned {
    address public owner;

    error NotOwner();

    event OwnershipTransferred(address indexed from, address indexed to);

    constructor() {
        owner = msg.sender;
    }

    /// @notice MODIFIER: code that runs before the function body (`_` is where the body goes).
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    /// @notice VIRTUAL: child contracts may change (override) this function.
    function transferOwnership(address newOwner) public virtual onlyOwner {
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}

/// @title StudentRegistry
/// @notice Students pay a small fee to enroll. The teacher (owner) adds test scores, and the
///         contract works out each student's grade.
contract StudentRegistry is Owned, IGradebook {
    using GradeMath for uint256[];

    // ---- STRUCT: groups related data into one type -------------------------
    struct Student {
        string name; // STRING: text, stored as bytes
        uint8 age; // small unsigned integer (0..255)
        uint256[] scores; // DYNAMIC ARRAY: can grow
        bool enrolled; // BOOL: true / false
        uint64 enrolledAt; // block.timestamp when they enrolled
    }

    // ---- CONSTANT and IMMUTABLE --------------------------------------------
    /// @notice CONSTANT: fixed when compiling, never stored, costs no storage gas.
    uint256 public constant MAX_STUDENTS = 100;
    uint256 public constant MAX_SCORE = 100;
    /// @notice IMMUTABLE: set once in the constructor, then read-only.
    uint256 public immutable enrollmentFee;

    // ---- STATE VARIABLES (kept in storage on the blockchain) ---------------
    /// @notice MAPPING: like a dictionary. Every possible key exists and starts as the default value.
    mapping(address => Student) private _students;
    /// @notice NESTED MAPPING: student => subject id => has a score been given?
    mapping(address => mapping(uint256 => bool)) public scoredSubject;
    /// @notice ARRAY of addresses so we can list everyone (mappings cannot be looped over).
    address[] public studentList;
    /// @notice FIXED-SIZE ARRAY: how many students have each grade (index = Grade value).
    uint256[6] public gradeCount;
    uint256 public donations;

    // ---- CUSTOM ERRORS: cheaper than revert strings and can carry data -----
    error WrongFee(uint256 expected, uint256 sent);
    error AlreadyEnrolled();
    error NotEnrolled(address student);
    error ClassFull();
    error EmptyName();
    error ScoreTooHigh(uint256 score);
    error SubjectAlreadyScored(uint256 subjectId);
    error NothingToWithdraw();
    error TransferFailed();

    // ---- EVENTS: logs that apps outside the chain can listen to ------------
    event Enrolled(address indexed student, string name, uint8 age);
    event ScoreAdded(address indexed student, uint256 indexed subjectId, uint256 score, Grade newGrade);
    event DonationReceived(address indexed from, uint256 amount);
    event UnknownCall(address indexed from, uint256 value, bytes data);
    event FeesWithdrawn(address indexed to, uint256 amount);

    /// @notice CONSTRUCTOR: runs once, when the contract is deployed.
    constructor(uint256 _enrollmentFee) {
        enrollmentFee = _enrollmentFee;
    }

    // =========================================================================
    // Writing functions
    // =========================================================================

    /// @notice PAYABLE: this function can receive ETH. CALLDATA: read-only input, cheapest location.
    function enroll(string calldata name, uint8 age) external payable {
        // REQUIRE-style checks with custom errors.
        if (msg.value != enrollmentFee) revert WrongFee(enrollmentFee, msg.value);
        if (bytes(name).length == 0) revert EmptyName();
        if (_students[msg.sender].enrolled) revert AlreadyEnrolled();
        if (studentList.length >= MAX_STUDENTS) revert ClassFull();

        // STORAGE pointer: changes made through `s` are saved on chain.
        Student storage s = _students[msg.sender];
        s.name = name;
        s.age = age;
        s.enrolled = true;
        s.enrolledAt = uint64(block.timestamp);
        studentList.push(msg.sender);
        gradeCount[uint256(Grade.None)]++;

        emit Enrolled(msg.sender, name, age);
    }

    /// @notice The teacher adds one score per subject for a student.
    function addScore(address student, uint256 subjectId, uint256 score) external onlyOwner {
        Student storage s = _students[student];
        if (!s.enrolled) revert NotEnrolled(student);
        if (score > MAX_SCORE) revert ScoreTooHigh(score);
        if (scoredSubject[student][subjectId]) revert SubjectAlreadyScored(subjectId);

        Grade oldGrade = letterFor(s.scores.average(), s.scores.length);
        scoredSubject[student][subjectId] = true;
        s.scores.push(score);
        Grade newGrade = letterFor(s.scores.average(), s.scores.length);

        // Keep the grade counter up to date.
        gradeCount[uint256(oldGrade)]--;
        gradeCount[uint256(newGrade)]++;

        emit ScoreAdded(student, subjectId, score, newGrade);
    }

    /// @notice Send all ETH held by the contract to the owner.
    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        if (amount == 0) revert NothingToWithdraw();
        // `call` is the recommended way to send ETH. Always check the result.
        (bool ok,) = payable(owner).call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit FeesWithdrawn(owner, amount);
    }

    /// @notice OVERRIDE: we change the parent's function to also refuse the zero address.
    function transferOwnership(address newOwner) public override onlyOwner {
        require(newOwner != address(0), "new owner is the zero address"); // REQUIRE with a message
        super.transferOwnership(newOwner); // SUPER: call the parent's version
    }

    /// @notice RECEIVE: runs when someone sends plain ETH with no data. Counted as a donation.
    receive() external payable {
        donations += msg.value;
        emit DonationReceived(msg.sender, msg.value);
    }

    /// @notice FALLBACK: runs when someone calls a function that does not exist.
    fallback() external payable {
        emit UnknownCall(msg.sender, msg.value, msg.data);
    }

    // =========================================================================
    // Reading functions
    // =========================================================================

    /// @notice VIEW: reads state but does not change it. Implements the interface function.
    function gradeOf(address student) external view override returns (Grade) {
        Student storage s = _students[student];
        if (!s.enrolled) revert NotEnrolled(student);
        return letterFor(s.scores.average(), s.scores.length);
    }

    /// @notice Returns a MEMORY copy of the whole struct (a temporary copy, not saved).
    function getStudent(address student) external view returns (Student memory) {
        return _students[student];
    }

    function averageOf(address student) external view returns (uint256) {
        return _students[student].scores.average();
    }

    function studentCount() external view returns (uint256) {
        return studentList.length;
    }

    /// @notice PURE: uses only its inputs, no state at all.
    function letterFor(uint256 avg, uint256 scoreCount) public pure returns (Grade) {
        if (scoreCount == 0) return Grade.None;
        if (avg >= 90) return Grade.A;
        if (avg >= 80) return Grade.B;
        if (avg >= 70) return Grade.C;
        if (avg >= 60) return Grade.D;
        return Grade.F;
    }

    /// @notice Hashing with abi.encode + keccak256, e.g. to make a unique id for a student's record.
    function recordId(address student) external view returns (bytes32) {
        Student storage s = _students[student];
        return keccak256(abi.encode(student, s.name, s.enrolledAt));
    }

    /// @notice ASSERT: checks something that must ALWAYS be true. If it fails, there is a bug.
    function checkGradeCounts() external view returns (bool) {
        uint256 total;
        for (uint256 i; i < gradeCount.length; ++i) {
            total += gradeCount[i];
        }
        assert(total == studentList.length);
        return true;
    }
}

/// @title GradeReader
/// @notice Shows how one contract calls another through an INTERFACE, and TRY / CATCH for calls that may fail.
contract GradeReader {
    IGradebook public immutable gradebook;

    constructor(IGradebook _gradebook) {
        gradebook = _gradebook;
    }

    /// @notice Returns (true, grade) for an enrolled student, or (false, None) if the call fails.
    function safeGrade(address student) external view returns (bool ok, IGradebook.Grade grade) {
        try gradebook.gradeOf(student) returns (IGradebook.Grade g) {
            return (true, g);
        } catch {
            return (false, IGradebook.Grade.None);
        }
    }
}
