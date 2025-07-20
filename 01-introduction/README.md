# 01 - Introduction to Solidity

Welcome to your first Solidity lesson!

## What You'll Learn

In this lesson, you'll learn the absolute basics of Solidity smart contracts:
- How to create a simple smart contract
- What state variables are and how to use them
- How to write basic getter and setter functions
- Understanding constructors in Solidity

## The Identity Contract

The `Identity.sol` contract is a simple example that stores a person's name and age. Think of it as a digital identity card stored on the blockchain!

### Key Concepts

1. **Contract Declaration**: Every smart contract starts with the `contract` keyword, similar to a `class` in object-oriented programming.

2. **State Variables**: Variables like `name` and `age` that persist on the blockchain.

3. **Constructor**: A special function that runs once when the contract is deployed.

4. **View Functions**: Functions like `getName()` that only read data without modifying it.

5. **State-Changing Functions**: Functions like `incrementAge()` that modify the contract's state.

## Try It Yourself

1. Deploy the contract on [Remix IDE](https://remix.ethereum.org/)
2. Call `getName()` and `getAge()` to see the initial values
3. Try calling `incrementAge()` and check the age again
4. Update the name using `updateName()`

## What's Next?

In the next lesson, we'll dive deeper into state variables and understand different types of data storage in Solidity.

Happy coding!
