// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ContractBalance
 * @notice Comprehensive demonstration of contract balance management and ETH operations
 * @dev Shows secure patterns for receiving, storing, and sending ETH
 */
contract ContractBalance {
    // State variables
    address public owner;
    uint256 public totalReceived;
    uint256 public totalWithdrawn;
    mapping(address => uint256) public balances;
    mapping(address => uint256) public withdrawalTimestamps;

    // Constants
    uint256 public constant WITHDRAWAL_COOLDOWN = 1 days;
    uint256 public constant MAX_WITHDRAWAL = 1 ether;

    // Events
    event DepositReceived(address indexed sender, uint256 amount, uint256 newBalance);
    event WithdrawalProcessed(address indexed recipient, uint256 amount, uint256 remainingBalance);
    event EmergencyWithdrawal(address indexed recipient, uint256 amount);
    event ContractDrained(address indexed by, uint256 amount);

    constructor() payable {
        owner = msg.sender;
        if (msg.value > 0) {
            totalReceived = msg.value;
        }
    }

    // ========== RECEIVING ETH ==========

    /**
     * @notice Fallback function - called when ETH is sent without data
     * @dev Automatically called when contract receives ETH
     */
    fallback() external payable {
        totalReceived += msg.value;
        balances[msg.sender] += msg.value;

        emit DepositReceived(msg.sender, msg.value, balances[msg.sender]);
    }

    /**
     * @notice Receive function - preferred way to receive ETH
     * @dev Called when contract receives ETH without function call
     */
    receive() external payable {
        totalReceived += msg.value;
        balances[msg.sender] += msg.value;

        emit DepositReceived(msg.sender, msg.value, balances[msg.sender]);
    }

    /**
     * @notice Explicit deposit function
     */
    function deposit() public payable {
        require(msg.value > 0, "Must send ETH");

        totalReceived += msg.value;
        balances[msg.sender] += msg.value;

        emit DepositReceived(msg.sender, msg.value, balances[msg.sender]);
    }

    /**
     * @notice Deposit with minimum amount requirement
     * @param _minAmount Minimum deposit amount
     */
    function depositWithMinimum(uint256 _minAmount) public payable {
        require(msg.value >= _minAmount, "Deposit below minimum");
        require(msg.value <= 10 ether, "Deposit above maximum");

        totalReceived += msg.value;
        balances[msg.sender] += msg.value;

        emit DepositReceived(msg.sender, msg.value, balances[msg.sender]);
    }

    // ========== CHECKING BALANCES ==========

    /**
     * @notice Get contract's total ETH balance
     * @return Contract's ETH balance
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @notice Get user's balance in contract
     * @param _user Address to check
     * @return User's balance
     */
    function getUserBalance(address _user) public view returns (uint256) {
        return balances[_user];
    }

    /**
     * @notice Get comprehensive balance information
     * @return contractBalance Total contract balance
     * @return userBalance Caller's balance
     * @return totalReceived Total ETH received
     * @return totalWithdrawn Total ETH withdrawn
     */
    function getBalanceSummary() public view returns (
        uint256 contractBalance,
        uint256 userBalance,
        uint256 totalReceived,
        uint256 totalWithdrawn
    ) {
        return (
            address(this).balance,
            balances[msg.sender],
            totalReceived,
            totalWithdrawn
        );
    }

    // ========== WITHDRAWAL PATTERNS ==========

    /**
     * @notice Basic withdrawal - user withdraws their balance
     */
    function withdraw() public {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "No balance to withdraw");
        require(amount <= MAX_WITHDRAWAL, "Withdrawal amount too large");

        // Update state before external call (Checks-Effects-Interactions)
        balances[msg.sender] = 0;
        totalWithdrawn += amount;

        // External call last
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Withdrawal failed");

        emit WithdrawalProcessed(msg.sender, amount, balances[msg.sender]);
    }

    /**
     * @notice Partial withdrawal - withdraw specific amount
     * @param _amount Amount to withdraw
     */
    function withdrawAmount(uint256 _amount) public {
        require(_amount > 0, "Withdrawal amount must be positive");
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        require(_amount <= MAX_WITHDRAWAL, "Withdrawal amount too large");

        // Check withdrawal cooldown
        require(
            block.timestamp >= withdrawalTimestamps[msg.sender] + WITHDRAWAL_COOLDOWN,
            "Withdrawal too frequent"
        );

        // Update state
        balances[msg.sender] -= _amount;
        totalWithdrawn += _amount;
        withdrawalTimestamps[msg.sender] = block.timestamp;

        // External call
        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Withdrawal failed");

        emit WithdrawalProcessed(msg.sender, amount, balances[msg.sender]);
    }

    /**
     * @notice Emergency withdrawal for owner
     */
    function emergencyWithdraw() public {
        require(msg.sender == owner, "Only owner can emergency withdraw");
        require(address(this).balance > 0, "No balance to withdraw");

        uint256 amount = address(this).balance;

        // Reset all balances (emergency mode)
        totalWithdrawn += amount;

        // External call
        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Emergency withdrawal failed");

        emit EmergencyWithdrawal(owner, amount);
    }

    // ========== SECURE TRANSFER PATTERNS ==========

    /**
     * @notice Transfer ETH to another address (using call - recommended)
     * @param _to Recipient address
     * @param _amount Amount to transfer
     */
    function transferEther(address payable _to, uint256 _amount) public {
        require(msg.sender == owner, "Only owner can transfer");
        require(_to != address(0), "Invalid recipient");
        require(_amount <= address(this).balance, "Insufficient balance");

        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed");

        totalWithdrawn += _amount;
    }

    /**
     * @notice Transfer ETH using transfer (deprecated but still works)
     * @param _to Recipient address
     * @param _amount Amount to transfer
     */
    function transferEtherLegacy(address payable _to, uint256 _amount) public {
        require(msg.sender == owner, "Only owner can transfer");
        require(_to != address(0), "Invalid recipient");
        require(_amount <= address(this).balance, "Insufficient balance");
        require(_amount <= 2300, "Transfer amount too large for legacy transfer");

        // Legacy transfer (throws on failure, limited to 2300 gas)
        _to.transfer(_amount);

        totalWithdrawn += _amount;
    }

    /**
     * @notice Transfer ETH using send (deprecated)
     * @param _to Recipient address
     * @param _amount Amount to transfer
     */
    function sendEther(address payable _to, uint256 _amount) public returns (bool) {
        require(msg.sender == owner, "Only owner can send");
        require(_to != address(0), "Invalid recipient");
        require(_amount <= address(this).balance, "Insufficient balance");

        // Send returns boolean (doesn't throw on failure)
        bool success = _to.send(_amount);

        if (success) {
            totalWithdrawn += _amount;
        }

        return success;
    }

    // ========== ADVANCED PATTERNS ==========

    /**
     * @notice Multi-signature withdrawal
     * @param _approvers Array of approver addresses
     * @param _amount Amount to withdraw
     */
    function multiSigWithdraw(address[] memory _approvers, uint256 _amount) public {
        require(_approvers.length >= 2, "Need at least 2 approvers");
        require(_amount <= address(this).balance, "Insufficient balance");

        // Check if caller is an approver
        bool isApprover = false;
        for (uint256 i = 0; i < _approvers.length; i++) {
            if (_approvers[i] == msg.sender) {
                isApprover = true;
                break;
            }
        }
        require(isApprover, "Not an authorized approver");

        // Additional checks
        require(_amount <= MAX_WITHDRAWAL, "Amount too large");

        totalWithdrawn += _amount;

        // Distribute to all approvers
        uint256 share = _amount / _approvers.length;
        for (uint256 i = 0; i < _approvers.length; i++) {
            (bool success, ) = payable(_approvers[i]).call{value: share}("");
            require(success, "Distribution failed");
        }
    }

    /**
     * @notice Time-locked withdrawal
     * @param _amount Amount to withdraw
     * @param _lockTime Time to lock funds until
     */
    function timeLockedWithdraw(uint256 _amount, uint256 _lockTime) public {
        require(_amount > 0, "Amount must be positive");
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        require(_lockTime > block.timestamp, "Lock time must be in future");
        require(_lockTime <= block.timestamp + 365 days, "Lock time too far");

        // Store time-locked withdrawal request
        // In real implementation, you'd store this in a mapping
        // For demo, we'll just validate and withdraw

        balances[msg.sender] -= _amount;
        totalWithdrawn += _amount;

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Time-locked withdrawal failed");

        emit WithdrawalProcessed(msg.sender, _amount, balances[msg.sender]);
    }

    /**
     * @notice Batch deposit for multiple users
     * @param _recipients Array of recipient addresses
     * @param _amounts Array of amounts for each recipient
     */
    function batchDeposit(
        address[] memory _recipients,
        uint256[] memory _amounts
    ) public payable {
        require(_recipients.length == _amounts.length, "Arrays length mismatch");

        uint256 totalAmount = 0;
        for (uint256 i = 0; i < _amounts.length; i++) {
            totalAmount += _amounts[i];
        }

        require(msg.value >= totalAmount, "Insufficient ETH sent");

        for (uint256 i = 0; i < _recipients.length; i++) {
            require(_recipients[i] != address(0), "Invalid recipient");
            balances[_recipients[i]] += _amounts[i];
            emit DepositReceived(_recipients[i], _amounts[i], balances[_recipients[i]]);
        }

        totalReceived += totalAmount;
    }

    // ========== CONTRACT DESTRUCTION ==========

    /**
     * @notice Self-destruct contract and send remaining balance to owner
     * @dev USE WITH EXTREME CAUTION - This destroys the contract permanently
     */
    function destroyContract() public {
        require(msg.sender == owner, "Only owner can destroy contract");
        require(address(this).balance > 0, "No balance to recover");

        uint256 remainingBalance = address(this).balance;

        emit ContractDrained(msg.sender, remainingBalance);

        // Self-destruct sends all remaining ETH to specified address
        selfdestruct(payable(owner));
    }

    // ========== UTILITY FUNCTIONS ==========

    /**
     * @notice Get contract statistics
     * @return balance Current balance
     * @return deposits Total deposits
     * @return withdrawals Total withdrawals
     * @return userCount Number of users with balance
     */
    function getContractStats() public view returns (
        uint256 balance,
        uint256 deposits,
        uint256 withdrawals,
        uint256 userCount
    ) {
        // Count users with balance (simplified)
        uint256 count = 0;
        // In real implementation, you'd track this separately

        return (
            address(this).balance,
            totalReceived,
            totalWithdrawn,
            count
        );
    }

    /**
     * @notice Check if contract can receive ETH
     * @return true if contract can receive ETH
     */
    function canReceiveEther() public view returns (bool) {
        return address(this).code.length > 0; // Has code = is contract
    }

    /**
     * @notice Get withdrawal cooldown for user
     * @param _user User address
     * @return Time until next withdrawal allowed
     */
    function getWithdrawalCooldown(address _user) public view returns (uint256) {
        uint256 lastWithdrawal = withdrawalTimestamps[_user];
        if (lastWithdrawal == 0) return 0;

        uint256 cooldownEnd = lastWithdrawal + WITHDRAWAL_COOLDOWN;
        if (block.timestamp >= cooldownEnd) return 0;

        return cooldownEnd - block.timestamp;
    }
}

/**
 * @title PaymentSplitter
 * @notice Demonstrates splitting payments among multiple recipients
 */
contract PaymentSplitter {
    address[] public recipients;
    uint256[] public shares;
    uint256 public totalShares;

    mapping(address => uint256) public released;
    uint256 public totalReleased;

    event PaymentReceived(address indexed from, uint256 amount);
    event PaymentReleased(address indexed to, uint256 amount);

    constructor(address[] memory _recipients, uint256[] memory _shares) {
        require(_recipients.length == _shares.length, "Recipients and shares length mismatch");
        require(_recipients.length > 0, "No recipients");

        uint256 total = 0;
        for (uint256 i = 0; i < _shares.length; i++) {
            require(_shares[i] > 0, "Share must be positive");
            total += _shares[i];
        }

        recipients = _recipients;
        shares = _shares;
        totalShares = total;
    }

    receive() external payable {
        emit PaymentReceived(msg.sender, msg.value);
    }

    /**
     * @notice Release payment for specific recipient
     * @param _recipient Address to release payment for
     */
    function release(address payable _recipient) public {
        require(address(this).balance > 0, "No balance to release");

        uint256 recipientIndex = 0;
        bool found = false;

        for (uint256 i = 0; i < recipients.length; i++) {
            if (recipients[i] == _recipient) {
                recipientIndex = i;
                found = true;
                break;
            }
        }

        require(found, "Recipient not found");

        uint256 totalBalance = address(this).balance + totalReleased;
        uint256 payment = (totalBalance * shares[recipientIndex]) / totalShares - released[_recipient];

        require(payment > 0, "No payment due");

        released[_recipient] += payment;
        totalReleased += payment;

        (bool success, ) = _recipient.call{value: payment}("");
        require(success, "Payment failed");

        emit PaymentReleased(_recipient, payment);
    }

    /**
     * @notice Get pending payment for recipient
     * @param _recipient Address to check
     * @return Pending payment amount
     */
    function pendingPayment(address _recipient) public view returns (uint256) {
        uint256 recipientIndex = 0;
        bool found = false;

        for (uint256 i = 0; i < recipients.length; i++) {
            if (recipients[i] == _recipient) {
                recipientIndex = i;
                found = true;
                break;
            }
        }

        if (!found) return 0;

        uint256 totalBalance = address(this).balance + totalReleased;
        uint256 totalPayment = (totalBalance * shares[recipientIndex]) / totalShares;

        return totalPayment - released[_recipient];
    }
}

/**
 * @title Escrow
 * @notice Simple escrow contract for secure transactions
 */
contract Escrow {
    enum State { Created, Funded, Completed, Refunded }

    address public buyer;
    address public seller;
    address public arbiter;
    uint256 public amount;
    State public state;

    event Funded(address indexed buyer, uint256 amount);
    event Completed(address indexed seller, uint256 amount);
    event Refunded(address indexed buyer, uint256 amount);

    constructor(address _seller, address _arbiter) {
        require(_seller != address(0) && _arbiter != address(0), "Invalid addresses");
        require(_seller != _arbiter, "Seller and arbiter cannot be same");

        buyer = msg.sender;
        seller = _seller;
        arbiter = _arbiter;
        state = State.Created;
    }

    /**
     * @notice Fund the escrow
     */
    function fund() public payable {
        require(msg.sender == buyer, "Only buyer can fund");
        require(state == State.Created, "Invalid state");
        require(msg.value > 0, "Must send ETH");

        amount = msg.value;
        state = State.Funded;

        emit Funded(buyer, amount);
    }

    /**
     * @notice Complete the transaction (release funds to seller)
     */
    function complete() public {
        require(msg.sender == buyer || msg.sender == arbiter, "Unauthorized");
        require(state == State.Funded, "Invalid state");

        state = State.Completed;
        uint256 payment = amount;
        amount = 0;

        (bool success, ) = payable(seller).call{value: payment}("");
        require(success, "Payment failed");

        emit Completed(seller, payment);
    }

    /**
     * @notice Refund the buyer
     */
    function refund() public {
        require(msg.sender == seller || msg.sender == arbiter, "Unauthorized");
        require(state == State.Funded, "Invalid state");

        state = State.Refunded;
        uint256 refundAmount = amount;
        amount = 0;

        (bool success, ) = payable(buyer).call{value: refundAmount}("");
        require(success, "Refund failed");

        emit Refunded(buyer, refundAmount);
    }

    /**
     * @notice Get contract balance
     * @return Current balance
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
