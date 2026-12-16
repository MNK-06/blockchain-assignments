// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {Client, IRouterClient, CustomCCIPCounter} from "../src/CustomCCIPCounter.sol";
interface Vm { function deal(address account, uint256 balance) external; function expectRevert(bytes calldata data) external; }

contract OfflineRouterSimulator is IRouterClient {
    struct Queued { uint64 destination; address receiver; address sender; bytes data; bool delivered; }
    uint256 public constant FEE = 0.01 ether;
    uint256 public nextId;
    mapping(uint256 => Queued) private messages;
    function getFee(uint64, Client.EVM2AnyMessage calldata) external pure returns (uint256) { return FEE; }
    function ccipSend(uint64 destination, Client.EVM2AnyMessage calldata message) external payable returns (bytes32 id) {
        require(msg.value == FEE, "wrong fee");
        uint256 current = nextId++;
        messages[current] = Queued(destination, abi.decode(message.receiver, (address)), msg.sender, message.data, false);
        id = keccak256(abi.encode(current, destination, msg.sender, message.data));
    }
    function deliver(uint256 id, uint64 sourceChain) external {
        Queued storage item = messages[id]; require(item.receiver != address(0) && !item.delivered, "invalid delivery");
        item.delivered = true;
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage(
            keccak256(abi.encode(id, item.destination, item.sender, item.data)), sourceChain,
            abi.encode(item.sender), item.data, new Client.EVMTokenAmount[](0)
        );
        CustomCCIPCounter(item.receiver).ccipReceive(message);
    }
}

contract CustomCCIPCounterTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    OfflineRouterSimulator private router;
    CustomCCIPCounter private source;
    CustomCCIPCounter private destination;
    address private constant ALICE = address(0xA11CE);
    function setUp() public {
        router = new OfflineRouterSimulator();
        source = new CustomCCIPCounter(address(router), 111, address(0x1234));
        destination = new CustomCCIPCounter(address(router), 111, address(source));
        vm.deal(address(this), 1 ether);
    }
    function testAllowlistedUpdateAppliesToAccount() public {
        bytes32 messageId = source.sendCounterUpdate{value: 0.01 ether}(222, address(destination), ALICE, 5);
        require(messageId != bytes32(0), "no id");
        router.deliver(0, 111);
        require(destination.counters(ALICE) == 5, "counter not updated");
    }
    function testWrongSourceChainReverts() public {
        source.sendCounterUpdate{value: 0.01 ether}(222, address(destination), ALICE, 5);
        vm.expectRevert(abi.encodeWithSignature("InvalidSourceChain()")); router.deliver(0, 999);
    }
    function testWrongRemoteSenderReverts() public {
        CustomCCIPCounter wrongDestination = new CustomCCIPCounter(address(router), 111, address(0xBEEF));
        source.sendCounterUpdate{value: 0.01 ether}(222, address(wrongDestination), ALICE, 5);
        vm.expectRevert(abi.encodeWithSignature("InvalidSourceSender()")); router.deliver(0, 111);
    }
    function testZeroUpdateRejected() public {
        vm.expectRevert(abi.encodeWithSignature("InvalidUpdate()"));
        source.sendCounterUpdate{value: 0.01 ether}(222, address(destination), ALICE, 0);
    }
}
