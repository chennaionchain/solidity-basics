// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ConditionalExamples
 * @notice Comprehensive demonstration of conditional statements in Solidity
 * @dev Shows if-else, ternary operators, and complex conditional logic
 */
contract ConditionalExamples {
    // State variables
    uint256 public balance;
    address public owner;
    bool public isActive;
    uint256 public transactionCount;
    mapping(address => uint256) public userBalances;

    // Enums for status
    enum Status { Inactive, Active, Suspended, Closed }
    Status public contractStatus;

    // Events
    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);
    event StatusChanged(Status oldStatus, Status newStatus);
    event AccessGranted(address user, string reason);
    event AccessDenied(address user, string reason);

    constructor() {
        owner = msg.sender;
        isActive = true;
        contractStatus = Status.Active;
        balance = 1000 ether; // Initial balance for demo
    }

    // ========== BASIC IF-ELSE STATEMENTS ==========

    /**
     * @notice Simple if statement - check positive number
     * @param number Number to check
     * @return true if positive, false otherwise
     */
    function isPositive(int256 number) public pure returns (bool) {
        if (number > 0) {
            return true;
        }
        return false;
    }

    /**
     * @notice If-else statement - check even or odd
     * @param number Number to check
     * @return "even" or "odd"
     */
    function evenOrOdd(uint256 number) public pure returns (string memory) {
        if (number % 2 == 0) {
            return "even";
        } else {
            return "odd";
        }
    }

    /**
     * @notice If-else if-else chain - grade calculator
     * @param score Score to grade (0-100)
     * @return Grade letter
     */
    function calculateGrade(uint256 score) public pure returns (string memory) {
        require(score <= 100, "Score must be <= 100");

        if (score >= 90) {
            return "A";
        } else if (score >= 80) {
            return "B";
        } else if (score >= 70) {
            return "C";
        } else if (score >= 60) {
            return "D";
        } else {
            return "F";
        }
    }

    // ========== TERNARY OPERATOR ==========

    /**
     * @notice Ternary operator - maximum of two numbers
     * @param a First number
     * @param b Second number
     * @return Maximum value
     */
    function max(uint256 a, uint256 b) public pure returns (uint256) {
        return a > b ? a : b;
    }

    /**
     * @notice Ternary operator - absolute value
     * @param number Number to get absolute value of
     * @return Absolute value
     */
    function abs(int256 number) public pure returns (uint256) {
        return number >= 0 ? uint256(number) : uint256(-number);
    }

    /**
     * @notice Ternary operator - boolean to string
     * @param value Boolean value
     * @return "true" or "false"
     */
    function boolToString(bool value) public pure returns (string memory) {
        return value ? "true" : "false";
    }

    // ========== COMPLEX CONDITIONAL LOGIC ==========

    /**
     * @notice Complex condition - access control
     * @param user Address to check
     * @return true if access granted
     */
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

    /**
     * @notice Nested if statements - transaction validation
     * @param amount Transaction amount
     * @return Validation result
     */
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

    // ========== PRACTICAL EXAMPLES ==========

    /**
     * @notice Deposit with validation
     * @param amount Amount to deposit
     */
    function deposit(uint256 amount) public {
        require(amount > 0, "Deposit amount must be positive");
        require(amount <= 100 ether, "Deposit amount too large");
        require(isActive, "Contract is not active");

        // Update balances
        balance += amount;
        userBalances[msg.sender] += amount;
        transactionCount++;

        emit Deposit(msg.sender, amount);
    }

    /**
     * @notice Withdrawal with multiple conditions
     * @param amount Amount to withdraw
     */
    function withdraw(uint256 amount) public {
        // Validate user has sufficient balance
        require(userBalances[msg.sender] >= amount, "Insufficient user balance");

        // Validate contract has sufficient balance
        require(balance >= amount, "Insufficient contract balance");

        // Check contract status
        require(isActive, "Contract is not active");
        require(contractStatus == Status.Active, "Contract not in active status");

        // Owner can withdraw any amount, others limited
        if (msg.sender != owner) {
            require(amount <= 10 ether, "Non-owner withdrawal limit exceeded");
            require(transactionCount < 100, "Transaction limit reached");
        }

        // Execute withdrawal
        balance -= amount;
        userBalances[msg.sender] -= amount;
        transactionCount++;

        // Transfer ETH (in real contract, this would be payable)
        // payable(msg.sender).transfer(amount);

        emit Withdrawal(msg.sender, amount);
    }

    /**
     * @notice Update contract status with validation
     * @param newStatus New status to set
     */
    function updateStatus(Status newStatus) public {
        require(msg.sender == owner, "Only owner can update status");

        Status oldStatus = contractStatus;

        // Validate status transition
        if (contractStatus == Status.Closed) {
            revert("Cannot change status from Closed");
        }

        if (newStatus == Status.Closed) {
            require(balance == 0, "Cannot close contract with remaining balance");
        }

        if (newStatus == Status.Suspended) {
            require(contractStatus == Status.Active, "Can only suspend from Active status");
        }

        contractStatus = newStatus;
        emit StatusChanged(oldStatus, newStatus);
    }

    /**
     * @notice Emergency stop with confirmation
     * @param confirmation Must be "CONFIRM" to proceed
     */
    function emergencyStop(string memory confirmation) public {
        require(msg.sender == owner, "Only owner can stop contract");

        if (keccak256(abi.encodePacked(confirmation)) == keccak256(abi.encodePacked("CONFIRM"))) {
            isActive = false;
            contractStatus = Status.Suspended;
            emit StatusChanged(Status.Active, Status.Suspended);
        } else {
            revert("Confirmation required for emergency stop");
        }
    }

    // ========== CONDITIONAL RETURN PATTERNS ==========

    /**
     * @notice Early return pattern - validate and return early
     * @param user User to check
     * @return Access level (0=none, 1=user, 2=admin)
     */
    function getAccessLevel(address user) public view returns (uint256) {
        if (user == owner) {
            return 2; // Admin level
        }

        if (!isActive) {
            return 0; // No access if contract inactive
        }

        if (userBalances[user] > 0) {
            return 1; // User level
        }

        return 0; // No access
    }

    /**
     * @notice Conditional assignment with ternary
     * @param value Input value
     * @return Processed value
     */
    function processValue(uint256 value) public pure returns (uint256) {
        // Multiple ternary operators
        uint256 result = value > 1000 ? value * 2 :
                        value > 100 ? value + 100 :
                        value > 10 ? value * 10 : value;

        return result;
    }

    /**
     * @notice Complex business logic with conditionals
     * @param amount Transaction amount
     * @param userType Type of user (0=regular, 1=premium, 2=vip)
     * @return Fee amount
     */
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
        // Regular users pay full fee

        return baseFee;
    }

    // ========== REQUIRE STATEMENTS (CONDITIONAL REVERTS) ==========

    /**
     * @notice Function with multiple require statements
     * @param amount Amount to process
     * @param recipient Recipient address
     */
    function processPayment(uint256 amount, address recipient) public {
        require(isActive, "Contract is not active");
        require(amount > 0, "Amount must be positive");
        require(amount <= balance, "Insufficient balance");
        require(recipient != address(0), "Invalid recipient");
        require(recipient != address(this), "Cannot send to contract itself");

        if (msg.sender != owner) {
            require(amount <= 5 ether, "Non-owner limit exceeded");
            require(userBalances[msg.sender] >= amount, "Insufficient user balance");
            userBalances[msg.sender] -= amount;
        }

        balance -= amount;
        userBalances[recipient] += amount;

        emit Deposit(recipient, amount);
    }

    /**
     * @notice Assert vs Require demonstration
     * @param value Value to validate
     */
    function validateWithAssert(uint256 value) public pure returns (bool) {
        // Require: for user inputs and external conditions
        require(value > 0, "Value must be positive");

        // Assert: for internal invariants (should never fail)
        assert(value != type(uint256).max); // This should never happen

        return true;
    }

    // ========== VIEW FUNCTIONS WITH CONDITIONALS ==========

    /**
     * @notice Get contract summary based on conditions
     * @return Summary string
     */
    function getContractSummary() public view returns (string memory) {
        if (!isActive) {
            return "Contract is inactive";
        }

        if (contractStatus == Status.Suspended) {
            return "Contract is suspended";
        }

        if (balance == 0) {
            return "Contract has no balance";
        }

        if (transactionCount == 0) {
            return "No transactions yet";
        }

        return string(abi.encodePacked(
            "Active contract with ",
            uintToString(balance / 1 ether),
            " ETH and ",
            uintToString(transactionCount),
            " transactions"
        ));
    }

    /**
     * @notice Helper function to convert uint to string
     * @param value Value to convert
     * @return String representation
     */
    function uintToString(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }

        uint256 temp = value;
        uint256 digits;

        while (temp != 0) {
            digits++;
            temp /= 10;
        }

        bytes memory buffer = new bytes(digits);

        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }

        return string(buffer);
    }
}

/**
 * @title AdvancedConditionals
 * @notice Advanced conditional patterns and best practices
 */
contract AdvancedConditionals {
    uint256[] public data;
    mapping(address => uint256) public permissions;

    enum Permission { None, Read, Write, Admin }
    enum Operation { Create, Read, Update, Delete }

    /**
     * @notice Check permissions with complex logic
     * @param user User address
     * @param operation Operation to check
     * @return true if permitted
     */
    function hasPermission(address user, Operation operation) public view returns (bool) {
        Permission userPerm = Permission(permissions[user]);

        // Complex permission logic
        if (operation == Operation.Read) {
            return userPerm >= Permission.Read;
        } else if (operation == Operation.Create || operation == Operation.Update) {
            return userPerm >= Permission.Write;
        } else if (operation == Operation.Delete) {
            return userPerm == Permission.Admin;
        }

        return false;
    }

    /**
     * @notice Conditional data processing
     * @param threshold Threshold value
     * @return Processed results
     */
    function conditionalProcessing(uint256 threshold) public view returns (
        uint256 aboveThreshold,
        uint256 belowThreshold,
        uint256 equalToThreshold
    ) {
        for (uint256 i = 0; i < data.length; i++) {
            uint256 value = data[i];

            if (value > threshold) {
                aboveThreshold++;
            } else if (value < threshold) {
                belowThreshold++;
            } else {
                equalToThreshold++;
            }
        }
    }

    /**
     * @notice Business rule validation
     * @param amount Transaction amount
     * @param userType User type
     * @param isWhitelisted Whether user is whitelisted
     * @return Validation result and reason
     */
    function validateBusinessRules(
        uint256 amount,
        uint256 userType,
        bool isWhitelisted
    ) public pure returns (bool valid, string memory reason) {

        // Rule 1: Amount limits
        if (amount == 0) {
            return (false, "Amount cannot be zero");
        }

        if (amount > 1000 ether) {
            return (false, "Amount exceeds maximum limit");
        }

        // Rule 2: User type restrictions
        if (userType == 0) { // Basic user
            if (amount > 1 ether) {
                return (false, "Basic users limited to 1 ETH");
            }
        } else if (userType == 1) { // Premium user
            if (amount > 10 ether && !isWhitelisted) {
                return (false, "Premium users need whitelist for large amounts");
            }
        }
        // VIP users (type 2) have no restrictions

        // Rule 3: Business hours (example)
        uint256 hour = (block.timestamp / 3600) % 24;
        if (hour < 9 || hour > 17) {
            return (false, "Transactions only allowed 9 AM - 5 PM");
        }

        return (true, "All rules passed");
    }
}
