// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {Client, IRouterClient, CCIPMessenger} from "../src/CCIPMessenger.sol";
interface Vm { function deal(address account, uint256 balance) external; function expectRevert(bytes calldata data) external; }

/// @dev Offline router fixture: records a message and lets tests deliver it later.
contract LocalRouterSimulator is IRouterClient {
    struct Queued { uint64 destination; address receiver; address sender; bytes data; bool delivered; }
    uint256 public constant FEE = 0.01 ether;
    uint256 public nextId;
    mapping(uint256 => Queued) public queued;
    function getFee(uint64, Client.EVM2AnyMessage calldata) external pure returns (uint256) { return FEE; }
    function ccipSend(uint64 destination, Client.EVM2AnyMessage calldata message) external payable returns (bytes32 id) {
        require(msg.value == FEE, "wrong fee");
        address receiver = abi.decode(message.receiver, (address));
        uint256 numericId = nextId++;
        queued[numericId] = Queued(destination, receiver, msg.sender, message.data, false);
        id = keccak256(abi.encode(numericId, destination, msg.sender, message.data));
    }
    function deliver(uint256 numericId, uint64 sourceChain) external {
        Queued storage item = queued[numericId]; require(item.receiver != address(0) && !item.delivered, "invalid delivery");
        item.delivered = true;
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage({
            messageId: keccak256(abi.encode(numericId, item.destination, item.sender, item.data)),
            sourceChainSelector: sourceChain, sender: abi.encode(item.sender), data: item.data,
            destTokenAmounts: new Client.EVMTokenAmount[](0)
        });
        CCIPMessenger(item.receiver).ccipReceive(message);
    }
}

contract CCIPMessengerTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    LocalRouterSimulator private router;
    CCIPMessenger private source;
    CCIPMessenger private destination;
    function setUp() public {
        router = new LocalRouterSimulator(); source = new CCIPMessenger(address(router), 111);
        destination = new CCIPMessenger(address(router), 222); vm.deal(address(this), 1 ether);
    }
    function testQuoteSendAndDeliverMessage() public {
        bytes32 id = source.sendMessage{value: 0.01 ether}(222, address(destination), "hello cross chain");
        require(id == source.lastSentMessageId(), "message id");
        router.deliver(0, 111);
        require(keccak256(bytes(destination.lastMessage())) == keccak256(bytes("hello cross chain")), "message text");
        require(destination.lastSourceChain() == 111 && destination.lastSender() == address(source), "source info");
    }
    function testInsufficientFeeReverts() public {
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "insufficient fee"));
        source.sendMessage{value: 1}(222, address(destination), "hello");
    }
    function testOnlyRouterCanDeliver() public {
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage(bytes32(0), 111, abi.encode(address(source)), bytes("x"), new Client.EVMTokenAmount[](0));
        vm.expectRevert(abi.encodeWithSignature("InvalidRouter()"));
        destination.ccipReceive(message);
    }
}
