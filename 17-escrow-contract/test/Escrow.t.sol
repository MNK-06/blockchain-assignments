// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";

/// @dev A seller contract that tries to call back into the escrow when it is paid.
contract ReentrantSeller {
    Escrow private immutable escrow;
    uint256 public dealId;
    bool public reentryWorked;

    constructor(Escrow _escrow) {
        escrow = _escrow;
    }

    function setDeal(uint256 id) external {
        dealId = id;
    }

    receive() external payable {
        // Try to get the money a second time by refunding the (already paid) deal.
        try escrow.refundBuyer(dealId) {
            reentryWorked = true;
        } catch {}
    }
}

/// @dev A seller contract that refuses all ETH.
contract RejectingSeller {
    receive() external payable {
        revert("no thanks");
    }
}

contract EscrowTest is Test {
    Escrow private escrow;
    address private constant BUYER = address(0xB0B);
    address private constant SELLER = address(0x5E11);
    address private constant ARBITER = address(0xA4B);
    address private constant OUTSIDER = address(0xBAD);
    uint256 private constant PRICE = 1 ether;

    function setUp() public {
        escrow = new Escrow();
        vm.deal(BUYER, 10 ether);
    }

    /// Helper: the buyer opens a deal for PRICE.
    function _open() private returns (uint256 id) {
        vm.prank(BUYER);
        id = escrow.createDeal{value: PRICE}(SELLER, ARBITER);
    }

    function testCreateDealStoresDetailsAndHoldsEth() public {
        uint256 id = _open();
        Escrow.Deal memory deal = escrow.getDeal(id);
        assertEq(id, 0);
        assertEq(escrow.dealCount(), 1);
        assertEq(deal.buyer, BUYER);
        assertEq(deal.seller, SELLER);
        assertEq(deal.arbiter, ARBITER);
        assertEq(deal.amount, PRICE);
        assertEq(uint256(deal.state), uint256(Escrow.State.Funded));
        assertEq(address(escrow).balance, PRICE);
    }

    function testCreateRejectsZeroValue() public {
        vm.prank(BUYER);
        vm.expectRevert(Escrow.NoValue.selector);
        escrow.createDeal(SELLER, ARBITER);
    }

    function testCreateRejectsBadParties() public {
        vm.startPrank(BUYER);
        vm.expectRevert(Escrow.InvalidParties.selector);
        escrow.createDeal{value: PRICE}(address(0), ARBITER);
        vm.expectRevert(Escrow.InvalidParties.selector);
        escrow.createDeal{value: PRICE}(BUYER, ARBITER); // buyer cannot sell to themself
        vm.expectRevert(Escrow.InvalidParties.selector);
        escrow.createDeal{value: PRICE}(SELLER, SELLER); // arbiter must be neutral
        vm.stopPrank();
    }

    function testBuyerConfirmPaysSeller() public {
        uint256 id = _open();
        vm.prank(BUYER);
        escrow.confirmDelivery(id);
        assertEq(SELLER.balance, PRICE);
        assertEq(address(escrow).balance, 0);
        assertEq(uint256(escrow.getDeal(id).state), uint256(Escrow.State.Released));
    }

    function testOnlyBuyerCanConfirm() public {
        uint256 id = _open();
        vm.prank(SELLER);
        vm.expectRevert(Escrow.NotBuyer.selector);
        escrow.confirmDelivery(id);
    }

    function testSellerCanRefundBuyer() public {
        uint256 id = _open();
        uint256 before = BUYER.balance;
        vm.prank(SELLER);
        escrow.refundBuyer(id);
        assertEq(BUYER.balance, before + PRICE);
        assertEq(uint256(escrow.getDeal(id).state), uint256(Escrow.State.Refunded));
    }

    function testBuyerCannotRefundThemself() public {
        uint256 id = _open();
        vm.prank(BUYER);
        vm.expectRevert(Escrow.NotSeller.selector);
        escrow.refundBuyer(id);
    }

    function testCannotPayTwice() public {
        uint256 id = _open();
        vm.prank(BUYER);
        escrow.confirmDelivery(id);
        vm.prank(BUYER);
        vm.expectRevert(abi.encodeWithSelector(Escrow.WrongState.selector, Escrow.State.Released));
        escrow.confirmDelivery(id);
    }

    function testDisputeArbiterPaysSeller() public {
        uint256 id = _open();
        vm.prank(SELLER);
        escrow.raiseDispute(id);
        vm.prank(ARBITER);
        escrow.resolveDispute(id, true);
        assertEq(SELLER.balance, PRICE);
    }

    function testDisputeArbiterRefundsBuyer() public {
        uint256 id = _open();
        uint256 before = BUYER.balance;
        vm.prank(BUYER);
        escrow.raiseDispute(id);
        vm.prank(ARBITER);
        escrow.resolveDispute(id, false);
        assertEq(BUYER.balance, before + PRICE);
        assertEq(SELLER.balance, 0);
    }

    function testDisputeFreezesBuyerAndSeller() public {
        uint256 id = _open();
        vm.prank(BUYER);
        escrow.raiseDispute(id);
        vm.prank(BUYER);
        vm.expectRevert(abi.encodeWithSelector(Escrow.WrongState.selector, Escrow.State.Disputed));
        escrow.confirmDelivery(id);
        vm.prank(SELLER);
        vm.expectRevert(abi.encodeWithSelector(Escrow.WrongState.selector, Escrow.State.Disputed));
        escrow.refundBuyer(id);
    }

    function testOnlyArbiterCanResolve() public {
        uint256 id = _open();
        vm.prank(BUYER);
        escrow.raiseDispute(id);
        vm.prank(BUYER);
        vm.expectRevert(Escrow.NotArbiter.selector);
        escrow.resolveDispute(id, false);
    }

    function testArbiterCannotActWithoutDispute() public {
        uint256 id = _open();
        vm.prank(ARBITER);
        vm.expectRevert(abi.encodeWithSelector(Escrow.WrongState.selector, Escrow.State.Funded));
        escrow.resolveDispute(id, true);
    }

    function testOutsiderCannotDispute() public {
        uint256 id = _open();
        vm.prank(OUTSIDER);
        vm.expectRevert(Escrow.NotParty.selector);
        escrow.raiseDispute(id);
    }

    function testReentrancyCannotPayTwice() public {
        ReentrantSeller attacker = new ReentrantSeller(escrow);
        vm.prank(BUYER);
        uint256 id = escrow.createDeal{value: PRICE}(address(attacker), ARBITER);
        attacker.setDeal(id);
        vm.prank(BUYER);
        escrow.confirmDelivery(id);
        assertFalse(attacker.reentryWorked());
        assertEq(address(attacker).balance, PRICE);
        assertEq(address(escrow).balance, 0);
    }

    function testRejectedPaymentRollsBack() public {
        RejectingSeller seller = new RejectingSeller();
        vm.prank(BUYER);
        uint256 id = escrow.createDeal{value: PRICE}(address(seller), ARBITER);
        vm.prank(BUYER);
        vm.expectRevert(Escrow.PaymentFailed.selector);
        escrow.confirmDelivery(id);
        // Nothing changed, the money is still safe in escrow.
        assertEq(uint256(escrow.getDeal(id).state), uint256(Escrow.State.Funded));
        assertEq(address(escrow).balance, PRICE);
    }

    function testFuzzDealsAreKeptSeparate(uint96 a, uint96 b) public {
        vm.assume(a > 0 && b > 0);
        vm.deal(BUYER, uint256(a) + uint256(b));
        vm.startPrank(BUYER);
        uint256 first = escrow.createDeal{value: a}(SELLER, ARBITER);
        uint256 second = escrow.createDeal{value: b}(SELLER, ARBITER);
        escrow.confirmDelivery(first);
        vm.stopPrank();
        // Paying the first deal must not touch the second deal's money.
        assertEq(SELLER.balance, a);
        assertEq(address(escrow).balance, b);
        assertEq(escrow.getDeal(second).amount, b);
    }
}
