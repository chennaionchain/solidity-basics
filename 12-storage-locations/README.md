# 12 - Storage Locations in Solidity

## What Are Storage Locations?

In Solidity, data can be stored in different locations, each with different characteristics, gas costs, and lifetimes. Understanding these locations is crucial for writing efficient and correct smart contracts.

## The Three Data Locations

### Storage
- **Persistent**: Data survives between function calls
- **Expensive**: High gas costs for reads and writes
- **Default**: State variables are stored here
- **Location**: Blockchain storage

```solidity
contract Example {
    uint256 public storedData; // Storage by default

    function updateStorage(uint256 _value) public {
        storedData = _value; // ~20,000 gas
    }
}
```

### Memory
- **Temporary**: Data exists only during function execution
- **Cheap**: Low gas costs
- **Required**: For function parameters and local variables of reference types
- **Location**: RAM (temporary)

```solidity
function processData(uint256[] memory _data) public pure returns (uint256) {
    uint256[] memory tempArray = new uint256[](10); // Memory allocation
    // tempArray is discarded when function ends
    return tempArray.length;
}
```

### Calldata
- **Read-only**: Cannot be modified
- **Cheapest**: Minimal gas costs for reading
- **External only**: Used for function parameters in external functions
- **Location**: Function call data

```solidity
function externalFunction(uint256[] calldata _data) external pure returns (uint256) {
    return _data.length; // Read from calldata (~3 gas)
}
```

## Storage Operations

### State Variables (Storage)
```solidity
contract StorageExample {
    uint256 public number;           // Storage
    string public message;           // Storage
    uint256[] public numbers;        // Storage
    mapping(address => uint256) public balances; // Storage

    struct Person {
        string name;
        uint256 age;
    }
    Person public person;            // Storage

    function updateStorage(uint256 _number) public {
        number = _number;            // Modifies storage (~20,000 gas)
    }

    function addToArray(uint256 _value) public {
        numbers.push(_value);        // Modifies storage (~20,000+ gas)
    }
}
```

### Storage References
```solidity
function modifyStorageReference(uint256 _index, uint256 _value) public {
    // Create reference to storage array
    uint256[] storage arrayRef = numbers;

    // Modify through reference (affects storage)
    arrayRef[_index] = _value;
}

function modifyStructReference(uint256 _index, uint256 _newAge) public {
    // Create reference to storage struct
    Person storage personRef = people[_index];

    // Modify through reference
    personRef.age = _newAge;
}
```

## Memory Operations

### Memory Arrays
```solidity
function createMemoryArray(uint256 _size) public pure returns (uint256[] memory) {
    // Allocate memory array
    uint256[] memory tempArray = new uint256[](_size);

    // Fill array
    for (uint256 i = 0; i < _size; i++) {
        tempArray[i] = i + 1;
    }

    // Return memory array
    return tempArray;
}
```

### Memory Structs
```solidity
function createMemoryStruct() public pure returns (string memory) {
    // Create struct in memory
    Person memory tempPerson = Person({
        name: "Alice",
        age: 30
    });

    // Process and return
    return string(abi.encodePacked(
        "Name: ", tempPerson.name,
        ", Age: ", uintToString(tempPerson.age)
    ));
}
```

### Memory vs Storage Behavior
```solidity
function memoryVsStorage(bool _modifyStorage) public returns (string memory) {
    // Copy storage array to memory
    uint256[] memory memArray = storedArray;

    // Modify memory copy
    memArray[0] = 999; // Only affects memory copy

    if (_modifyStorage) {
        // Modify actual storage
        storedArray[0] = 999; // Affects storage
        return "Modified storage";
    }

    return "Memory modified, storage unchanged";
}
```

## Calldata Operations

### External Function Parameters
```solidity
function processCalldata(uint256[] calldata _data) public pure returns (uint256) {
    uint256 sum = 0;

    // Read from calldata (very gas efficient)
    for (uint256 i = 0; i < _data.length; i++) {
        sum += _data[i];
    }

    return sum;
}
```

### Multiple Calldata Parameters
```solidity
function processMultiple(
    uint256[] calldata _numbers,
    string calldata _message,
    address _user
) external pure returns (string memory) {
    // All parameters are in calldata
    // Very efficient for reading large amounts of data
    return string(abi.encodePacked(
        "User: ", addressToString(_user),
        ", Message: ", _message,
        ", Count: ", uintToString(_numbers.length)
    ));
}
```

## Understanding the Code

### StorageLocations Contract

Demonstrates all three data locations:

```solidity
contract StorageLocations {
    // Storage variables (persistent)
    uint256 public storedNumber;
    uint256[] public storedArray;

    function updateStoredNumber(uint256 _number) public {
        storedNumber = _number; // Modifies storage (~20,000 gas)
    }

    function createMemoryArray(uint256 _size) public pure returns (uint256[] memory) {
        uint256[] memory tempArray = new uint256[](_size); // Memory allocation
        return tempArray; // Returns memory array
    }

    function processCalldata(uint256[] calldata _data) public pure returns (uint256) {
        uint256 sum = 0;
        for (uint256 i = 0; i < _data.length; i++) {
            sum += _data[i]; // Read from calldata (~3 gas)
        }
        return sum;
    }
}
```

### Key Examples:

#### Storage Reference Operations
```solidity
function modifyStorageReference(uint256 _index, uint256 _value) public {
    uint256[] storage arrayRef = storedArray; // Reference to storage
    arrayRef[_index] = _value; // Modifies storage directly
}

function modifyStructReference(uint256 _index, uint256 _newAge) public {
    Person storage personRef = storedPeople[_index]; // Struct reference
    personRef.age = _newAge; // Modifies storage struct
}
```

#### Memory Processing
```solidity
function processInMemory(uint256[] memory _input) public pure returns (uint256) {
    uint256[] memory tempArray = new uint256[](_input.length);

    for (uint256 i = 0; i < _input.length; i++) {
        tempArray[i] = _input[i] * 2; // Process in memory
    }

    return tempArray[0]; // tempArray discarded after function
}
```

#### Batch Operations with Mixed Locations
```solidity
function batchUpdate(uint256[] memory _indices, uint256[] memory _values) public {
    // Validate in memory (cheap)
    for (uint256 i = 0; i < _indices.length; i++) {
        require(_indices[i] < storedArray.length, "Index out of bounds");
    }

    // Then modify storage (expensive)
    for (uint256 i = 0; i < _indices.length; i++) {
        storedArray[_indices[i]] = _values[i];
    }
}
```

### StorageOptimization Contract

Shows gas optimization techniques:

```solidity
contract StorageOptimization {
    // Packed storage (gas efficient)
    uint128 public a;  // Slot 0, first 16 bytes
    uint128 public b;  // Slot 0, last 16 bytes

    // Unpacked storage (less efficient)
    uint256 public x;  // Slot 1, entire 32 bytes
    uint256 public y;  // Slot 2, entire 32 bytes

    function updatePacked(uint128 _a, uint128 _b) public {
        a = _a;
        b = _b;
        // Only 1 storage slot modified
    }
}
```

## Try It Yourself

1. **Deploy StorageLocations Contract**
   - Test storage operations: `updateStoredNumber(100)`
   - Test memory operations: `createMemoryArray(5)`
   - Test calldata operations: Call `processCalldata([1,2,3,4,5])`

2. **Compare Gas Costs**
   - Call `storageOperation(42)` - expensive
   - Call `memoryOperation(42)` - cheap
   - Call `calldataOperation([1,2,3])` - very cheap

3. **Reference Operations**
   - Try `modifyStorageReference(0, 999)`
   - Test `memoryVsStorage(true)` vs `memoryVsStorage(false)`

4. **Batch Operations**
   - Call `batchUpdate([0,1,2], [10,20,30])`

## Data Location Rules

### Reference Types Must Specify Location
```solidity
// State variables (always storage)
uint256[] public array;           // ✓ Storage
mapping(address => uint256) map;  // ✓ Storage

// Function parameters
function func1(uint256[] memory arr) {}     // ✓ Memory
function func2(uint256[] calldata arr) {}   // ✓ Calldata (external only)
function func3(uint256[] storage arr) {}    // ✓ Storage reference

// Local variables
function example() public {
    uint256[] memory memArray;     // ✓ Memory
    uint256[] storage storArray = array; // ✓ Storage reference
}
```

### Assignment Behavior
```solidity
uint256[] storage stor = array; // Reference
uint256[] memory mem = array;   // Copy to memory

stor[0] = 1;  // Modifies storage
mem[0] = 1;   // Modifies memory copy only
```

### Return Values
```solidity
function returnsStorage() public view returns (uint256[] storage) {
    return array; // Returns reference (not allowed)
}

function returnsMemory() public pure returns (uint256[] memory) {
    uint256[] memory temp = new uint256[](5);
    return temp; // Returns copy
}
```

## Gas Cost Comparison

| Operation | Storage | Memory | Calldata |
|-----------|---------|--------|---------|
| **Read uint256** | ~200 gas | ~3 gas | ~3 gas |
| **Write uint256** | ~20,000 gas | ~3 gas | N/A (read-only) |
| **Allocate array** | N/A | ~X gas (size dependent) | N/A |
| **Push to array** | ~20,000 gas | ~X gas | N/A |

## Storage Optimization

### Variable Packing
```solidity
// Efficient: Variables packed into fewer slots
uint128 public a;  // Slot 0: bytes 0-15
uint128 public b;  // Slot 0: bytes 16-31
uint256 public c;  // Slot 1: bytes 0-31

// Less efficient: Each variable uses full slot
uint256 public x;  // Slot 2: bytes 0-31
uint256 public y;  // Slot 3: bytes 0-31
```

### Batch Operations
```solidity
function efficientBatch(uint256[] calldata _updates) external {
    // Process in memory first
    uint256 length = _updates.length;

    // Then apply to storage in batches
    for (uint256 i = 0; i < length; i++) {
        if (i % 100 == 0 && i > 0) {
            // Could add gas limit checks here
        }
        storedData[i] = _updates[i];
    }
}
```

### Memory for Temporary Data
```solidity
function processWithMemory(uint256[] calldata _input) external pure returns (uint256) {
    // Use memory for intermediate calculations
    uint256[] memory processed = new uint256[](_input.length);

    for (uint256 i = 0; i < _input.length; i++) {
        processed[i] = _input[i] * 2;
    }

    // Calculate result
    uint256 sum = 0;
    for (uint256 i = 0; i < processed.length; i++) {
        sum += processed[i];
    }

    return sum;
}
```

## Common Mistakes

### 1. **Forgetting Data Location**
```solidity
function badFunction(string str) public {
    // Error: Reference types need location specifier
}

function goodFunction(string memory str) public {
    // Correct: Memory location specified
}
```

### 2. **Unnecessary Storage Operations**
```solidity
function badFunction(uint256 _value) public {
    storedData = _value;        // Always writes to storage
    uint256 temp = storedData;  // Reads from storage again
    return temp;
}

function goodFunction(uint256 _value) public returns (uint256) {
    storedData = _value;        // Write to storage
    return _value;              // Return parameter directly
}
```

### 3. **Memory Array in Loop**
```solidity
function badLoop(uint256[] memory _data) public {
    for (uint256 i = 0; i < _data.length; i++) {
        _data[i] *= 2;  // Modifies memory array each iteration
    }
}

function goodLoop(uint256[] memory _data) public pure returns (uint256[] memory) {
    uint256[] memory result = new uint256[](_data.length);
    for (uint256 i = 0; i < _data.length; i++) {
        result[i] = _data[i] * 2;
    }
    return result;
}
```

### 4. **Large Storage Arrays**
```solidity
// Avoid: Large arrays in storage are expensive
uint256[1000] public largeArray;

// Better: Use mappings for sparse data
mapping(uint256 => uint256) public largeMapping;
```

### 5. **Returning Storage References**
```solidity
function badReturn() public view returns (uint256[] storage) {
    return storedArray; // Error: Cannot return storage reference
}

function goodReturn() public view returns (uint256[] memory) {
    // Create memory copy
    uint256[] memory copy = new uint256[](storedArray.length);
    for (uint256 i = 0; i < storedArray.length; i++) {
        copy[i] = storedArray[i];
    }
    return copy;
}
```

## When to Use Each Location

### Use Storage For:
- Data that needs to persist between function calls
- State variables that track contract state
- Data that other functions need to access

### Use Memory For:
- Temporary calculations within functions
- Processing input data
- Creating return values
- Local variables of reference types

### Use Calldata For:
- External function parameters (automatic)
- Large input data that you only need to read
- Gas optimization for reading external data

## Best Practices

### 1. **Minimize Storage Operations**
```solidity
// Bad: Multiple storage reads
function bad(uint256 _id) public returns (uint256) {
    address owner = owners[_id];     // Storage read
    uint256 balance = balances[owner]; // Storage read
    return balance;
}

// Good: Combine operations
function good(uint256 _id) public view returns (uint256) {
    return balances[owners[_id]];    // Single storage read
}
```

### 2. **Use Calldata for External Functions**
```solidity
function processData(uint256[] calldata _data) external {
    // _data is in calldata, very gas efficient
    for (uint256 i = 0; i < _data.length; i++) {
        // Process data without copying to memory
    }
}
```

### 3. **Batch Storage Operations**
```solidity
function batchUpdate(uint256[] memory _ids, uint256[] memory _values) public {
    // Validate all inputs first (memory operations)
    for (uint256 i = 0; i < _ids.length; i++) {
        require(_ids[i] < maxId, "Invalid ID");
    }

    // Then perform storage operations
    for (uint256 i = 0; i < _ids.length; i++) {
        data[_ids[i]] = _values[i];
    }
}
```

### 4. **Memory for Complex Calculations**
```solidity
function complexCalculation(uint256[] calldata _input) external pure returns (uint256) {
    // Use memory for intermediate results
    uint256[] memory intermediate = new uint256[](_input.length);

    for (uint256 i = 0; i < _input.length; i++) {
        intermediate[i] = _input[i] * complexMath(_input[i]);
    }

    // Calculate final result
    uint256 result = 0;
    for (uint256 i = 0; i < intermediate.length; i++) {
        result += intermediate[i];
    }

    return result;
}
```

## What's Next?

In the next lesson, we'll explore **global variables** - special variables available in all Solidity contracts (msg.sender, block.timestamp, etc.)!

Happy coding!
