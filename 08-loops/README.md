# 08 - Loops in Solidity

## What Are Loops?

Loops are control structures that allow you to execute a block of code repeatedly. Solidity supports three types of loops:

1. **for loops** - Most common, iterate a specific number of times
2. **while loops** - Execute while a condition is true
3. **do-while loops** - Execute at least once, then while condition is true

## For Loops

### Basic Syntax
```solidity
for (initialization; condition; increment) {
    // Code to execute
}
```

### Examples

#### Simple Counter
```solidity
function countToTen() public pure returns (uint256) {
    uint256 sum = 0;
    for (uint256 i = 1; i <= 10; i++) {
        sum += i;
    }
    return sum; // Returns 55
}
```

#### Array Iteration
```solidity
function sumArray(uint256[] memory arr) public pure returns (uint256) {
    uint256 sum = 0;
    for (uint256 i = 0; i < arr.length; i++) {
        sum += arr[i];
    }
    return sum;
}
```

#### Nested Loops
```solidity
function multiplicationTable(uint256 size) public pure returns (uint256[][] memory) {
    uint256[][] memory table = new uint256[][](size);

    for (uint256 i = 0; i < size; i++) {
        table[i] = new uint256[](size);
        for (uint256 j = 0; j < size; j++) {
            table[i][j] = (i + 1) * (j + 1);
        }
    }

    return table;
}
```

## While Loops

### Basic Syntax
```solidity
while (condition) {
    // Code to execute
}
```

### Examples

#### Conditional Processing
```solidity
function processUntilThreshold(uint256[] memory arr, uint256 threshold)
    public
    pure
    returns (uint256 sum, uint256 processed)
{
    uint256 i = 0;
    sum = 0;

    while (i < arr.length && sum < threshold) {
        sum += arr[i];
        processed++;
        i++;
    }

    return (sum, processed);
}
```

#### Fibonacci Sequence
```solidity
function fibonacci(uint256 count) public pure returns (uint256[] memory) {
    require(count > 0, "Count must be positive");
    uint256[] memory fib = new uint256[](count);

    if (count >= 1) fib[0] = 0;
    if (count >= 2) fib[1] = 1;

    uint256 i = 2;
    while (i < count) {
        fib[i] = fib[i - 1] + fib[i - 2];
        i++;
    }

    return fib;
}
```

## Do-While Loops

### Basic Syntax
```solidity
do {
    // Code to execute (runs at least once)
} while (condition);
```

### Examples

#### Process Minimum Items
```solidity
function processMinimum(uint256[] memory arr, uint256 minItems)
    public
    pure
    returns (uint256 processed, uint256 sum)
{
    uint256 i = 0;
    sum = 0;

    do {
        if (i < arr.length) {
            sum += arr[i];
            processed++;
        }
        i++;
    } while (i < minItems && i < arr.length);

    return (processed, sum);
}
```

#### Input Validation
```solidity
function validateInputs(uint256[] memory inputs) public pure returns (bool) {
    if (inputs.length == 0) return false;

    uint256 i = 0;
    bool allValid = true;

    do {
        if (inputs[i] == 0) {
            allValid = false;
        }
        i++;
    } while (i < inputs.length && allValid);

    return allValid;
}
```

## Loop Control Statements

### Break Statement
Exits the loop immediately:

```solidity
function findValue(uint256[] memory arr, uint256 target) public pure returns (int256) {
    for (uint256 i = 0; i < arr.length; i++) {
        if (arr[i] == target) {
            return int256(i); // Found it, exit loop
        }
    }
    return -1; // Not found
}
```

### Continue Statement
Skips current iteration and continues to next:

```solidity
function countEvens(uint256[] memory arr) public pure returns (uint256) {
    uint256 count = 0;
    for (uint256 i = 0; i < arr.length; i++) {
        if (arr[i] % 2 != 0) {
            continue; // Skip odd numbers
        }
        count++;
    }
    return count;
}
```

## Understanding the Code

### LoopExamples Contract

Demonstrates all loop types with practical applications:

```solidity
contract LoopExamples {
    uint256[] public numbers;

    function addNumbers(uint256 count) public {
        // For loop to add multiple numbers
        for (uint256 i = 1; i <= count; i++) {
            numbers.push(i * 10);
        }
    }

    function sumWithFor() public view returns (uint256) {
        uint256 sum = 0;
        // Cache length for gas optimization
        uint256 length = numbers.length;
        for (uint256 i = 0; i < length; i++) {
            sum += numbers[i];
        }
        return sum;
    }
}
```

### Key Examples:

#### For Loops
```solidity
function multiplicationTable(uint256 size) public pure returns (uint256[][] memory) {
    uint256[][] memory table = new uint256[][](size);
    for (uint256 i = 0; i < size; i++) {
        table[i] = new uint256[](size);
        for (uint256 j = 0; j < size; j++) {
            table[i][j] = (i + 1) * (j + 1);
        }
    }
    return table;
}
```

#### While Loops
```solidity
function processUntilSum(uint256 target) public returns (uint256 finalSum, uint256 processed) {
    uint256 sum = 0;
    uint256 index = 0;

    while (sum < target && index < numbers.length) {
        sum += numbers[index];
        processed++;
        index++;
    }

    return (sum, processed);
}
```

#### Do-While Loops
```solidity
function processMinimumItems(uint256 minItems) public returns (uint256 processed, uint256 sum) {
    uint256 index = 0;
    sum = 0;

    do {
        if (index < numbers.length) {
            sum += numbers[index];
            processed++;
        }
        index++;
    } while (index < minItems && index < numbers.length);

    return (processed, sum);
}
```

### LoopPatterns Contract

Shows common loop patterns:

```solidity
function collectElements(uint256 threshold) public view returns (uint256[] memory) {
    // Two-pass algorithm: count then collect
    uint256 count = 0;
    for (uint256 i = 0; i < data.length; i++) {
        if (data[i] >= threshold) {
            count++;
        }
    }

    uint256[] memory result = new uint256[](count);
    uint256 index = 0;
    for (uint256 i = 0; i < data.length; i++) {
        if (data[i] >= threshold) {
            result[index] = data[i];
            index++;
        }
    }

    return result;
}
```

## Try It Yourself

1. **Deploy LoopExamples Contract**
   - Add numbers (`addNumbers(5)`)
   - Test different loop types:
     - `sumWithFor()` - Sum with for loop
     - `findMaxWithFor()` - Find maximum
     - `processUntilSum(100)` - While loop processing
     - `fibonacciWhile(10)` - Generate Fibonacci

2. **Test Loop Control**
   - `findWithBreak(30)` - Test break statement
   - `countGreaterThan50()` - Test continue statement
   - `filterArray(25)` - Filter with continue

3. **Nested Loops**
   - `multiplicationTable(5)` - Create 5x5 multiplication table

4. **Gas Optimization**
   - Compare `sumWithFor()` vs `optimizedSum()` gas usage

## Loop Best Practices

### 1. **Cache Array Length**
```solidity
// Good: Cache length outside loop
uint256 length = array.length;
for (uint256 i = 0; i < length; i++) {
    // Use cached length
}

// Bad: Check length every iteration
for (uint256 i = 0; i < array.length; i++) {
    // Length checked every time
}
```

### 2. **Use Appropriate Loop Type**
```solidity
// For: When you know the number of iterations
for (uint256 i = 0; i < 10; i++) { }

// While: When condition determines iterations
while (balance > 0) { }

// Do-while: When you need at least one execution
do {
    processItem();
} while (hasMoreItems());
```

### 3. **Avoid Infinite Loops**
```solidity
// Dangerous: Could run forever
while (true) {
    // Must have exit condition
}

// Safe: Always have exit condition
uint256 i = 0;
while (i < maxIterations && condition) {
    i++;
}
```

### 4. **Gas Limit Awareness**
```solidity
function safeBatchProcess(uint256 batchSize) public {
    uint256 processed = 0;
    uint256 startIndex = lastProcessedIndex;

    // Limit iterations to prevent gas exhaustion
    for (uint256 i = 0; i < batchSize && startIndex + i < data.length; i++) {
        processItem(data[startIndex + i]);
        processed++;
    }

    lastProcessedIndex = startIndex + processed;
}
```

### 5. **Early Exit for Efficiency**
```solidity
function findElement(uint256 target) public view returns (bool) {
    for (uint256 i = 0; i < array.length; i++) {
        if (array[i] == target) {
            return true; // Exit early when found
        }
    }
    return false;
}
```

## Common Mistakes

### 1. **Infinite Loops**
```solidity
function badLoop() public {
    uint256 i = 0;
    while (i < 10) {
        // Forgot to increment i!
        // Loop runs forever
    }
}
```
**Fix**: Always ensure loop variables change.

### 2. **Array Bounds Issues**
```solidity
function badAccess(uint256[] memory arr) public pure {
    for (uint256 i = 0; i <= arr.length; i++) { // Wrong: <= instead of <
        // Will cause out of bounds error
    }
}
```
**Fix**: Use `< arr.length`, not `<= arr.length`.

### 3. **Gas Exhaustion**
```solidity
function processLargeArray() public {
    for (uint256 i = 0; i < hugeArray.length; i++) {
        // Complex operations on huge array
        // Could exceed block gas limit
    }
}
```
**Fix**: Process in batches or use pagination.

### 4. **Unnecessary Computations in Loop**
```solidity
function inefficientLoop() public view returns (uint256) {
    uint256 sum = 0;
    for (uint256 i = 0; i < array.length; i++) {
        sum += array[i] * expensiveCalculation(i); // Called every iteration
    }
    return sum;
}
```
**Fix**: Pre-calculate expensive operations.

### 5. **Missing Loop Invariants**
```solidity
function buggyLoop(uint256[] memory arr) public pure returns (uint256) {
    uint256 sum = 0;
    for (uint256 i = 0; i < arr.length; i++) {
        if (arr[i] > 100) {
            continue; // Wrong: continue doesn't increment sum properly
        }
        sum += arr[i];
    }
    return sum;
}
```
**Fix**: Ensure loop logic handles all cases correctly.

## Gas Costs Comparison

| Loop Type | Gas Cost | Use Case |
|-----------|----------|----------|
| **For** | Predictable | Known iterations |
| **While** | Variable | Condition-based |
| **Do-while** | Variable | At least once execution |

## Loop Safety Patterns

### Bounded Loops
```solidity
function safeLoop(uint256 maxOperations) public {
    uint256 operations = 0;
    while (hasWork() && operations < maxOperations) {
        doWork();
        operations++;
    }
}
```

### Batch Processing
```solidity
function batchProcess(uint256 batchSize) public {
    uint256 remaining = getRemainingWork();
    uint256 toProcess = remaining < batchSize ? remaining : batchSize;

    for (uint256 i = 0; i < toProcess; i++) {
        processNextItem();
    }
}
```

### Circuit Breaker
```solidity
function emergencyStop() public onlyOwner {
    stopped = true;
}

function safeOperation() public {
    require(!stopped, "Emergency stop activated");

    // Safe to run loops
    for (uint256 i = 0; i < data.length && !stopped; i++) {
        // Can be stopped mid-operation if needed
    }
}
```

## What's Next?

In the next lesson, we'll explore **conditionals** - `if-else` statements and ternary operators for decision making!

Happy coding!
