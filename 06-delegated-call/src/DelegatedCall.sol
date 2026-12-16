// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Logic assumes slot zero is a uint256 named number.
contract NumberLogic {
    uint256 public number;
    function setNumber(uint256 newNumber) external { number = newNumber; }
}

/// @notice Compatible caller: its slot zero also stores number.
contract NumberHost {
    uint256 public number;
    address public immutable logic;
    constructor(address logicAddress) { logic = logicAddress; }
    function setThroughDelegatecall(uint256 newNumber) external returns (bool, bytes memory) {
        return logic.delegatecall(abi.encodeCall(NumberLogic.setNumber, (newNumber)));
    }
}

/// @notice Broken layout: admin occupies slot zero, where NumberLogic writes number.
contract BrokenLayoutHost {
    address public admin;
    uint96 public tag;
    address public immutable logic;
    constructor(address logicAddress) { admin = msg.sender; tag = 77; logic = logicAddress; }
    function setThroughDelegatecall(uint256 newNumber) external returns (bool, bytes memory) {
        return logic.delegatecall(abi.encodeCall(NumberLogic.setNumber, (newNumber)));
    }
}
