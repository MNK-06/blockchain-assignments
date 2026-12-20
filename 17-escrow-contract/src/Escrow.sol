// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Escrow
/// @notice A buyer locks ETH for a seller. The money only moves when:
///         - the buyer confirms the goods arrived (money goes to the seller), or
///         - the seller agrees to cancel (money goes back to the buyer), or
///         - there is a dispute and the arbiter decides who gets it.
/// @dev One contract holds many deals. Each deal has its own id.
contract Escrow {
    /// @notice Where a deal is in its life.
    enum State {
        None, // no deal with this id yet
        Funded, // buyer has paid, waiting for delivery
        Disputed, // buyer or seller raised a problem, waiting for the arbiter
        Released, // money went to the seller (finished)
        Refunded // money went back to the buyer (finished)
    }

    /// @notice Everything we store about one deal.
    struct Deal {
        address buyer;
        address seller;
        address arbiter;
        uint256 amount;
        State state;
    }

    /// @notice All deals, by id. Ids start at 0.
    mapping(uint256 => Deal) private _deals;
    uint256 public dealCount;

    error InvalidParties();
    error NoValue();
    error NotBuyer();
    error NotSeller();
    error NotArbiter();
    error NotParty();
    error WrongState(State current);
    error PaymentFailed();

    event DealCreated(
        uint256 indexed id, address indexed buyer, address indexed seller, address arbiter, uint256 amount
    );
    event Disputed(uint256 indexed id, address indexed by);
    event Released(uint256 indexed id, address indexed seller, uint256 amount);
    event Refunded(uint256 indexed id, address indexed buyer, uint256 amount);

    /// @notice The buyer opens a deal and sends the ETH in the same call.
    /// @param seller who gets paid when the deal goes well
    /// @param arbiter a neutral person who decides if there is a dispute
    /// @return id the new deal's id
    function createDeal(address seller, address arbiter) external payable returns (uint256 id) {
        if (msg.value == 0) revert NoValue();
        // All three people must be real and different, or the rules make no sense.
        if (
            seller == address(0) || arbiter == address(0) || seller == msg.sender || arbiter == msg.sender
                || arbiter == seller
        ) revert InvalidParties();

        id = dealCount++;
        _deals[id] = Deal({buyer: msg.sender, seller: seller, arbiter: arbiter, amount: msg.value, state: State.Funded});
        emit DealCreated(id, msg.sender, seller, arbiter, msg.value);
    }

    /// @notice The buyer says "I got it". The seller is paid.
    function confirmDelivery(uint256 id) external {
        Deal storage deal = _deals[id];
        if (msg.sender != deal.buyer) revert NotBuyer();
        if (deal.state != State.Funded) revert WrongState(deal.state);
        _release(id, deal);
    }

    /// @notice The seller cancels the deal and gives the buyer their money back.
    function refundBuyer(uint256 id) external {
        Deal storage deal = _deals[id];
        if (msg.sender != deal.seller) revert NotSeller();
        if (deal.state != State.Funded) revert WrongState(deal.state);
        _refund(id, deal);
    }

    /// @notice The buyer or the seller says there is a problem. Now only the arbiter can finish the deal.
    function raiseDispute(uint256 id) external {
        Deal storage deal = _deals[id];
        if (msg.sender != deal.buyer && msg.sender != deal.seller) revert NotParty();
        if (deal.state != State.Funded) revert WrongState(deal.state);
        deal.state = State.Disputed;
        emit Disputed(id, msg.sender);
    }

    /// @notice The arbiter settles a dispute.
    /// @param payToSeller true sends the money to the seller, false gives it back to the buyer
    function resolveDispute(uint256 id, bool payToSeller) external {
        Deal storage deal = _deals[id];
        if (msg.sender != deal.arbiter) revert NotArbiter();
        if (deal.state != State.Disputed) revert WrongState(deal.state);
        if (payToSeller) _release(id, deal);
        else _refund(id, deal);
    }

    /// @notice Read one deal.
    function getDeal(uint256 id) external view returns (Deal memory) {
        return _deals[id];
    }

    // ---------------------------------------------------------------------
    // Internal helpers. Both follow "checks, effects, interactions":
    // we change the state BEFORE sending ETH, so a contract that receives
    // the ETH cannot call back in and get paid twice (re-entrancy).
    // ---------------------------------------------------------------------

    function _release(uint256 id, Deal storage deal) private {
        deal.state = State.Released;
        uint256 amount = deal.amount;
        emit Released(id, deal.seller, amount);
        _send(deal.seller, amount);
    }

    function _refund(uint256 id, Deal storage deal) private {
        deal.state = State.Refunded;
        uint256 amount = deal.amount;
        emit Refunded(id, deal.buyer, amount);
        _send(deal.buyer, amount);
    }

    function _send(address to, uint256 amount) private {
        (bool ok,) = to.call{value: amount}("");
        if (!ok) revert PaymentFailed();
    }
}
