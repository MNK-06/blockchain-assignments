// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

error FundMe__NotOwner();
error FundMe__NotEnoughEth();
error FundMe__WithdrawFailed();

contract FundMe {
    uint256 public constant MINIMUM_USD = 5e18; // $5, written with 18 decimals
    address public immutable i_owner;
    AggregatorV3Interface public immutable i_priceFeed;

    address[] public funders;
    mapping(address => uint256) public addressToAmountFunded;

    constructor(address priceFeed) {
        i_owner = msg.sender;
        i_priceFeed = AggregatorV3Interface(priceFeed);
    }

    // ETH price in USD, with 18 decimals
    function getEthPrice() public view returns (uint256) {
        (, int256 price,,,) = i_priceFeed.latestRoundData();
        return uint256(price) * 1e10; // the feed gives 8 decimals, we want 18
    }

    // value of an ETH amount (in wei) in USD, with 18 decimals
    function getConversionRate(uint256 ethAmount) public view returns (uint256) {
        return (getEthPrice() * ethAmount) / 1e18;
    }

    function fund() public payable {
        if (getConversionRate(msg.value) < MINIMUM_USD) revert FundMe__NotEnoughEth();
        if (addressToAmountFunded[msg.sender] == 0) funders.push(msg.sender);
        addressToAmountFunded[msg.sender] += msg.value;
    }

    modifier onlyOwner() {
        if (msg.sender != i_owner) revert FundMe__NotOwner();
        _;
    }

    function withdraw() public onlyOwner {
        for (uint256 i = 0; i < funders.length; i++) {
            addressToAmountFunded[funders[i]] = 0;
        }
        delete funders;
        (bool ok,) = payable(i_owner).call{value: address(this).balance}("");
        if (!ok) revert FundMe__WithdrawFailed();
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    function getFundersCount() public view returns (uint256) {
        return funders.length;
    }
}