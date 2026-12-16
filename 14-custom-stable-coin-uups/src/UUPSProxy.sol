// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Minimal EIP-1967 proxy used to teach delegatecall-based upgrades.
contract ERC1967Proxy {
    bytes32 private constant IMPLEMENTATION_SLOT = bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    error InvalidImplementation();
    constructor(address implementation, bytes memory initData) payable {
        if (implementation.code.length == 0) revert InvalidImplementation();
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly { sstore(slot, implementation) }
        if (initData.length != 0) {
            (bool ok, bytes memory result) = implementation.delegatecall(initData);
            if (!ok) assembly { revert(add(result, 32), mload(result)) }
        }
    }
    fallback() external payable { _delegate(); }
    receive() external payable { _delegate(); }
    function _delegate() private {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly {
            let implementation := sload(slot)
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), implementation, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
}

/// @notice UUPS-style logic base. Owner and value occupy the first two storage slots.
abstract contract UUPSBase {
    bytes32 internal constant IMPLEMENTATION_SLOT = bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);
    address private immutable SELF = address(this);
    address public owner;
    error OnlyProxy(); error NotDelegated(); error Unauthorized(); error AlreadyInitialized(); error InvalidImplementation();
    event Upgraded(address indexed implementation);

    modifier onlyProxy() {
        if (address(this) == SELF || _implementation() != SELF) revert OnlyProxy();
        _;
    }
    modifier onlyOwner() { if (msg.sender != owner) revert Unauthorized(); _; }

    function initialize() external {
        _initializeOwner();
    }
    function _initializeOwner() internal {
        if (owner != address(0)) revert AlreadyInitialized();
        owner = msg.sender;
    }
    function proxiableUUID() external view returns (bytes32) {
        if (address(this) != SELF) revert NotDelegated();
        return IMPLEMENTATION_SLOT;
    }
    function upgradeToAndCall(address newImplementation, bytes calldata data) external payable onlyProxy onlyOwner {
        if (newImplementation.code.length == 0) revert InvalidImplementation();
        (bool ok, bytes memory result) = newImplementation.staticcall(abi.encodeWithSignature("proxiableUUID()"));
        if (!ok || result.length != 32 || abi.decode(result, (bytes32)) != IMPLEMENTATION_SLOT) revert InvalidImplementation();
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly { sstore(slot, newImplementation) }
        emit Upgraded(newImplementation);
        if (data.length != 0) {
            (ok, result) = newImplementation.delegatecall(data);
            if (!ok) assembly { revert(add(result, 32), mload(result)) }
        } else if (msg.value != 0) revert InvalidImplementation();
    }
    function _implementation() internal view returns (address implementation) {
        bytes32 slot = IMPLEMENTATION_SLOT;
        assembly { implementation := sload(slot) }
    }
}

contract CounterV1 is UUPSBase {
    uint256 public value;
    function setValue(uint256 newValue) external onlyOwner { value = newValue; }
    function version() external pure virtual returns (uint256) { return 1; }
}
contract CounterV2 is UUPSBase {
    uint256 public value;
    function setValue(uint256 newValue) external onlyOwner { value = newValue; }
    function version() external pure virtual returns (uint256) { return 2; }
}
