// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {LowLevelCall, CallTarget, RejectEther} from "../src/LowLevelCall.sol";
interface Vm { function deal(address account, uint256 balance) external; }

contract LowLevelCallTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    LowLevelCall private demo;
    CallTarget private target;
    RejectEther private rejector;
    receive() external payable {}
    function setUp() public { demo = new LowLevelCall(); target = new CallTarget(); rejector = new RejectEther(); vm.deal(address(this), 5 ether); }

    function testCallChangesTargetState() public {
        (bool ok,) = demo.callTarget(address(target), abi.encodeCall(CallTarget.setValue, (42)));
        require(ok && target.value() == 42, "call did not update state");
    }
    function testStaticcallReadsWithoutChangingState() public view {
        (bool ok, bytes memory data) = demo.staticCallTarget(address(target), abi.encodeWithSelector(bytes4(keccak256("value()"))));
        require(ok && abi.decode(data, (uint256)) == 0, "staticcall read failed");
    }
    function testCallTargetFailureReturnsFalseAndRevertData() public {
        (bool ok, bytes memory data) = demo.callTarget(address(target), abi.encodeCall(CallTarget.fail, ()));
        require(!ok && data.length > 0, "failure not reported");
    }
    function testEtherCallTransfersValue() public {
        (bool ok,) = demo.sendEther{value: 1 ether}(payable(address(this)));
        require(ok && address(this).balance == 5 ether, "ether send failed");
    }
    function testEtherCallReportsRejectedPayment() public {
        (bool ok, bytes memory data) = demo.sendEther{value: 1 ether}(payable(address(rejector)));
        require(!ok && data.length > 0, "rejection not reported");
    }
}
