// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {ERC1967Proxy, UUPSBase} from "../src/UUPSProxy.sol";
import {StableCoinV1, StableCoinV2} from "../src/UpgradeableStableCoin.sol";
interface Vm { function prank(address sender) external; function expectRevert(bytes calldata data) external; }
contract UpgradeableStableCoinTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    ERC1967Proxy private proxy;
    StableCoinV1 private coin;
    address private constant ALICE = address(0xA11CE);
    function setUp() public {
        StableCoinV1 implementation = new StableCoinV1();
        proxy = new ERC1967Proxy(address(implementation), abi.encodeWithSignature("initializeStableCoin(uint256)", 1000));
        coin = StableCoinV1(address(proxy));
    }
    function testInitialSupplyAndOwnerMint() public {
        require(coin.totalSupply() == 1000 && coin.balanceOf(address(this)) == 1000, "initial supply");
        coin.mint(ALICE, 200); require(coin.balanceOf(ALICE) == 200, "mint");
    }
    function testHolderCanBurn() public {
        coin.transfer(ALICE, 300); vm.prank(ALICE); coin.burn(100);
        require(coin.balanceOf(ALICE) == 200 && coin.totalSupply() == 900, "burn");
    }
    function testNonOwnerCannotMint() public {
        vm.prank(ALICE); vm.expectRevert(abi.encodeWithSelector(UUPSBase.Unauthorized.selector)); coin.mint(ALICE, 1);
    }
    function testUpgradePreservesTokenData() public {
        coin.transfer(ALICE, 250);
        StableCoinV2 next = new StableCoinV2();
        coin.upgradeToAndCall(address(next), "");
        StableCoinV2 upgraded = StableCoinV2(address(proxy));
        require(upgraded.version() == 2 && upgraded.totalSupply() == 1000, "version or supply");
        require(upgraded.balanceOf(ALICE) == 250 && upgraded.owner() == address(this), "state lost");
    }
}

