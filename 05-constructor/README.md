# 05 - Constructors in Solidity

## What Are Constructors?

Constructors are special functions that run **only once** when a smart contract is deployed to the blockchain. They're used to initialize the contract's state variables and set up the initial configuration.

## Key Characteristics

### 🔧 **Runs Only Once**
- Executed automatically during contract deployment
- Cannot be called manually after deployment
- Sets the initial state of the contract

### 📝 **No Return Value**
- Constructors don't return values
- Don't include a `return` statement

### ⚡ **Gas Costs**
- Constructor execution costs gas (paid by deployer)
- Gas cost depends on what the constructor does

## Constructor Syntax

### Basic Constructor
```solidity
contract MyContract {
    uint256 public value;

    constructor() {
        value = 100;  // Initialize state
    }
}
```

### Constructor with Parameters
```solidity
contract MyContract {
    string public name;
    uint256 public age;

    constructor(string memory _name, uint256 _age) {
        name = _name;
        age = _age;
    }
}
```

## Understanding the Code

### ConstructorExamples Contract

This contract demonstrates:
1. **Parameterized constructor** - Takes name and age
2. **Input validation** - Ensures valid inputs
3. **State initialization** - Sets all initial values
4. **Event emission** - Logs the initialization

```solidity
constructor(string memory _name, uint256 _age) {
    require(bytes(_name).length > 0, "Name cannot be empty");
    require(_age > 0 && _age < 150, "Invalid age");

    name = _name;
    age = _age;
    owner = msg.sender;
    creationTime = block.timestamp;
    initialized = true;

    emit ContractInitialized(_name, _age, owner);
}
```

### ConstructorWithDefaults Contract

Shows how to provide default values:

```solidity
// Default constructor
constructor() {
    greeting = "Welcome to our dApp!";
    maxUsers = 1000;
    isActive = true;
}

// Parameterized constructor (same name, different parameters)
constructor(string memory _greeting, uint256 _maxUsers, bool _isActive) {
    greeting = _greeting;
    maxUsers = _maxUsers;
    isActive = _isActive;
}
```

**Note**: Solidity allows multiple constructors with different parameter signatures (function overloading).

### ConstructorWithValidation Contract

Demonstrates comprehensive input validation:

```solidity
constructor(
    address _admin,
    uint256 _minInvestment,
    uint256 _maxInvestment,
    uint256 _duration
) {
    // Validate admin address
    require(_admin != address(0), "Admin cannot be zero address");

    // Validate investment amounts
    require(_minInvestment > 0, "Min investment must be > 0");
    require(_maxInvestment > _minInvestment, "Max investment must be > min investment");

    // Validate duration (between 1 day and 1 year)
    require(_duration >= 1 days, "Duration must be at least 1 day");
    require(_duration <= 365 days, "Duration cannot exceed 1 year");
    // ... rest of initialization
}
```

### ConstructorInheritance Contract

Shows how derived contracts call parent constructors:

```solidity
// Parent contract with constructor
contract BaseContract {
    constructor() {
        // Parent initialization
    }

    constructor(address _owner) {
        // Parent initialization with parameter
    }
}

// Derived contract calling parent constructor
contract DerivedContract is BaseContract {
    // Calls parent constructor with no parameters
    constructor(string memory _name) BaseContract() {
        // Child initialization
    }

    // Calls parent constructor with parameter
    constructor(string memory _name, address _owner) BaseContract(_owner) {
        // Child initialization
    }
}
```

## Constructor Best Practices

### 1. **Input Validation**
Always validate constructor parameters:
```solidity
constructor(address _admin, uint256 _amount) {
    require(_admin != address(0), "Invalid admin address");
    require(_amount > 0, "Amount must be positive");
    // ...
}
```

### 2. **Reasonable Limits**
Set reasonable bounds to prevent abuse:
```solidity
require(_duration >= 1 days && _duration <= 365 days, "Invalid duration");
// Instead of no bounds checking
```

### 3. **Initialize All State**
Set all state variables to meaningful initial values:
```solidity
constructor() {
    owner = msg.sender;
    createdAt = block.timestamp;
    isActive = true;
    // Don't leave variables uninitialized
}
```

### 4. **Emit Events**
Log important initialization data:
```solidity
event ContractInitialized(address owner, uint256 initialValue);

constructor(uint256 _initialValue) {
    // ... initialization
    emit ContractInitialized(msg.sender, _initialValue);
}
```

### 5. **Gas Efficiency**
Keep constructors simple to minimize deployment costs:
```solidity
// Good: Simple initialization
constructor() {
    owner = msg.sender;
}

// Avoid: Complex computations
constructor() {
    // Don't do heavy computations here
    for(uint256 i = 0; i < 1000; i++) {
        // Expensive operations
    }
}
```

## Try It Yourself

1. **Deploy ConstructorExamples**
   - Provide a name and age when deploying
   - Check the initial values using getter functions
   - Try updating name and age

2. **Deploy ConstructorWithDefaults**
   - Try both constructor versions (with and without parameters)
   - See how defaults are applied

3. **Deploy ConstructorWithValidation**
   - Try invalid parameters to see validation in action
   - Test the `isValidInvestment()` function

4. **Deploy ConstructorInheritance**
   - Try both derived contract constructors
   - See how parent initialization works

## Common Mistakes

### 1. **Missing Constructor**
```solidity
contract MyContract {
    uint256 public value;
    // No constructor - value remains 0
}
```
**Fix**: Always initialize important state variables.

### 2. **No Input Validation**
```solidity
constructor(address _admin) {
    admin = _admin;  // What if _admin is address(0)?
}
```
**Fix**: Always validate inputs.

### 3. **Complex Constructors**
```solidity
constructor() {
    // Don't do this - too expensive for deployment
    for(uint256 i = 0; i < array.length; i++) {
        complexCalculations();
    }
}
```
**Fix**: Keep constructors simple, move complex logic to separate functions.

### 4. **Forgetting Parent Constructor**
```solidity
contract Child is Parent {
    constructor() {
        // Forgot to call Parent constructor!
        // Parent state variables may be uninitialized
    }
}
```
**Fix**: Always call parent constructors when inheriting.

## Constructor vs Regular Functions

| Feature | Constructor | Regular Function |
|---------|-------------|------------------|
| **When called** | Only during deployment | Anytime after deployment |
| **How many times** | Once | Multiple times |
| **Gas payment** | Paid by deployer | Paid by caller |
| **Return value** | None | Can return values |
| **Visibility** | None (automatic) | public/private/external/internal |

## What's Next?

In the next lesson, we'll explore **data types** in Solidity - the building blocks of all smart contract data!

Happy coding!
