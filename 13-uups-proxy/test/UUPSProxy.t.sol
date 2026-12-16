// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {ERC1967Proxy, CounterV1, CounterV2, UUPSBase} from "../src/UUPSProxy.sol";
interface Vm { function prank(address sender) external; function expectRevert(bytes calldata data) external; }
contract UUPSProxyTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ERC1967Proxy private proxy;
    CounterV1 private v1;
    function setUp() public {
        v1 = new CounterV1();
        proxy = new ERC1967Proxy(address(v1), abi.encodeWithSignature("initialize()"));
    }
    function testUpgradeChangesCodeAndKeepsStorage() public {
        CounterV2 v2 = new CounterV2();
        CounterV1(address(proxy)).setValue(42);
        CounterV1(address(proxy)).upgradeToAndCall(address(v2), "");
        require(CounterV2(address(proxy)).version() == 2, "new implementation not active");
        require(CounterV2(address(proxy)).value() == 42, "old data lost");
        require(CounterV2(address(proxy)).owner() == address(this), "owner lost");
    }
    function testOnlyOwnerCanUpgrade() public {
        CounterV2 v2 = new CounterV2();
        vm.prank(address(0xBEEF));
        vm.expectRevert(abi.encodeWithSelector(UUPSBase.Unauthorized.selector));
        CounterV1(address(proxy)).upgradeToAndCall(address(v2), "");
    }
    function testDirectImplementationCannotUpgrade() public {
        CounterV2 v2 = new CounterV2();
        vm.expectRevert(abi.encodeWithSelector(UUPSBase.OnlyProxy.selector));
        v1.upgradeToAndCall(address(v2), "");
    }
}
