// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Small examples that return the status and data from EVM low-level calls.
contract LowLevelCall {
    function callTarget(address target, bytes calldata data) external returns (bool success, bytes memory result) {
        (success, result) = target.call(data);
    }

    function staticCallTarget(address target, bytes calldata data) external view returns (bool success, bytes memory result) {
        (success, result) = target.staticcall(data);
    }

    function sendEther(address payable recipient) external payable returns (bool success, bytes memory result) {
        (success, result) = recipient.call{value: msg.value}("");
    }
}

contract CallTarget {
    uint256 public value;
    function setValue(uint256 newValue) external { value = newValue; }
    function fail() external pure { revert("target failed"); }
}

contract RejectEther {
    receive() external payable { revert("no ether"); }
}
