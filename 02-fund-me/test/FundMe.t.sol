// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {FundMe, FundMe__NotOwner, FundMe__NotEnoughEth} from "../src/FundMe.sol";

// A fake price feed: always says 1 ETH = $2000 (8 decimals, like Chainlink)
contract MockPriceFeed {
    function latestRoundData() external pure returns (uint80, int256, uint256, uint256, uint80) {
        return (0, 2000e8, 0, 0, 0);
    }
}

contract FundMeTest is Test {
    FundMe fundMe;
    address user = makeAddr("user");

    // lets this test contract (the owner) receive ETH from withdraw()
    receive() external payable {}

    function setUp() public {
        fundMe = new FundMe(address(new MockPriceFeed()));
        vm.deal(user, 10 ether);
    }

    function test_MinimumUsdIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function test_OwnerIsDeployer() public view {
        assertEq(fundMe.i_owner(), address(this));
    }

    function test_PriceConversion() public view {
        assertEq(fundMe.getConversionRate(1 ether), 2000e18);
    }

    function test_FundFailsBelowFiveDollars() public {
        vm.prank(user);
        vm.expectRevert(FundMe__NotEnoughEth.selector);
        fundMe.fund{value: 0.001 ether}(); // about $2
    }

    function test_FundUpdatesRecords() public {
        vm.prank(user);
        fundMe.fund{value: 1 ether}();
        assertEq(fundMe.addressToAmountFunded(user), 1 ether);
        assertEq(fundMe.getFundersCount(), 1);
    }

    function test_OnlyOwnerCanWithdraw() public {
        vm.prank(user);
        vm.expectRevert(FundMe__NotOwner.selector);
        fundMe.withdraw();
    }

    function test_WithdrawSendsEthToOwner() public {
        vm.prank(user);
        fundMe.fund{value: 1 ether}();
        uint256 before = address(this).balance;

        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, before + 1 ether);
        assertEq(fundMe.getFundersCount(), 0);
    }
}