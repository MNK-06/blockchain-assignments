// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {LowLevelCall, CallTarget, RejectEther} from "../src/LowLevelCall.sol";
import {Test} from "forge-std/Test.sol";

contract LowLevelCallTest is Test {
    LowLevelCall private demo;
    CallTarget private target;
    RejectEther private rejector;
    receive() external payable {}
    function setUp() public { demo = new LowLevelCall(); target = new CallTarget(); rejector = new RejectEther(); vm.deal(address(this), 5 ether); }

    function testCallChangesTargetState() public {
        (bool ok,) = demo.callTarget(address(target), abi.encodeCall(CallTarget.setValue, (42)));
        assertTrue(ok);
        assertEq(target.value(), 42);
    }
    function testStaticcallReadsWithoutChangingState() public view {
        (bool ok, bytes memory data) = demo.staticCallTarget(address(target), abi.encodeWithSelector(bytes4(keccak256("value()"))));
        assertTrue(ok);
        assertEq(abi.decode(data, (uint256)), 0);
    }
    function testCallTargetFailureReturnsFalseAndRevertData() public {
        (bool ok, bytes memory data) = demo.callTarget(address(target), abi.encodeCall(CallTarget.fail, ()));
        assertFalse(ok);
        assertGt(data.length, 0);
    }
    function testEtherCallTransfersValue() public {
        (bool ok,) = demo.sendEther{value: 1 ether}(payable(address(this)));
        assertTrue(ok);
        assertEq(address(this).balance, 5 ether);
    }
    function testEtherCallReportsRejectedPayment() public {
        (bool ok, bytes memory data) = demo.sendEther{value: 1 ether}(payable(address(rejector)));
        assertFalse(ok);
        assertGt(data.length, 0);
    }
}
