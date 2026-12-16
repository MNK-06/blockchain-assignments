// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {StableCoinV1, StableCoinV2} from "../src/UpgradeableStableCoin.sol";

contract UpgradeableStableCoinTest is Test {
    ERC1967Proxy private proxy;
    StableCoinV1 private coin;
    address private constant ALICE = address(0xA11CE);

    function setUp() public {
        StableCoinV1 implementation = new StableCoinV1();
        proxy = new ERC1967Proxy(
            address(implementation),
            abi.encodeWithSignature("initializeStableCoin(uint256)", 1000)
        );
        coin = StableCoinV1(address(proxy));
    }

    function testInitialSupplyAndOwnerMint() public {
        assertEq(coin.totalSupply(), 1000);
        assertEq(coin.balanceOf(address(this)), 1000);
        coin.mint(ALICE, 200);
        assertEq(coin.balanceOf(ALICE), 200);
    }

    function testHolderCanBurn() public {
        coin.transfer(ALICE, 300);
        vm.prank(ALICE);
        coin.burn(100);
        assertEq(coin.balanceOf(ALICE), 200);
        assertEq(coin.totalSupply(), 900);
    }

    function testNonOwnerCannotMint() public {
        vm.prank(ALICE);
        vm.expectRevert();
        coin.mint(ALICE, 1);
    }

    function testUpgradePreservesTokenData() public {
        coin.transfer(ALICE, 250);
        StableCoinV2 next = new StableCoinV2();
        coin.upgradeToAndCall(address(next), "");

        StableCoinV2 upgraded = StableCoinV2(address(proxy));
        assertEq(upgraded.version(), 2);
        assertEq(upgraded.totalSupply(), 1000);
        assertEq(upgraded.balanceOf(ALICE), 250);
        assertEq(upgraded.owner(), address(this));
    }
}
