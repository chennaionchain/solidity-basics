// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Identity
 * @notice A simple smart contract that stores and manages a person's identity information
 * @dev This contract demonstrates basic state variables, constructor, and getter/setter functions
 */
contract Identity {
    // State variables
    string private name;
    uint256 private age;

    // Events for tracking changes
    event NameUpdated(string newName);
    event AgeIncremented(uint256 newAge);

    /**
     * @notice Constructor initializes the contract with default values
     * @dev Sets initial name to "Khushi" and age to 17
     */
    constructor() {
        name = "Khushi";
        age = 17;
    }

    /**
     * @notice Retrieves the stored name
     * @return The current name stored in the contract
     */
    function getName() public view returns (string memory) {
        return name;
    }

    /**
     * @notice Retrieves the stored age
     * @return The current age stored in the contract
     */
    function getAge() public view returns (uint256) {
        return age;
    }

    /**
     * @notice Increments the age by 1
     * @dev Emits an AgeIncremented event
     */
    function incrementAge() public {
        age += 1;
        emit AgeIncremented(age);
    }

    /**
     * @notice Updates the name to a new value
     * @param _newName The new name to set
     * @dev Emits a NameUpdated event
     */
    function updateName(string memory _newName) public {
        name = _newName;
        emit NameUpdated(_newName);
    }

    /**
     * @notice Clears the name (sets it to empty string)
     * @dev Emits a NameUpdated event with empty string
     */
    function clearName() public {
        name = "";
        emit NameUpdated("");
    }
}
