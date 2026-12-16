// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

abstract contract CounterBase is Initializable, OwnableUpgradeable, UUPSUpgradeable {
    uint256 public value;

    constructor() {
        _disableInitializers();
    }

    function initialize(uint256 initialValue) public initializer {
        __Ownable_init(msg.sender);
        value = initialValue;
    }

    function setValue(uint256 newValue) external onlyOwner {
        value = newValue;
    }

    function version() public pure virtual returns (uint256);

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}

contract CounterV1 is CounterBase {
    function version() public pure override returns (uint256) {
        return 1;
    }
}

contract CounterV2 is CounterBase {
    function version() public pure override returns (uint256) {
        return 2;
    }
}
