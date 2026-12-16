// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {NumberLogic, NumberHost, BrokenLayoutHost} from "../src/DelegatedCall.sol";

contract DelegatedCallTest {
    NumberLogic private logic;
    function setUp() public { logic = new NumberLogic(); }

    function testDelegatecallUsesHostStorage() public {
        NumberHost host = new NumberHost(address(logic));
        (bool ok,) = host.setThroughDelegatecall(42);
        require(ok && host.number() == 42, "host storage not updated");
        require(logic.number() == 0, "logic storage changed");
    }

    function testWrongLayoutCorruptsAdmin() public {
        BrokenLayoutHost host = new BrokenLayoutHost(address(logic));
        address originalAdmin = host.admin();
        (bool ok,) = host.setThroughDelegatecall(123);
        require(ok, "delegatecall failed");
        require(host.admin() == address(123), "expected slot collision");
        require(host.admin() != originalAdmin, "admin was not corrupted");
        require(host.tag() == 0, "packed neighboring field was not corrupted");
    }
}
