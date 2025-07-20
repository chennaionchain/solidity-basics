# 09 - Conditionals in Solidity

## What Are Conditionals?

Conditionals are control structures that allow your contract to make decisions based on certain conditions. They execute different code paths depending on whether conditions are true or false.

## If-Else Statements

### Basic If Statement
```solidity
function checkPositive(int256 number) public pure returns (bool) {
    if (number > 0) {
        return true;
    }
    return false;
}
```

### If-Else Statement
```solidity
function evenOrOdd(uint256 number) public pure returns (string memory) {
    if (number % 2 == 0) {
        return "even";
    } else {
        return "odd";
    }
}
```

### If-Else If-Else Chain
```solidity
function getGrade(uint256 score) public pure returns (string memory) {
    if (score >= 90) {
        return "A";
    } else if (score >= 80) {
        return "B";
    } else if (score >= 70) {
        return "C";
    } else {
        return "F";
    }
}
```

## Ternary Operator

### Basic Ternary
```solidity
function max(uint256 a, uint256 b) public pure returns (uint256) {
    return a > b ? a : b;
}
```

### Nested Ternary (Use Sparingly)
```solidity
function getStatus(uint256 score) public pure returns (string memory) {
    return score >= 80 ? "Pass" : score >= 60 ? "Retake" : "Fail";
}
```

## Complex Conditional Logic

### Multiple Conditions with AND/OR
```solidity
function canWithdraw(address user, uint256 amount) public view returns (bool) {
    bool hasBalance = balances[user] >= amount;
    bool isActive = contractActive && userActive[user];
    bool withinLimit = amount <= dailyLimit;

    return hasBalance && isActive && withinLimit;
}
```

### Nested If Statements
```solidity
function processTransaction(uint256 amount, address user) public {
    if (isContractActive()) {
        if (hasSufficientBalance(user, amount)) {
            if (isWithinLimits(amount, user)) {
                executeTransaction(amount, user);
            } else {
                revert("Amount exceeds limits");
            }
        } else {
            revert("Insufficient balance");
        }
    } else {
        revert("Contract is not active");
    }
}
```

## Understanding the Code

### ConditionalExamples Contract

Demonstrates all conditional patterns:

```solidity
contract ConditionalExamples {
    uint256 public balance;
    address public owner;
    bool public isActive;
    enum Status { Inactive, Active, Suspended, Closed }

    function validateTransaction(uint256 amount) public view returns (string memory) {
        if (!isActive) {
            return "Contract is not active";
        }

        if (contractStatus != Status.Active) {
            return "Contract status is not active";
        }

        if (amount == 0) {
            return "Amount cannot be zero";
        }

        if (amount > balance) {
            return "Insufficient balance";
        }

        if (amount > 100 ether) {
            if (msg.sender != owner) {
                return "Large transactions require owner approval";
            }
        }

        return "Transaction valid";
    }
}
```

### Key Examples:

#### Access Control with Conditionals
```solidity
function hasAccess(address user) public view returns (bool) {
    bool isOwner = user == owner;
    bool isActiveUser = userBalances[user] > 0;
    bool contractActive = isActive && contractStatus == Status.Active;

    if (isOwner && contractActive) {
        emit AccessGranted(user, "Owner access");
        return true;
    } else if (isActiveUser && contractActive && userBalances[user] >= 1 ether) {
        emit AccessGranted(user, "Active user with sufficient balance");
        return true;
    } else {
        emit AccessDenied(user, "Access requirements not met");
        return false;
    }
}
```

#### Business Logic with Multiple Conditions
```solidity
function withdraw(uint256 amount) public {
    require(userBalances[msg.sender] >= amount, "Insufficient user balance");
    require(balance >= amount, "Insufficient contract balance");
    require(isActive, "Contract is not active");

    if (msg.sender != owner) {
        require(amount <= 10 ether, "Non-owner withdrawal limit exceeded");
        require(transactionCount < 100, "Transaction limit reached");
    }

    // Execute withdrawal
    balance -= amount;
    userBalances[msg.sender] -= amount;
    emit Withdrawal(msg.sender, amount);
}
```

#### Fee Calculation with Complex Logic
```solidity
function calculateFee(uint256 amount, uint256 userType) public pure returns (uint256) {
    uint256 baseFee;

    // Determine base fee based on amount
    if (amount > 100 ether) {
        baseFee = amount / 100; // 1% for large amounts
    } else if (amount > 10 ether) {
        baseFee = amount / 200; // 0.5% for medium amounts
    } else {
        baseFee = amount / 1000; // 0.1% for small amounts
    }

    // Apply discount based on user type
    if (userType == 2) { // VIP
        baseFee = baseFee * 50 / 100; // 50% discount
    } else if (userType == 1) { // Premium
        baseFee = baseFee * 75 / 100; // 25% discount
    }

    return baseFee;
}
```

### AdvancedConditionals Contract

Shows advanced patterns:

```solidity
function hasPermission(address user, Operation operation) public view returns (bool) {
    Permission userPerm = Permission(permissions[user]);

    if (operation == Operation.Read) {
        return userPerm >= Permission.Read;
    } else if (operation == Operation.Create || operation == Operation.Update) {
        return userPerm >= Permission.Write;
    } else if (operation == Operation.Delete) {
        return userPerm == Permission.Admin;
    }

    return false;
}
```

## Try It Yourself

1. **Deploy ConditionalExamples Contract**
   - Test basic conditionals: `isPositive(-5)`, `evenOrOdd(7)`, `calculateGrade(85)`
   - Try ternary operators: `max(10, 20)`, `abs(-15)`, `boolToString(true)`
   - Test complex logic: `deposit(1 ether)`, `withdraw(0.5 ether)`

2. **Access Control**
   - Try `hasAccess(yourAddress)` with different balances
   - Test `validateTransaction()` with various amounts

3. **Business Logic**
   - Test `calculateFee()` with different amounts and user types
   - Try `processPayment()` with various scenarios

4. **Advanced Patterns**
   - Deploy AdvancedConditionals and test permission logic
   - Try `validateBusinessRules()` with different parameters

## Conditional Best Practices

### 1. **Use Require for Input Validation**
```solidity
function deposit(uint256 amount) public {
    require(amount > 0, "Amount must be positive");
    require(amount <= maxDeposit, "Amount exceeds maximum");
    require(isActive, "Contract not active");
    // ... rest of function
}
```

### 2. **Early Returns for Clarity**
```solidity
function getAccessLevel(address user) public view returns (uint256) {
    if (user == owner) return 2; // Admin
    if (!isActive) return 0;     // No access
    if (balances[user] > 0) return 1; // User
    return 0; // Default
}
```

### 3. **Avoid Deep Nesting**
```solidity
// Bad: Deep nesting
function badFunction() public {
    if (condition1) {
        if (condition2) {
            if (condition3) {
                // Deep nesting - hard to read
            }
        }
    }
}

// Good: Early returns or guard clauses
function goodFunction() public {
    if (!condition1) return;
    if (!condition2) return;
    if (!condition3) return;
    // Main logic here
}
```

### 4. **Use Enums for State**
```solidity
enum Status { Inactive, Active, Suspended }

Status public contractStatus;

function updateStatus(Status newStatus) public {
    if (contractStatus == Status.Suspended) {
        require(newStatus == Status.Active, "Can only reactivate from suspended");
    }
    contractStatus = newStatus;
}
```

### 5. **Consistent Error Messages**
```solidity
// Good: Clear, specific error messages
require(amount > 0, "Deposit amount must be positive");
require(balances[msg.sender] >= amount, "Insufficient balance");

// Bad: Generic or unclear messages
require(amount > 0, "Error");
require(balances[msg.sender] >= amount, "Not enough");
```

## Common Mistakes

### 1. **Assignment vs Comparison**
```solidity
function badFunction(uint256 x) public {
    if (x = 5) { // Wrong! Assignment, not comparison
        // This will always be true
    }
}

function goodFunction(uint256 x) public {
    if (x == 5) { // Correct! Comparison
        // Only true when x equals 5
    }
}
```

### 2. **Floating Point Comparison**
```solidity
// Wrong: Direct comparison of division results
function badComparison(uint256 a, uint256 b) public pure returns (bool) {
    return a / b > 1; // Can have precision issues
}

// Better: Compare multiplied values
function goodComparison(uint256 a, uint256 b) public pure returns (bool) {
    return a > b; // Compare before division
}
```

### 3. **Integer Overflow in Conditions**
```solidity
function riskyCondition(uint256 a, uint256 b) public pure returns (bool) {
    // Could overflow in Solidity < 0.8.0
    return a + b > 1000;
}

// Safe version
function safeCondition(uint256 a, uint256 b) public pure returns (bool) {
    return a > 1000 - b; // Rearrange to avoid overflow
}
```

### 4. **Missing Require Statements**
```solidity
function vulnerableFunction(uint256 amount) public {
    // Missing validation!
    balances[msg.sender] -= amount; // Could underflow
    balances[recipient] += amount;
}
```

### 5. **Reverting in Loops**
```solidity
function badLoop(uint256[] memory data) public {
    for (uint256 i = 0; i < data.length; i++) {
        if (data[i] == 0) {
            revert("Zero value found"); // Reverts entire transaction
        }
    }
}

// Better: Return early or collect errors
function goodLoop(uint256[] memory data) public pure returns (bool allValid) {
    for (uint256 i = 0; i < data.length; i++) {
        if (data[i] == 0) {
            return false; // Early return
        }
    }
    return true;
}
```

## Require vs Assert vs If-Then-Revert

| Method | Use Case | Gas Refund | When to Use |
|--------|----------|------------|-------------|
| **require** | Input validation, external conditions | Yes | User inputs, external calls |
| **assert** | Internal invariants | No | Bugs that should never happen |
| **if-revert** | Complex conditions | Yes | Business logic validation |

```solidity
function examples(uint256 amount, address user) public {
    // require: for user inputs
    require(amount > 0, "Amount must be positive");
    require(user != address(0), "Invalid user");

    // assert: for internal consistency (should never fail)
    assert(totalSupply >= amount); // Should always be true

    // if-revert: for complex business logic
    if (amount > maxLimit && user != owner) {
        revert("Amount exceeds limit for non-owner");
    }
}
```

## Conditional Patterns

### Guard Clauses
```solidity
function guardedFunction(address user, uint256 amount) public {
    if (user == address(0)) revert("Invalid user");
    if (amount == 0) revert("Amount cannot be zero");
    if (!isActive) revert("Contract not active");

    // Main logic here - all preconditions checked
    processTransaction(user, amount);
}
```

### State Machine Pattern
```solidity
enum State { Created, Active, Paused, Closed }

function transition(State current, State next) public pure returns (bool) {
    if (current == State.Created && next == State.Active) return true;
    if (current == State.Active && next == State.Paused) return true;
    if (current == State.Paused && next == State.Active) return true;
    if (current == State.Active && next == State.Closed) return true;

    return false; // Invalid transition
}
```

## What's Next?

In the next lesson, we'll explore **storage locations** - understanding where data is stored in Solidity (storage, memory, calldata)!

Happy coding!
