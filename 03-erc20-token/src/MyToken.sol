// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Fixed-supply token built on OpenZeppelin's ERC20 implementation.
contract MyToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("Assignment Token", "AST") {
        _mint(msg.sender, initialSupply);
    }
}
