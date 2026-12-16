// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice A fixed 2-of-3 owner wallet for submitting and approving transactions.
contract MultiSigWallet {
    struct Transaction { address to; uint256 value; bytes data; bool executed; uint256 confirmations; }
    address[3] public owners;
    mapping(address => bool) public isOwner;
    Transaction[] private _transactions;
    mapping(uint256 => mapping(address => bool)) public confirmed;

    error InvalidOwners(); error NotOwner(); error InvalidTransaction(); error AlreadyConfirmed(); error NotConfirmed(); error AlreadyExecuted(); error NeedsMoreConfirmations(); error TransactionFailed();
    event Submitted(uint256 indexed txId, address indexed submitter, address to, uint256 value);
    event Confirmed(uint256 indexed txId, address indexed owner);
    event Revoked(uint256 indexed txId, address indexed owner);
    event Executed(uint256 indexed txId);

    constructor(address[3] memory initialOwners) {
        for (uint256 i; i < 3; ++i) {
            address account = initialOwners[i];
            if (account == address(0) || isOwner[account]) revert InvalidOwners();
            owners[i] = account;
            isOwner[account] = true;
        }
    }
    modifier onlyOwner() { if (!isOwner[msg.sender]) revert NotOwner(); _; }
    receive() external payable {}

    function submit(address to, uint256 value, bytes calldata data) external onlyOwner returns (uint256 txId) {
        if (to == address(0)) revert InvalidTransaction();
        txId = _transactions.length;
        _transactions.push(Transaction({to: to, value: value, data: data, executed: false, confirmations: 0}));
        emit Submitted(txId, msg.sender, to, value);
    }

    function confirm(uint256 txId) external onlyOwner {
        Transaction storage transaction = _get(txId);
        if (transaction.executed) revert AlreadyExecuted();
        if (confirmed[txId][msg.sender]) revert AlreadyConfirmed();
        confirmed[txId][msg.sender] = true;
        transaction.confirmations++;
        emit Confirmed(txId, msg.sender);
    }

    function revoke(uint256 txId) external onlyOwner {
        Transaction storage transaction = _get(txId);
        if (transaction.executed) revert AlreadyExecuted();
        if (!confirmed[txId][msg.sender]) revert NotConfirmed();
        confirmed[txId][msg.sender] = false;
        transaction.confirmations--;
        emit Revoked(txId, msg.sender);
    }

    function execute(uint256 txId) external onlyOwner {
        Transaction storage transaction = _get(txId);
        if (transaction.executed) revert AlreadyExecuted();
        if (transaction.confirmations < 2) revert NeedsMoreConfirmations();
        transaction.executed = true;
        (bool success,) = transaction.to.call{value: transaction.value}(transaction.data);
        if (!success) revert TransactionFailed();
        emit Executed(txId);
    }

    function transactionCount() external view returns (uint256) { return _transactions.length; }
    function getTransaction(uint256 txId) external view returns (address to, uint256 value, bytes memory data, bool executed, uint256 confirmations) {
        Transaction storage transaction = _get(txId);
        return (transaction.to, transaction.value, transaction.data, transaction.executed, transaction.confirmations);
    }
    function _get(uint256 txId) internal view returns (Transaction storage transaction) {
        if (txId >= _transactions.length) revert InvalidTransaction();
        return _transactions[txId];
    }
}
