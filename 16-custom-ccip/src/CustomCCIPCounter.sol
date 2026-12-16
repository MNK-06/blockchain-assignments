// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library Client {
    struct EVMTokenAmount { address token; uint256 amount; }
    struct EVM2AnyMessage { bytes receiver; bytes data; EVMTokenAmount[] tokenAmounts; address feeToken; bytes extraArgs; }
    struct Any2EVMMessage { bytes32 messageId; uint64 sourceChainSelector; bytes sender; bytes data; EVMTokenAmount[] destTokenAmounts; }
}
interface IRouterClient {
    function getFee(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message) external view returns (uint256);
    function ccipSend(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message) external payable returns (bytes32);
}
abstract contract CCIPReceiver {
    address public immutable router;
    error InvalidRouter();
    constructor(address routerAddress) { router = routerAddress; }
    function ccipReceive(Client.Any2EVMMessage calldata message) external {
        if (msg.sender != router) revert InvalidRouter();
        _ccipReceive(message);
    }
    function _ccipReceive(Client.Any2EVMMessage calldata message) internal virtual;
}

/// @notice Sends counter updates and accepts them only from an allowlisted CCIP source.
contract CustomCCIPCounter is CCIPReceiver {
    uint64 public immutable trustedSourceChain;
    address public immutable trustedSourceSender;
    mapping(address => uint256) public counters;
    error InvalidSourceChain(); error InvalidSourceSender(); error InvalidUpdate();
    event CounterUpdateSent(bytes32 indexed messageId, address indexed account, uint256 amount);
    event CounterUpdated(bytes32 indexed messageId, uint64 indexed sourceChain, address indexed account, uint256 amount);

    constructor(address routerAddress, uint64 sourceChain, address sourceSender) CCIPReceiver(routerAddress) {
        require(routerAddress != address(0) && sourceSender != address(0), "zero address");
        trustedSourceChain = sourceChain; trustedSourceSender = sourceSender;
    }

    function sendCounterUpdate(uint64 destinationChain, address destination, address account, uint256 amount) external payable returns (bytes32 messageId) {
        if (destination == address(0) || account == address(0) || amount == 0) revert InvalidUpdate();
        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver: abi.encode(destination), data: abi.encode(account, amount),
            tokenAmounts: new Client.EVMTokenAmount[](0), feeToken: address(0), extraArgs: ""
        });
        uint256 fee = IRouterClient(router).getFee(destinationChain, message);
        require(msg.value >= fee, "insufficient fee");
        messageId = IRouterClient(router).ccipSend{value: fee}(destinationChain, message);
        emit CounterUpdateSent(messageId, account, amount);
    }

    function _ccipReceive(Client.Any2EVMMessage calldata message) internal override {
        if (message.sourceChainSelector != trustedSourceChain) revert InvalidSourceChain();
        if (abi.decode(message.sender, (address)) != trustedSourceSender) revert InvalidSourceSender();
        (address account, uint256 amount) = abi.decode(message.data, (address, uint256));
        if (account == address(0) || amount == 0) revert InvalidUpdate();
        counters[account] += amount;
        emit CounterUpdated(message.messageId, message.sourceChainSelector, account, amount);
    }
}
