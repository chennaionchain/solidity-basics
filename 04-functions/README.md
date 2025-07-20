# 04 - Functions in Solidity

## Understanding Function Types

Functions are the heart of smart contracts! In Solidity, functions come in different flavors depending on how they interact with the blockchain state.

## The Three Main Types

### 1. View Functions
- **Can READ** state variables
- **Cannot MODIFY** state variables
- **Free to call** externally (no gas cost)
- Use when you just want to retrieve data

```solidity
function getCounter() public view returns (uint256) {
    return counter;  // Reading state variable
}
```

### 2. Pure Functions
- **Cannot READ** state variables
- **Cannot MODIFY** state variables
- **Free to call** externally
- Only work with function parameters and local variables
- Use for utility functions and calculations

```solidity
function add(uint256 a, uint256 b) public pure returns (uint256) {
    return a + b;  // Only using parameters
}
```

### 3. State-Changing Functions
- **Can READ** state variables
- **Can MODIFY** state variables
- **Cost gas** to execute
- Use when you need to update blockchain data

```solidity
function incrementCounter() public {
    counter += 1;  // Modifying state
}
```

## Function Visibility

| Visibility | Description | Can be called from |
|-----------|-------------|-------------------|
| `public` | Accessible by anyone | Internally & Externally |
| `external` | Only callable from outside | Externally only |
| `internal` | Only within contract & derived contracts | Internally only |
| `private` | Only within this contract | This contract only |

## Function Modifiers

Modifiers are reusable code that can be added to functions to add preconditions or restrictions:

```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "Not the owner");
    _;  // This is where the function code runs
}

function sensitiveAction() public onlyOwner {
    // Only owner can call this
}
```

## Return Values

Functions can return single or multiple values:

```solidity
// Single return
function getName() public view returns (string memory) {
    return name;
}

// Multiple returns
function getInfo() public view returns (uint256, string memory, bool) {
    return (age, name, isActive);
}

// Named returns
function calculate() public pure returns (uint256 sum, uint256 product) {
    sum = 10 + 5;
    product = 10 * 5;
    // No need for explicit return statement
}
```

## Gas Costs

Understanding gas is crucial:

- **View/Pure functions**: FREE when called externally
- **State-changing functions**: COST GAS
- **Tip**: If a transaction calls a view function, it still costs gas!

## Best Practices

1. **Use the most restrictive type**: If you don't need state, use `pure`. If you only read, use `view`.
2. **Emit events**: Always emit events when state changes
3. **Use modifiers**: Don't repeat access control code
4. **Check inputs**: Validate function parameters with `require`
5. **Return values**: Provide useful return values for better UX

## Try It Yourself

1. Deploy the `FunctionTypes` contract
2. Call `getCounter()` - it's free! (view function)
3. Call `add(10, 20)` - also free! (pure function)
4. Call `incrementCounter()` - this costs gas (state-changing)
5. Try the `FunctionModifiers` contract to see access control in action

## Common Mistakes

1. **Using `view` when you should use `pure`**
   ```solidity
   // ❌ Wrong - doesn't read state
   function add(uint a, uint b) public view returns (uint) {
       return a + b;
   }
   
   // Correct
   function add(uint a, uint b) public pure returns (uint) {
       return a + b;
   }
   ```

2. **Forgetting to emit events**
   ```solidity
   // ❌ Missing event
   function updateValue(uint _value) public {
       value = _value;
   }
   
   // With event
   function updateValue(uint _value) public {
       value = _value;
       emit ValueUpdated(_value);
   }
   ```

3. **Not validating inputs**
   ```solidity
   // ❌ No validation
   function setAge(uint _age) public {
       age = _age;
   }
   
   // With validation
   function setAge(uint _age) public {
       require(_age > 0 && _age < 150, "Invalid age");
       age = _age;
   }
   ```

## What's Next?

In the next lesson, we'll explore **constructors** - special functions that run when your contract is deployed!

Happy coding!
