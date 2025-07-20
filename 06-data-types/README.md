# 06 - Data Types in Solidity

## What Are Data Types?

Data types define what kind of data a variable can hold. Solidity has two main categories of data types:

1. **Value Types** - Stored directly in memory, copied when assigned
2. **Reference Types** - Store references to data, more complex structures

## Value Types

### Boolean (`bool`)
- Stores `true` or `false`
- Default value: `false`
- Uses 1 byte of storage

```solidity
bool public isActive = true;
bool public isComplete;  // false by default

// Boolean operations
bool result = isActive && isComplete;  // AND
bool either = isActive || isComplete;  // OR
bool opposite = !isActive;             // NOT
```

### Integers (`uint` and `int`)
- **Unsigned integers** (`uint`): Only positive numbers
- **Signed integers** (`int`): Positive and negative numbers
- Default value: `0`
- Available sizes: `uint8`, `uint16`, `uint32`, ..., `uint256`

```solidity
uint8 public smallNumber;     // 0 to 255
uint256 public bigNumber;     // 0 to 2^256-1
int8 public negativeNumber;   // -128 to 127
int256 public signedNumber;   // -2^255 to 2^255-1

// Arithmetic operations
uint256 sum = a + b;
uint256 difference = a - b;
uint256 product = a * b;
uint256 quotient = a / b;  // Careful: integer division!
uint256 remainder = a % b;
```

### Address Types
- **Regular address**: Holds Ethereum addresses
- **Payable address**: Can receive Ether
- Size: 20 bytes (160 bits)
- Default value: `address(0)` (zero address)

```solidity
address public owner;
address payable public recipient;

// Address operations
owner = msg.sender;                    // Get caller address
address contractAddr = address(this);  // Get contract address

// Payable address operations
recipient.transfer(1 ether);           // Send Ether (throws on failure)
(bool success,) = recipient.call{value: 1 ether}(""); // Send Ether (returns success)
```

### Fixed-Size Byte Arrays (`bytes1` to `bytes32`)
- Fixed size byte arrays
- `bytes1` = 1 byte, `bytes32` = 32 bytes
- Default value: All zeros

```solidity
bytes1 public singleByte = 0x41;        // 'A' in hex
bytes32 public data = "Hello, Solidity!"; // Padded to 32 bytes

// Byte operations
uint256 length = data.length;           // Always returns the fixed size
bytes1 firstByte = bytes1(data);        // Extract first byte
```

### Enums
- User-defined types with a set of named values
- Default value: First enum value (index 0)
- Internally stored as `uint8`

```solidity
enum Status { Pending, Active, Completed, Cancelled }

Status public currentStatus = Status.Pending;

// Enum operations
currentStatus = Status.Active;          // Set value
uint8 statusIndex = uint8(currentStatus); // Convert to uint8

// Check enum value
if (currentStatus == Status.Completed) {
    // Do something
}
```

## Reference Types

### Strings (`string`)
- Dynamic array of UTF-8 characters
- Stored in memory when used in functions
- Expensive operations (use bytes32 for fixed strings if possible)

```solidity
string public message = "Hello, World!";

// String operations
uint256 length = bytes(message).length;  // Get length
string memory combined = string(abi.encodePacked(str1, " ", str2)); // Concatenate
```

### Dynamic Arrays
- Arrays that can grow and shrink
- Stored in storage by default
- Expensive operations

```solidity
uint256[] public numbers;
address[] public addresses;

// Array operations
numbers.push(42);       // Add element
numbers.pop();          // Remove last element
uint256 length = numbers.length;     // Get length
uint256 first = numbers[0];          // Access element
numbers[0] = 100;       // Modify element
```

### Fixed Arrays
- Arrays with predetermined size
- More gas efficient than dynamic arrays

```solidity
uint256[5] public fixedNumbers = [1, 2, 3, 4, 5];
address[3] public fixedAddresses;

// Fixed array operations (same as dynamic, but no push/pop)
uint256 value = fixedNumbers[0];
fixedNumbers[0] = 100;
uint256 length = fixedNumbers.length;  // Always fixed size
```

### Structs
- Custom data structures
- Group related data together

```solidity
struct Person {
    string name;
    uint256 age;
    address wallet;
    bool isActive;
}

Person public defaultPerson;  // All fields initialized to defaults
Person[] public people;

// Struct operations
Person memory newPerson = Person({
    name: "Alice",
    age: 30,
    wallet: msg.sender,
    isActive: true
});

people.push(newPerson);
Person memory person = people[0];
```

### Mappings
- Key-value stores
- All keys exist, return default values if not set
- Cannot iterate over keys

```solidity
mapping(address => uint256) public balances;
mapping(address => Person) public addressToPerson;

// Mapping operations
balances[msg.sender] = 100;             // Set value
uint256 balance = balances[msg.sender]; // Get value (0 if not set)
delete balances[msg.sender];            // Reset to default
```

## Type Conversions

### Implicit Conversions (Safe)
```solidity
uint8 small = 255;
uint256 big = small;     // uint8 → uint256 (safe)

int8 negative = -10;
int256 signed = negative; // int8 → int256 (safe)

bytes1 single = 0xFF;
bytes32 fixed = single;   // bytes1 → bytes32 (pads with zeros)
```

### Explicit Conversions (Careful!)
```solidity
uint256 big = 1000;
uint8 small = uint8(big % 256);  // uint256 → uint8 (with modulo)

address addr = msg.sender;
uint256 addrInt = uint256(uint160(addr));  // address → uint256

uint256 number = 1000;
address addr2 = address(uint160(number));  // uint256 → address
```

## Understanding the Code

### DataTypes Contract
Demonstrates all value types with practical operations:

```solidity
contract DataTypes {
    // Boolean operations
    function toggleActive() public {
        isActive = !isActive;
    }

    // Integer operations with overflow protection
    function incrementSmallNumber() public {
        if (smallNumber < 255) {
            smallNumber++;
        }
    }

    // Enum operations
    enum Status { Pending, Active, Completed, Cancelled }
    function activate() public {
        currentStatus = Status.Active;
    }
}
```

### ReferenceTypes Contract
Shows complex data structures:

```solidity
contract ReferenceTypes {
    // Dynamic arrays
    uint256[] public numbers;

    // Structs
    struct Person {
        string name;
        uint256 age;
        address wallet;
        bool isActive;
    }

    // Mappings
    mapping(address => Person) public addressToPerson;
}
```

## Try It Yourself

1. **Deploy DataTypes Contract**
   - Test boolean operations (`toggleActive()`, `setComplete()`)
   - Try integer operations and see overflow protection
   - Test enum transitions (`activate()`, `complete()`, `cancel()`)
   - Experiment with address operations

2. **Deploy ReferenceTypes Contract**
   - Add numbers to the dynamic array
   - Create person structs and add them
   - Query data using different getter functions

3. **Test Type Conversions**
   - Try implicit conversions (safe)
   - Be careful with explicit conversions (can overflow)

## Data Type Best Practices

### 1. **Choose Appropriate Sizes**
```solidity
uint8 public smallNumber;    // If you know max is < 256
uint256 public bigNumber;    // For large numbers or tokens
```

### 2. **Use Enums for State**
```solidity
enum OrderStatus { Pending, Confirmed, Shipped, Delivered }
// Instead of uint8 with magic numbers
```

### 3. **Be Careful with Conversions**
```solidity
// Safe conversion
uint8 small = uint8(bigNumber % 256);

// Dangerous (can overflow silently in older Solidity)
uint8 small = uint8(bigNumber);
```

### 4. **Use Structs for Related Data**
```solidity
struct User {
    address wallet;
    uint256 balance;
    bool isActive;
    uint256 lastLogin;
}
// Instead of separate variables
```

### 5. **Mappings for Address Lookups**
```solidity
mapping(address => uint256) public balances;
// Efficient O(1) lookups
```

## Gas Considerations

| Data Type | Gas Cost | Use Case |
|-----------|----------|----------|
| `uint256` | Medium | General numbers, Ether amounts |
| `uint8` | Low | Small counters, flags |
| `bool` | Low | True/false flags |
| `address` | Medium | Wallet addresses |
| `string` | High | User-readable text |
| `bytes32` | Medium | Fixed-size data, hashes |
| `uint256[]` | High | Dynamic lists |
| `mapping` | Medium | Key-value lookups |

## Common Mistakes

### 1. **Integer Overflow/Underflow**
```solidity
uint8 number = 255;
number++;  // Overflow! Becomes 0 in older Solidity
```
**Fix**: Use Solidity ^0.8.0 (built-in overflow protection) or SafeMath.

### 2. **Wrong Array Declaration**
```solidity
uint256[5] memory array;  // Wrong: Fixed arrays can't be in memory
uint256[] memory array;   // Correct: Dynamic arrays can be in memory
```

### 3. **String Comparison**
```solidity
if (message == "hello") {}  // Wrong: Can't compare strings directly
```
**Fix**: Use `keccak256(abi.encodePacked(str1)) == keccak256(abi.encodePacked(str2))`

### 4. **Mapping Iteration**
```solidity
// Wrong: Can't iterate over mappings
for (uint256 i = 0; i < mapping.length; i++) {}

// Correct: Use arrays for iteration, mappings for lookup
address[] public userList;
mapping(address => User) public users;
```

### 5. **Address Zero Checks**
```solidity
require(userAddress != address(0), "Invalid address");
// Always check for zero address
```

## What's Next?

In the next lesson, we'll explore **arrays** in depth - fixed arrays, dynamic arrays, and array operations!

Happy coding!
