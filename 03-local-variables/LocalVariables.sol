// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title LocalVariables
 * @notice Demonstrates the difference between local variables and state variables
 * @dev Local variables are stored in memory/stack and are temporary
 */
contract LocalVariables {
    // State variable - stored on blockchain
    string public contractName;

    /**
     * @notice Constructor sets the contract name
     */
    constructor() {
        contractName = "Local Variables Demo";
    }

    /**
     * @notice Demonstrates local variables in a pure function
     * @return age The calculated age value
     * @dev Pure functions don't read or modify state, only use local variables
     */
    function calculateAge() public pure returns (uint256 age) {
        // Local variable - stored in stack (temporary)
        // Exists only during function execution
        age = 40;
        
        // Local variables are cheaper than state variables
        // They don't cost gas for storage, only for computation
        uint256 yearsToAdd = 5;
        age = age + yearsToAdd;
        
        return age;
    }

    /**
     * @notice Demonstrates string local variables
     * @return greeting A greeting message
     * @dev Strings must use 'memory' keyword for local variables
     */
    function getGreeting() public pure returns (string memory greeting) {
        // For reference types (string, arrays, structs), we must specify data location
        // 'memory' means this variable is temporary and stored in memory
        string memory name = "Solidity Developer";
        greeting = string(abi.encodePacked("Hello, ", name, "!"));
        
        return greeting;
    }

    /**
     * @notice Demonstrates the difference between local and state variables
     * @param _multiplier Value to multiply with
     * @return result The calculation result
     * @return storedName The contract's state variable
     */
    function compareVariables(uint256 _multiplier) public view returns (uint256 result, string memory storedName) {
        // Local variable - temporary, exists only in this function
        uint256 localNumber = 100;
        result = localNumber * _multiplier;
        
        // State variable - permanent, stored on blockchain
        storedName = contractName;
        
        return (result, storedName);
    }

    /**
     * @notice Demonstrates array local variables
     * @return sum The sum of array elements
     */
    function arrayExample() public pure returns (uint256 sum) {
        // Dynamic array in memory
        uint256[] memory numbers = new uint256[](5);
        numbers[0] = 10;
        numbers[1] = 20;
        numbers[2] = 30;
        numbers[3] = 40;
        numbers[4] = 50;
        
        // Calculate sum using local variables
        for (uint256 i = 0; i < numbers.length; i++) {
            sum += numbers[i];
        }
        
        return sum;
    }

    /**
     * @notice Demonstrates struct local variables
     * @return personAge The person's age
     * @return personName The person's name
     */
    function structExample() public pure returns (uint256 personAge, string memory personName) {
        // Define a struct in memory
        Person memory person = Person({
            name: "Alice",
            age: 25,
            isActive: true
        });
        
        return (person.age, person.name);
    }
}

/**
 * @notice Simple struct to demonstrate local struct variables
 */
struct Person {
    string name;
    uint256 age;
    bool isActive;
}
