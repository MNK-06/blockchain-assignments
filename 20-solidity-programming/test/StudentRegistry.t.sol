// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {StudentRegistry, GradeReader, IGradebook, Owned, GradeMath} from "../src/StudentRegistry.sol";

contract StudentRegistryTest is Test {
    StudentRegistry private registry;
    address private constant TEACHER = address(0x7EAC);
    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    uint256 private constant FEE = 0.01 ether;

    // Events must be declared in the test to use vm.expectEmit.
    event Enrolled(address indexed student, string name, uint8 age);

    function setUp() public {
        vm.prank(TEACHER);
        registry = new StudentRegistry(FEE);
        vm.deal(ALICE, 1 ether);
        vm.deal(BOB, 1 ether);
    }

    function _enroll(address who, string memory name) private {
        vm.prank(who);
        registry.enroll{value: FEE}(name, 20);
    }

    function testConstructorSetsOwnerAndFee() public view {
        assertEq(registry.owner(), TEACHER);
        assertEq(registry.enrollmentFee(), FEE);
        assertEq(registry.MAX_STUDENTS(), 100);
    }

    function testEnrollStoresStructAndEmitsEvent() public {
        vm.warp(1_700_000_000);
        vm.expectEmit(true, false, false, true);
        emit Enrolled(ALICE, "Alice", 20);
        _enroll(ALICE, "Alice");

        StudentRegistry.Student memory s = registry.getStudent(ALICE);
        assertEq(s.name, "Alice");
        assertEq(s.age, 20);
        assertTrue(s.enrolled);
        assertEq(s.enrolledAt, 1_700_000_000);
        assertEq(s.scores.length, 0);
        assertEq(registry.studentCount(), 1);
        assertEq(registry.studentList(0), ALICE);
        assertEq(address(registry).balance, FEE);
    }

    function testEnrollChecks() public {
        vm.startPrank(ALICE);
        vm.expectRevert(abi.encodeWithSelector(StudentRegistry.WrongFee.selector, FEE, 1));
        registry.enroll{value: 1}("Alice", 20);
        vm.expectRevert(StudentRegistry.EmptyName.selector);
        registry.enroll{value: FEE}("", 20);
        registry.enroll{value: FEE}("Alice", 20);
        vm.expectRevert(StudentRegistry.AlreadyEnrolled.selector);
        registry.enroll{value: FEE}("Alice", 20);
        vm.stopPrank();
    }

    function testClassFullAtMax() public {
        for (uint160 i = 1; i <= 100; ++i) {
            address s = address(i + 1000);
            vm.deal(s, FEE);
            vm.prank(s);
            registry.enroll{value: FEE}("S", 18);
        }
        vm.prank(ALICE);
        vm.expectRevert(StudentRegistry.ClassFull.selector);
        registry.enroll{value: FEE}("Alice", 20);
    }

    function testScoresAndGrades() public {
        _enroll(ALICE, "Alice");
        assertEq(uint256(registry.gradeOf(ALICE)), uint256(IGradebook.Grade.None));
        vm.startPrank(TEACHER);
        registry.addScore(ALICE, 1, 95);
        assertEq(uint256(registry.gradeOf(ALICE)), uint256(IGradebook.Grade.A));
        registry.addScore(ALICE, 2, 70); // average 82
        vm.stopPrank();
        assertEq(registry.averageOf(ALICE), 82);
        assertEq(uint256(registry.gradeOf(ALICE)), uint256(IGradebook.Grade.B));
        assertTrue(registry.scoredSubject(ALICE, 1));
        assertFalse(registry.scoredSubject(ALICE, 3));
    }

    function testAddScoreChecks() public {
        _enroll(ALICE, "Alice");
        vm.prank(ALICE);
        vm.expectRevert(Owned.NotOwner.selector);
        registry.addScore(ALICE, 1, 100);
        vm.startPrank(TEACHER);
        vm.expectRevert(abi.encodeWithSelector(StudentRegistry.ScoreTooHigh.selector, 101));
        registry.addScore(ALICE, 1, 101);
        vm.expectRevert(abi.encodeWithSelector(StudentRegistry.NotEnrolled.selector, BOB));
        registry.addScore(BOB, 1, 50);
        registry.addScore(ALICE, 1, 50);
        vm.expectRevert(abi.encodeWithSelector(StudentRegistry.SubjectAlreadyScored.selector, 1));
        registry.addScore(ALICE, 1, 60);
        vm.stopPrank();
    }

    function testGradeCountTracksEveryone() public {
        _enroll(ALICE, "Alice");
        _enroll(BOB, "Bob");
        vm.startPrank(TEACHER);
        registry.addScore(ALICE, 1, 91);
        registry.addScore(BOB, 1, 40);
        vm.stopPrank();
        assertEq(registry.gradeCount(uint256(IGradebook.Grade.A)), 1);
        assertEq(registry.gradeCount(uint256(IGradebook.Grade.F)), 1);
        assertEq(registry.gradeCount(uint256(IGradebook.Grade.None)), 0);
        assertTrue(registry.checkGradeCounts());
    }

    function testLetterForIsPure() public view {
        assertEq(uint256(registry.letterFor(0, 0)), uint256(IGradebook.Grade.None));
        assertEq(uint256(registry.letterFor(90, 1)), uint256(IGradebook.Grade.A));
        assertEq(uint256(registry.letterFor(89, 1)), uint256(IGradebook.Grade.B));
        assertEq(uint256(registry.letterFor(60, 1)), uint256(IGradebook.Grade.D));
        assertEq(uint256(registry.letterFor(59, 1)), uint256(IGradebook.Grade.F));
    }

    function testReceiveAndFallback() public {
        vm.prank(ALICE);
        (bool ok,) = address(registry).call{value: 0.5 ether}("");
        assertTrue(ok);
        assertEq(registry.donations(), 0.5 ether);

        vm.prank(BOB);
        (bool ok2,) = address(registry).call(abi.encodeWithSignature("doesNotExist()"));
        assertTrue(ok2); // fallback caught it instead of reverting
        assertEq(registry.donations(), 0.5 ether);
    }

    function testOwnerWithdrawsEverything() public {
        _enroll(ALICE, "Alice");
        vm.prank(BOB);
        (bool ok,) = address(registry).call{value: 0.1 ether}("");
        assertTrue(ok);
        vm.prank(ALICE);
        vm.expectRevert(Owned.NotOwner.selector);
        registry.withdraw();
        vm.prank(TEACHER);
        registry.withdraw();
        assertEq(TEACHER.balance, FEE + 0.1 ether);
        vm.prank(TEACHER);
        vm.expectRevert(StudentRegistry.NothingToWithdraw.selector);
        registry.withdraw();
    }

    function testOverrideBlocksZeroAddressOwner() public {
        vm.startPrank(TEACHER);
        vm.expectRevert(bytes("new owner is the zero address"));
        registry.transferOwnership(address(0));
        registry.transferOwnership(BOB);
        vm.stopPrank();
        assertEq(registry.owner(), BOB);
    }

    function testRecordIdIsDeterministic() public {
        _enroll(ALICE, "Alice");
        StudentRegistry.Student memory s = registry.getStudent(ALICE);
        assertEq(registry.recordId(ALICE), keccak256(abi.encode(ALICE, s.name, s.enrolledAt)));
        assertTrue(registry.recordId(ALICE) != registry.recordId(BOB));
    }

    function testTryCatchReader() public {
        GradeReader reader = new GradeReader(registry);
        (bool ok, IGradebook.Grade g) = reader.safeGrade(ALICE);
        assertFalse(ok); // not enrolled, gradeOf reverted, catch handled it
        assertEq(uint256(g), uint256(IGradebook.Grade.None));
        _enroll(ALICE, "Alice");
        vm.prank(TEACHER);
        registry.addScore(ALICE, 1, 75);
        (ok, g) = reader.safeGrade(ALICE);
        assertTrue(ok);
        assertEq(uint256(g), uint256(IGradebook.Grade.C));
    }

    function testFuzzAverageMatchesLibrary(uint8 a, uint8 b, uint8 c) public {
        uint256 x = bound(a, 0, 100);
        uint256 y = bound(b, 0, 100);
        uint256 z = bound(c, 0, 100);
        _enroll(ALICE, "Alice");
        vm.startPrank(TEACHER);
        registry.addScore(ALICE, 1, x);
        registry.addScore(ALICE, 2, y);
        registry.addScore(ALICE, 3, z);
        vm.stopPrank();
        uint256[] memory list = new uint256[](3);
        list[0] = x;
        list[1] = y;
        list[2] = z;
        assertEq(registry.averageOf(ALICE), (x + y + z) / 3);
        assertEq(registry.averageOf(ALICE), GradeMath.average(list));
        assertEq(uint256(registry.gradeOf(ALICE)), uint256(registry.letterFor((x + y + z) / 3, 3)));
    }
}
