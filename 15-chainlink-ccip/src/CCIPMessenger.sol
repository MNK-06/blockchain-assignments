// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Minimal CCIP message data shapes for this offline teaching project.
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

/// @notice Sends plain text to a destination receiver using a CCIP router.
contract CCIPMessenger is CCIPReceiver {
    uint64 public immutable localChainSelector;
    bytes32 public lastSentMessageId;
    string public lastMessage;
    uint64 public lastSourceChain;
    address public lastSender;
    event MessageSent(bytes32 indexed messageId, uint64 indexed destinationChain, address receiver);
    event MessageReceived(bytes32 indexed messageId, uint64 indexed sourceChain, address sender, string text);

    constructor(address routerAddress, uint64 chainSelector) CCIPReceiver(routerAddress) { localChainSelector = chainSelector; }
    function sendMessage(uint64 destinationChain, address receiver, string calldata text) external payable returns (bytes32 messageId) {
        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver: abi.encode(receiver), data: bytes(text), tokenAmounts: new Client.EVMTokenAmount[](0), feeToken: address(0), extraArgs: ""
        });
        uint256 fee = IRouterClient(router).getFee(destinationChain, message);
        require(msg.value >= fee, "insufficient fee");
        messageId = IRouterClient(router).ccipSend{value: fee}(destinationChain, message);
        lastSentMessageId = messageId;
        emit MessageSent(messageId, destinationChain, receiver);
    }
    function _ccipReceive(Client.Any2EVMMessage calldata message) internal override {
        lastMessage = string(message.data);
        lastSourceChain = message.sourceChainSelector;
        lastSender = abi.decode(message.sender, (address));
        emit MessageReceived(message.messageId, message.sourceChainSelector, lastSender, lastMessage);
    }
}
