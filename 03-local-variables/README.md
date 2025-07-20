# 03 - Local Variables

## What Are Local Variables?

Local variables are temporary variables that exist only during function execution. Think of them as sticky notes that disappear after you're done with them!

## Local vs State Variables

| Feature | Local Variables | State Variables |
|---------|----------------|-----------------|
| **Storage** | Stack/Memory | Blockchain Storage |
| **Lifetime** | Function execution only | Permanent |
| **Gas Cost** | Lower (computation only) | Higher (storage costs) |
| **Accessibility** | Only within function | Across all functions |

## Data Locations

In Solidity, reference types (strings, arrays, structs) must specify a data location:

### `memory`
- Temporary data location
- Exists only during function execution
- Used for function parameters and local variables
- **Example**: `string memory name = "Alice";`

### `storage`
- Permanent data location
- Points to state variables
- Modifying storage costs gas
- **Example**: State variables are always in storage

### `calldata`
- Read-only, temporary location
- Used for function parameters (especially in external functions)
- Most gas-efficient for reading data
- **Example**: `function process(uint[] calldata data)`

## When to Use Local Variables?

Use local variables when:
- You need temporary calculations
- You want to save gas costs
- Data doesn't need to persist
- You're processing function inputs

Use state variables when:
- Data must persist between function calls
- Multiple functions need access to the same data
- You're storing user balances, ownership, etc.

## Code Examples

### Simple Local Variable
```solidity
function calculate() public pure returns (uint256) {
    uint256 result = 10 + 20;  // Local variable
    return result;
}
```

### String with Memory
```solidity
function greet() public pure returns (string memory) {
    string memory message = "Hello!";  // Must use 'memory'
    return message;
}
```

### Array in Memory
```solidity
function createArray() public pure returns (uint256[] memory) {
    uint256[] memory numbers = new uint256[](3);
    numbers[0] = 1;
    numbers[1] = 2;
    numbers[2] = 3;
    return numbers;
}
```

## Try It Yourself

1. Deploy the `LocalVariables` contract
2. Call `calculateAge()` - notice it's a `pure` function (no state access)
3. Try `getGreeting()` - see how strings use the `memory` keyword
4. Call `compareVariables(5)` - observe the difference between local and state variables
5. Experiment with `arrayExample()` and `structExample()`

## Common Mistakes

1. **Forgetting `memory` keyword**: Strings, arrays, and structs need it!
   ```solidity
   // ❌ Wrong
   string name = "Alice";
   
   // Correct
   string memory name = "Alice";
   ```

2. **Trying to return storage references**: Can't return storage from view/pure functions
   
3. **Confusing scope**: Local variables only exist within their function

## What's Next?

In the next lesson, we'll explore **functions** in depth - pure, view, and state-changing functions!

Happy coding!
