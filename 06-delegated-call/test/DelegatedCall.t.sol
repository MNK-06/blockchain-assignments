// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {NumberLogic, NumberHost, BrokenLayoutHost} from "../src/DelegatedCall.sol";
import {Test} from "forge-std/Test.sol";

contract DelegatedCallTest is Test {
    NumberLogic private logic;
    function setUp() public { logic = new NumberLogic(); }

    function testDelegatecallUsesHostStorage() public {
        NumberHost host = new NumberHost(address(logic));
        (bool ok,) = host.setThroughDelegatecall(42);
        assertTrue(ok);
        assertEq(host.number(), 42);
        assertEq(logic.number(), 0);
    }

    function testWrongLayoutCorruptsAdmin() public {
        BrokenLayoutHost host = new BrokenLayoutHost(address(logic));
        address originalAdmin = host.admin();
        (bool ok,) = host.setThroughDelegatecall(123);
        assertTrue(ok);
        assertEq(host.admin(), address(123));
        assertNotEq(host.admin(), originalAdmin);
        assertEq(host.tag(), 0);
    }
}
