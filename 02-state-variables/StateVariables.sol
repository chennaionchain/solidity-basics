// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title StateVariables
 * @notice Demonstrates the concept of state variables in Solidity
 * @dev State variables are stored permanently on the blockchain and cost gas to modify
 */
contract StateVariables {
    // State variables are declared at the contract level
    // They are stored in the contract's storage on the blockchain
    
    /**
     * @notice Public state variable for age
     * @dev The 'public' keyword automatically creates a getter function
     */
    uint256 public age;
    
    /**
     * @notice Public state variable for favorite number
     * @dev Demonstrates that multiple state variables can be declared
     */
    uint256 public favoriteNumber;
    
    /**
     * @notice Private state variable for name
     * @dev Private variables can only be accessed within this contract
     */
    string private name;
    
    // Event to log state changes
    event AgeUpdated(uint256 newAge);
    event NameUpdated(string newName);

    /**
     * @notice Constructor initializes state variables
     * @dev Sets default values when the contract is deployed
     */
    constructor() {
        age = 10;
        favoriteNumber = 42;
        name = "Solidity Learner";
    }

    /**
     * @notice Increments the age by 1
     * @return The new age value
     * @dev This function modifies state, so it costs gas
     */
    function incrementAge() public returns (uint256) {
        age += 1;
        emit AgeUpdated(age);
        return age;
    }
    
    /**
     * @notice Sets a new age value
     * @param _newAge The new age to set
     * @dev This is a setter function that modifies state
     */
    function setAge(uint256 _newAge) public {
        age = _newAge;
        emit AgeUpdated(_newAge);
    }
    
    /**
     * @notice Gets the current name
     * @return The stored name
     * @dev This is a view function, so it doesn't cost gas when called externally
     */
    function getName() public view returns (string memory) {
        return name;
    }
    
    /**
     * @notice Updates the name
     * @param _newName The new name to set
     */
    function setName(string memory _newName) public {
        name = _newName;
        emit NameUpdated(_newName);
    }
}
