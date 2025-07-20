// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title FunctionTypes
 * @notice Comprehensive demonstration of different function types in Solidity
 * @dev Shows pure, view, and state-changing functions with practical examples
 */
contract FunctionTypes {
    // State variables
    uint256 public counter;
    string public message;
    address public owner;

    // Events
    event CounterUpdated(uint256 newValue);
    event MessageUpdated(string newMessage);

    /**
     * @notice Constructor initializes the contract
     */
    constructor() {
        counter = 0;
        message = "Hello, Solidity!";
        owner = msg.sender;
    }

    // ========== VIEW FUNCTIONS ==========
    // View functions can READ state but cannot MODIFY it
    // They don't cost gas when called externally

    /**
     * @notice Gets the current counter value
     * @return The current counter
     * @dev This is a view function - it reads state but doesn't modify it
     */
    function getCounter() public view returns (uint256) {
        return counter;
    }

    /**
     * @notice Gets the current message
     * @return The stored message
     */
    function getMessage() public view returns (string memory) {
        return message;
    }

    /**
     * @notice Checks if the caller is the owner
     * @return true if caller is owner, false otherwise
     */
    function isOwner() public view returns (bool) {
        return msg.sender == owner;
    }

    /**
     * @notice Gets multiple state variables at once
     * @return currentCounter The counter value
     * @return currentMessage The message value
     * @return contractOwner The owner address
     */
    function getContractState() public view returns (
        uint256 currentCounter,
        string memory currentMessage,
        address contractOwner
    ) {
        return (counter, message, owner);
    }

    // ========== PURE FUNCTIONS ==========
    // Pure functions cannot READ or MODIFY state
    // They only work with their parameters and local variables
    // They don't cost gas when called externally

    /**
     * @notice Adds two numbers
     * @param a First number
     * @param b Second number
     * @return The sum of a and b
     * @dev Pure function - no state access
     */
    function add(uint256 a, uint256 b) public pure returns (uint256) {
        return a + b;
    }

    /**
     * @notice Multiplies two numbers
     * @param a First number
     * @param b Second number
     * @return The product of a and b
     */
    function multiply(uint256 a, uint256 b) public pure returns (uint256) {
        return a * b;
    }

    /**
     * @notice Concatenates two strings
     * @param str1 First string
     * @param str2 Second string
     * @return The concatenated string
     */
    function concatenate(string memory str1, string memory str2) 
        public 
        pure 
        returns (string memory) 
    {
        return string(abi.encodePacked(str1, " ", str2));
    }

    /**
     * @notice Checks if a number is even
     * @param num Number to check
     * @return true if even, false if odd
     */
    function isEven(uint256 num) public pure returns (bool) {
        return num % 2 == 0;
    }

    // ========== STATE-CHANGING FUNCTIONS ==========
    // These functions modify the contract state
    // They cost gas to execute

    /**
     * @notice Increments the counter by 1
     * @dev Emits CounterUpdated event
     */
    function incrementCounter() public {
        counter += 1;
        emit CounterUpdated(counter);
    }

    /**
     * @notice Increments the counter by a specific amount
     * @param amount Amount to increment by
     */
    function incrementCounterBy(uint256 amount) public {
        counter += amount;
        emit CounterUpdated(counter);
    }

    /**
     * @notice Resets the counter to zero
     */
    function resetCounter() public {
        counter = 0;
        emit CounterUpdated(counter);
    }

    /**
     * @notice Updates the message
     * @param newMessage The new message to set
     */
    function updateMessage(string memory newMessage) public {
        message = newMessage;
        emit MessageUpdated(newMessage);
    }

    /**
     * @notice Demonstrates a function that returns a value after modifying state
     * @param value Value to add to counter
     * @return The new counter value
     */
    function addAndReturn(uint256 value) public returns (uint256) {
        counter += value;
        emit CounterUpdated(counter);
        return counter;
    }
}

/**
 * @title FunctionModifiers
 * @notice Demonstrates function modifiers and access control
 */
contract FunctionModifiers {
    address public owner;
    bool public paused;
    
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    
    constructor() {
        owner = msg.sender;
        paused = false;
    }
    
    // Modifier to check if caller is owner
    modifier onlyOwner() {
        require(msg.sender == owner, "Not the owner");
        _;
    }
    
    // Modifier to check if contract is not paused
    modifier whenNotPaused() {
        require(!paused, "Contract is paused");
        _;
    }
    
    /**
     * @notice Transfers ownership to a new address
     * @param newOwner Address of the new owner
     */
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "Invalid address");
        address previousOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(previousOwner, newOwner);
    }
    
    /**
     * @notice Pauses the contract
     */
    function pause() public onlyOwner {
        paused = true;
    }
    
    /**
     * @notice Unpauses the contract
     */
    function unpause() public onlyOwner {
        paused = false;
    }
    
    /**
     * @notice Example function that can only be called when not paused
     */
    function doSomething() public whenNotPaused returns (string memory) {
        return "Action performed!";
    }
}
