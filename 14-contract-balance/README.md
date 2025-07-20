# 14 - Contract Balance and ETH Operations

## What Are Contract Balances?

Smart contracts can receive, store, and send Ether. Managing contract balances is crucial for decentralized applications that handle financial transactions. This lesson covers secure patterns for ETH operations.

## Receiving ETH

### Payable Functions
Functions that can receive ETH must be marked `payable`:

```solidity
function deposit() public payable {
    // Can receive ETH
    uint256 amount = msg.value; // Amount sent
}
```

### Fallback and Receive Functions
```solidity
// Called when ETH sent without function data
receive() external payable {
    // Handle ETH receipt
}

// Called when function doesn't exist
fallback() external payable {
    // Handle unexpected calls
}
```

### Automatic ETH Reception
```solidity
contract Receiver {
    // Any ETH sent to contract address will trigger receive()
    receive() external payable {
        emit Received(msg.sender, msg.value);
    }
}
```

## Checking Balances

### Contract Balance
```solidity
function getContractBalance() public view returns (uint256) {
    return address(this).balance; // Contract's ETH balance
}
```

### Address Balance
```solidity
function getAddressBalance(address _addr) public view returns (uint256) {
    return _addr.balance; // Any address's ETH balance
}
```

### User Balances (Internal Tracking)
```solidity
mapping(address => uint256) public balances;

function deposit() public payable {
    balances[msg.sender] += msg.value;
}

function getUserBalance(address _user) public view returns (uint256) {
    return balances[_user];
}
```

## Sending ETH

### Three Methods (Use call() - Recommended)

#### 1. call() - Recommended Method
```solidity
function sendEther(address payable _to, uint256 _amount) public {
    (bool success, bytes memory data) = _to.call{value: _amount}("");
    require(success, "Transfer failed");
}
```

#### 2. transfer() - Limited Gas
```solidity
function sendEther(address payable _to, uint256 _amount) public {
    _to.transfer(_amount); // Sends 2300 gas, throws on failure
}
```

#### 3. send() - Returns Boolean
```solidity
function sendEther(address payable _to, uint256 _amount) public returns (bool) {
    return _to.send(_amount); // Returns success, doesn't throw
}
```

## Security: Checks-Effects-Interactions Pattern

### The Critical Pattern
Always follow this order to prevent reentrancy attacks:

```solidity
function withdraw(uint256 _amount) public {
    // 1. CHECKS - Validate conditions
    require(balances[msg.sender] >= _amount, "Insufficient balance");

    // 2. EFFECTS - Update state variables
    balances[msg.sender] -= _amount;

    // 3. INTERACTIONS - External calls last
    (bool success, ) = payable(msg.sender).call{value: _amount}("");
    require(success, "Transfer failed");
}
```

### Why This Order Matters
```solidity
// VULNERABLE - External call before state update
function badWithdraw(uint256 _amount) public {
    (bool success, ) = payable(msg.sender).call{value: _amount}(""); // ❌ External call first
    require(success, "Transfer failed");
    balances[msg.sender] -= _amount; // ❌ State update after
}

// SAFE - State update before external call
function goodWithdraw(uint256 _amount) public {
    require(balances[msg.sender] >= _amount, "Insufficient balance"); // ✅ Check
    balances[msg.sender] -= _amount; // ✅ Effect
    (bool success, ) = payable(msg.sender).call{value: _amount}(""); // ✅ Interaction
    require(success, "Transfer failed");
}
```

## Understanding the Code

### ContractBalance Contract

Demonstrates comprehensive balance management:

```solidity
contract ContractBalance {
    mapping(address => uint256) public balances;

    // Receive ETH
    receive() external payable {
        balances[msg.sender] += msg.value;
        emit DepositReceived(msg.sender, msg.value, balances[msg.sender]);
    }

    // Secure withdrawal
    function withdraw() public {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "No balance to withdraw");

        // Checks-Effects-Interactions pattern
        balances[msg.sender] = 0; // Effect
        (bool success, ) = payable(msg.sender).call{value: amount}(""); // Interaction
        require(success, "Withdrawal failed");
    }
}
```

### Key Security Features:

#### Input Validation
```solidity
function depositWithMinimum(uint256 _minAmount) public payable {
    require(msg.value >= _minAmount, "Deposit below minimum");
    require(msg.value <= 10 ether, "Deposit above maximum");
    // Prevent dust transactions and excessive deposits
}
```

#### Withdrawal Limits
```solidity
function withdrawAmount(uint256 _amount) public {
    require(_amount <= MAX_WITHDRAWAL, "Withdrawal amount too large");
    require(
        block.timestamp >= withdrawalTimestamps[msg.sender] + WITHDRAWAL_COOLDOWN,
        "Withdrawal too frequent"
    );
    // Prevent large or frequent withdrawals
}
```

#### Emergency Functions
```solidity
function emergencyWithdraw() public {
    require(msg.sender == owner, "Only owner can emergency withdraw");
    // Allow owner to recover funds in emergency
}
```

### PaymentSplitter Contract

Shows how to split payments among multiple recipients:

```solidity
contract PaymentSplitter {
    address[] public recipients;
    uint256[] public shares;

    function release(address payable _recipient) public {
        uint256 totalBalance = address(this).balance + totalReleased;
        uint256 payment = (totalBalance * shares[recipientIndex]) / totalShares - released[_recipient];

        released[_recipient] += payment;
        (bool success, ) = _recipient.call{value: payment}("");
        require(success, "Payment failed");
    }
}
```

### Escrow Contract

Demonstrates secure transaction escrow:

```solidity
contract Escrow {
    enum State { Created, Funded, Completed, Refunded }

    function complete() public {
        require(msg.sender == buyer || msg.sender == arbiter, "Unauthorized");
        require(state == State.Funded, "Invalid state");

        state = State.Completed;
        uint256 payment = amount;
        amount = 0;

        (bool success, ) = payable(seller).call{value: payment}("");
        require(success, "Payment failed");
    }
}
```

## Try It Yourself

1. **Deploy ContractBalance Contract**
   - Send ETH directly to contract address (triggers `receive()`)
   - Call `deposit()` with ETH
   - Check balances with `getBalanceSummary()`
   - Test `withdraw()` function

2. **Test Security Features**
   - Try `withdrawAmount()` with large amounts
   - Test frequent withdrawals (cooldown)
   - Try `emergencyWithdraw()` as owner

3. **Deploy PaymentSplitter**
   - Create with multiple recipients and shares
   - Send ETH to contract
   - Call `release()` for each recipient

4. **Deploy Escrow**
   - Create escrow between buyer and seller
   - Fund the escrow
   - Complete or refund the transaction

## Common Patterns

### Pull Payment Pattern
```solidity
contract PullPayment {
    mapping(address => uint256) public payments;

    function asyncTransfer(address _dest, uint256 _amount) public {
        // Don't send immediately
        payments[_dest] += _amount;
    }

    function withdrawPayments() public {
        uint256 payment = payments[msg.sender];
        require(payment > 0, "No payment due");

        payments[msg.sender] = 0;
        (bool success, ) = payable(msg.sender).call{value: payment}("");
        require(success, "Payment failed");
    }
}
```

### Deposit Tracking
```solidity
contract DepositTracker {
    mapping(address => uint256) public deposits;
    uint256 public totalDeposits;

    function deposit() public payable {
        deposits[msg.sender] += msg.value;
        totalDeposits += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function getDepositInfo(address _user) public view returns (
        uint256 userDeposit,
        uint256 totalDeposits,
        uint256 contractBalance
    ) {
        return (deposits[_user], totalDeposits, address(this).balance);
    }
}
```

### Multi-Signature Withdrawals
```solidity
contract MultiSigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bool executed;
        uint256 approvals;
    }

    function submitTransaction(address _to, uint256 _value) public onlyOwner {
        // Create transaction
        // Require multiple approvals before execution
    }
}
```

## Security Best Practices

### 1. **Always Use Checks-Effects-Interactions**
```solidity
function safeWithdraw(uint256 _amount) public {
    // Checks
    require(balances[msg.sender] >= _amount, "Insufficient balance");

    // Effects
    balances[msg.sender] -= _amount;
    totalWithdrawn += _amount;

    // Interactions
    (bool success, ) = payable(msg.sender).call{value: _amount}("");
    require(success, "Transfer failed");
}
```

### 2. **Handle Transfer Failures**
```solidity
function robustTransfer(address payable _to, uint256 _amount) public returns (bool) {
    (bool success, bytes memory data) = _to.call{value: _amount}("");

    if (!success) {
        // Handle failure - maybe revert or log
        emit TransferFailed(_to, _amount, data);
        return false;
    }

    emit TransferSuccessful(_to, _amount);
    return true;
}
```

### 3. **Prevent Reentrancy**
```solidity
contract SecureContract {
    bool private locked;

    modifier noReentrancy() {
        require(!locked, "Reentrant call");
        locked = true;
        _;
        locked = false;
    }

    function withdraw() public noReentrancy {
        // Safe from reentrancy
    }
}
```

### 4. **Validate Recipients**
```solidity
function sendToUser(address payable _user, uint256 _amount) public {
    require(_user != address(0), "Invalid address");
    require(_user != address(this), "Cannot send to self");
    require(_user.code.length == 0, "Cannot send to contract"); // Optional

    (bool success, ) = _user.call{value: _amount}("");
    require(success, "Transfer failed");
}
```

### 5. **Use Pull Over Push**
```solidity
// Push pattern (less safe)
function pushPayment(address payable _user, uint256 _amount) public {
    _user.transfer(_amount); // What if user rejects?
}

// Pull pattern (safer)
function approvePayment(address _user, uint256 _amount) public {
    pendingPayments[_user] += _amount;
}

function claimPayment() public {
    uint256 amount = pendingPayments[msg.sender];
    require(amount > 0, "No payment pending");

    pendingPayments[msg.sender] = 0;
    (bool success, ) = payable(msg.sender).call{value: amount}("");
    require(success, "Payment failed");
}
```

## Gas Considerations

| Method | Gas Cost | Safety | Use Case |
|--------|----------|--------|----------|
| `call{value: }("")` | Variable | High | General transfers |
| `transfer()` | 2300 gas | Medium | Simple transfers |
| `send()` | 2300 gas | Low | Non-critical transfers |
| `selfdestruct()` | Variable | High | Contract destruction |

## Common Mistakes

### 1. **Reentrancy Vulnerability**
```solidity
// VULNERABLE
function badWithdraw(uint256 _amount) public {
    require(balances[msg.sender] >= _amount);
    (bool success, ) = msg.sender.call{value: _amount}(""); // Attacker can re-enter
    require(success);
    balances[msg.sender] -= _amount; // State changed after external call
}
```

### 2. **Insufficient Gas for Transfer**
```solidity
function badTransfer(address payable _to, uint256 _amount) public {
    _to.transfer(_amount); // Only 2300 gas - may fail if recipient is contract
}

// BETTER
function goodTransfer(address payable _to, uint256 _amount) public {
    (bool success, ) = _to.call{value: _amount}(""); // More gas available
    require(success, "Transfer failed");
}
```

### 3. **Not Checking Transfer Success**
```solidity
function badSend(address payable _to, uint256 _amount) public {
    _to.send(_amount); // Ignores return value - transfer may fail silently
}

// BETTER
function goodSend(address payable _to, uint256 _amount) public {
    bool success = _to.send(_amount);
    if (!success) {
        // Handle failure
        revert("Transfer failed");
    }
}
```

### 4. **Self-Destruction Without Checks**
```solidity
function badDestroy() public {
    selfdestruct(payable(msg.sender)); // Anyone can destroy!
}

// BETTER
function goodDestroy() public {
    require(msg.sender == owner, "Only owner can destroy");
    require(address(this).balance == 0, "Contract has balance");
    selfdestruct(payable(owner));
}
```

### 5. **Floating Point Calculations**
```solidity
// PROBLEMATIC: Integer division
function badSplit(uint256 _total, uint256 _parts) public pure returns (uint256) {
    return _total / _parts; // May lose precision
}

// BETTER: Careful division
function goodSplit(uint256 _total, uint256 _parts) public pure returns (uint256[] memory) {
    uint256 baseAmount = _total / _parts;
    uint256 remainder = _total % _parts;

    uint256[] memory amounts = new uint256[](_parts);
    for (uint256 i = 0; i < _parts; i++) {
        amounts[i] = baseAmount + (i < remainder ? 1 : 0);
    }

    return amounts;
}
```

## Testing Balance Operations

### Unit Tests
```solidity
function testDeposit() public {
    uint256 initialBalance = address(this).balance;
    deposit{value: 1 ether}();
    assert(address(this).balance == initialBalance + 1 ether);
    assert(balances[msg.sender] == 1 ether);
}

function testWithdraw() public {
    deposit{value: 1 ether}();
    uint256 initialBalance = address(this).balance;

    withdraw();

    assert(address(this).balance == initialBalance - 1 ether);
    assert(balances[msg.sender] == 0);
}
```

### Integration Tests
```solidity
function testFullFlow() public {
    // Multiple users deposit
    address user1 = address(0x1);
    address user2 = address(0x2);

    vm.deal(user1, 2 ether);
    vm.deal(user2, 3 ether);

    vm.prank(user1);
    deposit{value: 2 ether}();

    vm.prank(user2);
    deposit{value: 3 ether}();

    // Check totals
    assert(address(this).balance == 5 ether);
    assert(balances[user1] == 2 ether);
    assert(balances[user2] == 3 ether);

    // Withdrawals
    vm.prank(user1);
    withdraw();
    assert(address(this).balance == 3 ether);
}
```

## Advanced Patterns

### Dutch Auction
```solidity
contract DutchAuction {
    uint256 public startPrice;
    uint256 public endPrice;
    uint256 public auctionEnd;
    address public winner;

    function bid() public payable {
        require(block.timestamp <= auctionEnd, "Auction ended");
        require(winner == address(0), "Auction has winner");

        uint256 currentPrice = getCurrentPrice();
        require(msg.value >= currentPrice, "Bid too low");

        winner = msg.sender;
        // Return excess payment
        if (msg.value > currentPrice) {
            (bool success, ) = payable(msg.sender).call{value: msg.value - currentPrice}("");
            require(success, "Refund failed");
        }
    }
}
```

### Staking Contract
```solidity
contract StakingContract {
    mapping(address => uint256) public stakedBalances;
    mapping(address => uint256) public stakeTimestamps;
    uint256 public totalStaked;

    function stake() public payable {
        require(msg.value > 0, "Cannot stake 0");

        stakedBalances[msg.sender] += msg.value;
        stakeTimestamps[msg.sender] = block.timestamp;
        totalStaked += msg.value;
    }

    function unstake(uint256 _amount) public {
        require(stakedBalances[msg.sender] >= _amount, "Insufficient stake");
        require(block.timestamp >= stakeTimestamps[msg.sender] + 30 days, "Staking period not met");

        stakedBalances[msg.sender] -= _amount;
        totalStaked -= _amount;

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Unstake failed");
    }
}
```

## Summary

Contract balance management is critical for secure dApps:

- **Always use Checks-Effects-Interactions pattern**
- **Prefer `call()` over `transfer()` or `send()`**
- **Validate all inputs and recipients**
- **Use pull payments when possible**
- **Implement proper access controls**
- **Test extensively with different scenarios**

Remember: ETH operations are irreversible - security is paramount!

Happy coding!
