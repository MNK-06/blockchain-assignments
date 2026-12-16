// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {UUPSBase} from "./UUPSProxy.sol";

/// @notice Upgradeable stablecoin example with owner minting and holder burning.
contract StableCoinV1 is UUPSBase {
    string public constant name = "Upgradeable Assignment USD";
    string public constant symbol = "uAUSD";
    uint8 public constant decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    error ZeroAddress(); error InsufficientBalance(); error InsufficientAllowance();
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function initializeStableCoin(uint256 initialSupply) external {
        _initializeOwner();
        totalSupply = initialSupply; balanceOf[msg.sender] = initialSupply;
        emit Transfer(address(0), msg.sender, initialSupply);
    }
    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert ZeroAddress();
        totalSupply += amount; balanceOf[to] += amount; emit Transfer(address(0), to, amount);
    }
    function burn(uint256 amount) external {
        if (balanceOf[msg.sender] < amount) revert InsufficientBalance();
        balanceOf[msg.sender] -= amount; totalSupply -= amount; emit Transfer(msg.sender, address(0), amount);
    }
    function transfer(address to, uint256 amount) external returns (bool) { _transfer(msg.sender, to, amount); return true; }
    function approve(address spender, uint256 amount) external returns (bool) {
        if (spender == address(0)) revert ZeroAddress(); allowance[msg.sender][spender] = amount; emit Approval(msg.sender, spender, amount); return true;
    }
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender]; if (allowed < amount) revert InsufficientAllowance();
        if (allowed != type(uint256).max) { allowance[from][msg.sender] = allowed - amount; emit Approval(from, msg.sender, allowed - amount); }
        _transfer(from, to, amount); return true;
    }
    function _transfer(address from, address to, uint256 amount) internal {
        if (to == address(0)) revert ZeroAddress(); if (balanceOf[from] < amount) revert InsufficientBalance();
        balanceOf[from] -= amount; balanceOf[to] += amount; emit Transfer(from, to, amount);
    }
    function version() external pure virtual returns (uint256) { return 1; }
}

contract StableCoinV2 is StableCoinV1 {
    function version() external pure override returns (uint256) { return 2; }
}


