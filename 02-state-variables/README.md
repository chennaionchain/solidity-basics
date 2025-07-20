# 02 - State Variables

## What Are State Variables?

State variables are like the "memory" of your smart contract. They're stored permanently on the blockchain and persist between function calls. Think of them as the contract's database!

## Key Characteristics

### Permanent Storage
- State variables are stored in the blockchain's storage
- They remain even after functions finish executing
- They cost gas to read and write

### Gas Costs
- **Writing**: Modifying state variables costs gas (you're changing blockchain data!)
- **Reading**: View functions that only read state variables don't cost gas when called externally

### Visibility
- `public`: Automatically creates a getter function, accessible by anyone
- `private`: Only accessible within the contract itself
- `internal`: Accessible within the contract and derived contracts

## Understanding the Code

```solidity
uint256 public age;  // Anyone can read this
string private name; // Only this contract can access this
```

The `public` keyword is magical! It automatically creates a getter function for you. So declaring `uint256 public age;` is like writing:

```solidity
uint256 age;
function age() public view returns (uint256) {
    return age;
}
```

## Try It Yourself

1. Deploy the `StateVariables` contract
2. Notice that `age` and `favoriteNumber` have automatic getter functions
3. Try calling `incrementAge()` - you'll pay gas because you're modifying state
4. Call the `age()` getter - it's free because you're just reading!
5. Try `getName()` - even though `name` is private, we can still provide a public getter function

## Common Pitfalls

- **Forgetting gas costs**: Every state change costs gas!
- **Over-using state variables**: Sometimes local variables are more efficient
- **Not using events**: Always emit events when state changes for better tracking

## What's Next?

In the next lesson, we'll explore **local variables** and understand when to use them instead of state variables.

Happy coding!
