# 07 - Arrays in Solidity

## What Are Arrays?

Arrays are data structures that store multiple values of the same type. Solidity supports two types of arrays:

1. **Fixed Arrays** - Size determined at compile time
2. **Dynamic Arrays** - Size can change at runtime

## Fixed Arrays

### Declaration and Initialization
```solidity
uint256[5] public fixedArray;           // Fixed size: 5 elements
string[3] public names;                 // Fixed size: 3 strings
address[10] public addresses;           // Fixed size: 10 addresses

// Initialization
uint256[3] memory numbers = [1, 2, 3]; // In memory
uint256[3] storage numbers = [1, 2, 3]; // In storage
```

### Characteristics
- **Size**: Fixed at compile time
- **Storage**: Can be in storage, memory, or calldata
- **Gas Cost**: Lower than dynamic arrays
- **Operations**: All elements accessible, no push/pop

```solidity
uint256[5] public scores = [85, 92, 78, 96, 88];

function getScore(uint256 index) public view returns (uint256) {
    require(index < 5, "Index out of bounds");
    return scores[index];
}

function updateScore(uint256 index, uint256 newScore) public {
    require(index < 5, "Index out of bounds");
    scores[index] = newScore;
}
```

## Dynamic Arrays

### Declaration
```solidity
uint256[] public numbers;        // Empty dynamic array
address[] public users;          // Dynamic array of addresses
string[] public messages;        // Dynamic array of strings
```

### Basic Operations

#### Adding Elements (`push`)
```solidity
function addNumber(uint256 _number) public {
    numbers.push(_number);       // Add to end of array
}
```

#### Removing Elements (`pop`)
```solidity
function removeLastNumber() public {
    require(numbers.length > 0, "Array is empty");
    numbers.pop();               // Remove from end
}
```

#### Getting Length
```solidity
function getLength() public view returns (uint256) {
    return numbers.length;       // Current number of elements
}
```

#### Accessing Elements
```solidity
function getElement(uint256 index) public view returns (uint256) {
    require(index < numbers.length, "Index out of bounds");
    return numbers[index];       // Access element at index
}
```

#### Updating Elements
```solidity
function updateElement(uint256 index, uint256 newValue) public {
    require(index < numbers.length, "Index out of bounds");
    numbers[index] = newValue;   // Modify element
}
```

#### Deleting Elements
```solidity
function deleteElement(uint256 index) public {
    require(index < numbers.length, "Index out of bounds");
    delete numbers[index];       // Sets to default value (0)
    // Note: Length doesn't change!
}
```

## Array Algorithms

### Sum of Array Elements
```solidity
function sumArray() public view returns (uint256) {
    uint256 total = 0;
    for (uint256 i = 0; i < numbers.length; i++) {
        total += numbers[i];
    }
    return total;
}
```

### Find Maximum Value
```solidity
function findMax() public view returns (uint256) {
    require(numbers.length > 0, "Array is empty");

    uint256 max = numbers[0];
    for (uint256 i = 1; i < numbers.length; i++) {
        if (numbers[i] > max) {
            max = numbers[i];
        }
    }
    return max;
}
```

### Find Minimum Value
```solidity
function findMin() public view returns (uint256) {
    require(numbers.length > 0, "Array is empty");

    uint256 min = numbers[0];
    for (uint256 i = 1; i < numbers.length; i++) {
        if (numbers[i] < min) {
            min = numbers[i];
        }
    }
    return min;
}
```

### Search for Element
```solidity
function contains(uint256 value) public view returns (bool) {
    for (uint256 i = 0; i < numbers.length; i++) {
        if (numbers[i] == value) {
            return true;
        }
    }
    return false;
}

function indexOf(uint256 value) public view returns (uint256, bool) {
    for (uint256 i = 0; i < numbers.length; i++) {
        if (numbers[i] == value) {
            return (i, true);
        }
    }
    return (0, false);
}
```

## Memory Arrays

### Creating Memory Arrays
```solidity
function createArray(uint256 size) public pure returns (uint256[] memory) {
    uint256[] memory arr = new uint256[](size);  // Create in memory

    for (uint256 i = 0; i < size; i++) {
        arr[i] = i + 1;  // Fill with values
    }

    return arr;  // Return memory array
}
```

### Array Manipulation in Memory
```solidity
function reverseArray() public view returns (uint256[] memory) {
    uint256[] memory reversed = new uint256[](numbers.length);

    for (uint256 i = 0; i < numbers.length; i++) {
        reversed[i] = numbers[numbers.length - 1 - i];
    }

    return reversed;
}
```

## Understanding the Code

### ArrayExamples Contract

Demonstrates comprehensive array operations:

```solidity
contract ArrayExamples {
    // Fixed arrays
    uint256[5] public fixedArray;
    string[3] public names;

    // Dynamic arrays
    uint256[] public dynamicArray;
    address[] public users;
    string[] public messages;

    constructor() {
        // Initialize fixed arrays
        fixedArray = [1, 2, 3, 4, 5];
        names = ["Alice", "Bob", "Charlie"];

        // Initialize dynamic arrays
        dynamicArray.push(10);
        dynamicArray.push(20);
        dynamicArray.push(30);
    }
}
```

### Key Operations:

#### Dynamic Array Operations
```solidity
function addElement(uint256 _value) public {
    dynamicArray.push(_value);
    emit ElementAdded(_value);
}

function removeLastElement() public {
    require(dynamicArray.length > 0, "Array is empty");
    dynamicArray.pop();
}

function updateElement(uint256 _index, uint256 _value) public {
    require(_index < dynamicArray.length, "Index out of bounds");
    dynamicArray[_index] = _value;
}
```

#### Array Algorithms
```solidity
function sumArray() public view returns (uint256) {
    uint256 sum = 0;
    for (uint256 i = 0; i < dynamicArray.length; i++) {
        sum += dynamicArray[i];
    }
    return sum;
}

function contains(uint256 _value) public view returns (bool) {
    for (uint256 i = 0; i < dynamicArray.length; i++) {
        if (dynamicArray[i] == _value) {
            return true;
        }
    }
    return false;
}
```

### ByteArrayExamples Contract

Shows byte array operations:

```solidity
contract ByteArrayExamples {
    bytes public dynamicBytes;    // Dynamic byte array
    bytes32 public fixedBytes;    // Fixed 32-byte array

    function setDynamicBytes(bytes memory _data) public {
        dynamicBytes = _data;
    }

    function stringToBytes(string memory _str) public pure returns (bytes memory) {
        return bytes(_str);  // Convert string to bytes
    }
}
```

## Try It Yourself

1. **Deploy ArrayExamples Contract**
   - Check initial fixed array values
   - Add elements to dynamic array (`addElement()`)
   - Remove elements (`removeLastElement()`)
   - Test array algorithms (`sumArray()`, `findMax()`, `findMin()`)
   - Search for values (`contains()`, `indexOf()`)

2. **Test Memory Arrays**
   - Create memory arrays (`createMemoryArray()`)
   - Reverse arrays (`reverseArray()`)

3. **String and Address Arrays**
   - Add messages (`addMessage()`)
   - Add users (`addUser()`)
   - Check if address is a user (`isUser()`)

4. **Byte Arrays**
   - Set dynamic bytes
   - Convert strings to bytes

## Array Best Practices

### 1. **Bounds Checking**
Always check array bounds to prevent errors:

```solidity
function safeAccess(uint256 index) public view returns (uint256) {
    require(index < array.length, "Index out of bounds");
    return array[index];
}
```

### 2. **Choose Array Type Wisely**
```solidity
uint256[10] public scores;    // Fixed: If you know exact size
uint256[] public balances;    // Dynamic: If size changes
```

### 3. **Gas Optimization**
```solidity
// Cache array length (saves gas in loops)
uint256 length = array.length;
for (uint256 i = 0; i < length; i++) {
    // Use cached length
}

// Use memory arrays for temporary operations
function process() public pure returns (uint256[] memory) {
    uint256[] memory temp = new uint256[](10);
    // Work with memory array
    return temp;
}
```

### 4. **Avoid Large Arrays in Storage**
Large arrays in storage are expensive:

```solidity
// Instead of large arrays, consider mappings
mapping(uint256 => uint256) public values;  // O(1) access

// Or use structs with mappings
struct Data {
    uint256 value;
    bool exists;
}
mapping(uint256 => Data) public dataStore;
```

### 5. **Delete vs Pop**
```solidity
delete array[index];  // Sets to default, keeps length
array.pop();          // Removes last element, reduces length
```

## Common Mistakes

### 1. **Index Out of Bounds**
```solidity
uint256[5] array;
// array[5] = 10;  // Error! Valid indices: 0-4
```
**Fix**: Always check bounds with `require(index < array.length)`.

### 2. **Memory vs Storage Confusion**
```solidity
function badFunction() public {
    uint256[] memory arr = numbers;  // Wrong! Copies reference
    arr[0] = 999;  // Modifies local copy, not storage
}
```
**Fix**: Be explicit about data locations.

### 3. **Deleting from Middle of Array**
```solidity
// Wrong: Leaves gap
delete array[2];  // Sets array[2] = 0, but length unchanged

// Better: Use last element to fill gap
function remove(uint256 index) public {
    array[index] = array[array.length - 1];
    array.pop();
}
```

### 4. **Large Loops**
```solidity
// Avoid: Expensive for large arrays
for (uint256 i = 0; i < largeArray.length; i++) {
    // Complex operations
}
```
**Fix**: Consider pagination or off-chain processing for large datasets.

### 5. **String Array Operations**
```solidity
string[] array;
// array.push("hello");  // Wrong! Strings are reference types
```
**Fix**: Use `string[]` but be aware of gas costs.

## Gas Costs Comparison

| Operation | Fixed Array | Dynamic Array |
|-----------|-------------|----------------|
| **Access** | ~200 gas | ~200 gas |
| **Update** | ~5,000 gas | ~5,000 gas |
| **Push** | N/A | ~20,000 gas |
| **Pop** | N/A | ~10,000 gas |
| **Delete** | ~5,000 gas | ~5,000 gas |

## Array Storage vs Memory

| Location | Use Case | Gas Cost | Lifetime |
|----------|----------|----------|----------|
| **Storage** | Persistent data | High | Contract lifetime |
| **Memory** | Temporary calculations | Medium | Function call |
| **Calldata** | Function inputs | Low | Function call |

```solidity
function examples(
    uint256[] calldata input,    // Input parameters
    uint256[] memory temp,       // Temporary arrays
    uint256[] storage stored     // Storage reference
) {
    // input: Read-only, low gas
    // temp: Created in memory for calculations
    // stored: Points to storage array
}
```

## What's Next?

In the next lesson, we'll explore **loops** - `for`, `while`, and `do-while` loops for iterating over data!

Happy coding!
