// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {CounterV1, CounterV2} from "../src/Counter.sol";

contract UUPSProxyTest is Test {
    ERC1967Proxy private proxy;
    CounterV1 private v1;

    function setUp() public {
        v1 = new CounterV1();
        proxy = new ERC1967Proxy(address(v1), abi.encodeWithSignature("initialize(uint256)", 7));
    }

    function testUpgradeChangesCodeAndKeepsStorage() public {
        CounterV2 v2 = new CounterV2();
        CounterV1(address(proxy)).setValue(42);
        CounterV1(address(proxy)).upgradeToAndCall(address(v2), "");

        CounterV2 upgraded = CounterV2(address(proxy));
        assertEq(upgraded.version(), 2);
        assertEq(upgraded.value(), 42);
        assertEq(upgraded.owner(), address(this));
    }

    function testOnlyOwnerCanUpgrade() public {
        CounterV2 v2 = new CounterV2();
        vm.prank(address(0xBEEF));
        vm.expectRevert();
        CounterV1(address(proxy)).upgradeToAndCall(address(v2), "");
    }

    function testDirectImplementationCannotUpgrade() public {
        CounterV2 v2 = new CounterV2();
        vm.expectRevert();
        v1.upgradeToAndCall(address(v2), "");
    }
}
