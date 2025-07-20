// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ConstructorExamples
 * @notice Comprehensive demonstration of Solidity constructors
 * @dev Shows different constructor patterns, initialization, and best practices
 */
contract ConstructorExamples {
    // State variables to demonstrate constructor initialization
    string public name;
    uint256 public age;
    address public owner;
    uint256 public creationTime;
    bool public initialized;

    // Events to track initialization
    event ContractInitialized(string name, uint256 age, address owner);
    event NameUpdated(string oldName, string newName);
    event AgeUpdated(uint256 oldAge, uint256 newAge);

    /**
     * @notice Constructor with parameters - initializes all state variables
     * @param _name The name to set
     * @param _age The age to set
     * @dev This constructor takes parameters and sets initial values
     */
    constructor(string memory _name, uint256 _age) {
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(_age > 0 && _age < 150, "Invalid age");

        name = _name;
        age = _age;
        owner = msg.sender;
        creationTime = block.timestamp;
        initialized = true;

        emit ContractInitialized(_name, _age, owner);
    }

    /**
     * @notice Updates the name - only owner can call
     * @param _newName The new name to set
     */
    function updateName(string memory _newName) public {
        require(msg.sender == owner, "Only owner can update name");
        require(bytes(_newName).length > 0, "Name cannot be empty");

        string memory oldName = name;
        name = _newName;

        emit NameUpdated(oldName, _newName);
    }

    /**
     * @notice Updates the age - only owner can call
     * @param _newAge The new age to set
     */
    function updateAge(uint256 _newAge) public {
        require(msg.sender == owner, "Only owner can update age");
        require(_newAge > 0 && _newAge < 150, "Invalid age");

        uint256 oldAge = age;
        age = _newAge;

        emit AgeUpdated(oldAge, _newAge);
    }

    /**
     * @notice Gets contract information
     * @return contractName The contract name
     * @return contractAge The contract age
     * @return contractOwner The owner address
     * @return timestamp The creation timestamp
     */
    function getContractInfo() public view returns (
        string memory contractName,
        uint256 contractAge,
        address contractOwner,
        uint256 timestamp
    ) {
        return (name, age, owner, creationTime);
    }

    /**
     * @notice Checks if contract is properly initialized
     * @return true if initialized, false otherwise
     */
    function isInitialized() public view returns (bool) {
        return initialized;
    }
}

/**
 * @title ConstructorWithDefaults
 * @notice Demonstrates constructor with default values
 * @dev Shows how to provide sensible defaults in constructors
 */
contract ConstructorWithDefaults {
    string public greeting;
    uint256 public maxUsers;
    bool public isActive;

    event SettingsUpdated(string greeting, uint256 maxUsers, bool isActive);

    /**
     * @notice Constructor with default values
     * @dev If no parameters provided, uses sensible defaults
     */
    constructor() {
        greeting = "Welcome to our dApp!";
        maxUsers = 1000;
        isActive = true;

        emit SettingsUpdated(greeting, maxUsers, isActive);
    }

    /**
     * @notice Constructor with custom values
     * @param _greeting Custom greeting message
     * @param _maxUsers Maximum number of users
     * @param _isActive Whether contract should be active
     */
    constructor(string memory _greeting, uint256 _maxUsers, bool _isActive) {
        greeting = _greeting;
        maxUsers = _maxUsers;
        isActive = _isActive;

        emit SettingsUpdated(_greeting, _maxUsers, _isActive);
    }

    /**
     * @notice Updates contract settings
     * @param _greeting New greeting
     * @param _maxUsers New max users
     * @param _isActive New active status
     */
    function updateSettings(
        string memory _greeting,
        uint256 _maxUsers,
        bool _isActive
    ) public {
        greeting = _greeting;
        maxUsers = _maxUsers;
        isActive = _isActive;

        emit SettingsUpdated(_greeting, _maxUsers, _isActive);
    }
}

/**
 * @title ConstructorWithValidation
 * @notice Shows constructor parameter validation
 * @dev Demonstrates comprehensive input validation in constructors
 */
contract ConstructorWithValidation {
    address public admin;
    uint256 public minInvestment;
    uint256 public maxInvestment;
    uint256 public duration; // in seconds

    event ProjectCreated(address admin, uint256 minInvestment, uint256 maxInvestment, uint256 duration);

    /**
     * @notice Creates a project with validation
     * @param _admin Admin address (cannot be zero)
     * @param _minInvestment Minimum investment amount
     * @param _maxInvestment Maximum investment amount
     * @param _duration Project duration in seconds
     */
    constructor(
        address _admin,
        uint256 _minInvestment,
        uint256 _maxInvestment,
        uint256 _duration
    ) {
        // Validate admin address
        require(_admin != address(0), "Admin cannot be zero address");

        // Validate investment amounts
        require(_minInvestment > 0, "Min investment must be > 0");
        require(_maxInvestment > _minInvestment, "Max investment must be > min investment");
        require(_maxInvestment <= 1000000 ether, "Max investment too high"); // Reasonable limit

        // Validate duration (between 1 day and 1 year)
        require(_duration >= 1 days, "Duration must be at least 1 day");
        require(_duration <= 365 days, "Duration cannot exceed 1 year");

        admin = _admin;
        minInvestment = _minInvestment;
        maxInvestment = _maxInvestment;
        duration = _duration;

        emit ProjectCreated(_admin, _minInvestment, _maxInvestment, _duration);
    }

    /**
     * @notice Checks if an investment amount is valid
     * @param amount Investment amount to check
     * @return true if valid, false otherwise
     */
    function isValidInvestment(uint256 amount) public view returns (bool) {
        return amount >= minInvestment && amount <= maxInvestment;
    }
}

/**
 * @title ConstructorInheritance
 * @notice Demonstrates constructor inheritance patterns
 * @dev Shows how derived contracts call parent constructors
 */
contract BaseContract {
    address public owner;
    uint256 public createdAt;

    event BaseInitialized(address owner, uint256 timestamp);

    constructor() {
        owner = msg.sender;
        createdAt = block.timestamp;
        emit BaseInitialized(owner, createdAt);
    }

    constructor(address _owner) {
        owner = _owner;
        createdAt = block.timestamp;
        emit BaseInitialized(_owner, createdAt);
    }
}

/**
 * @title DerivedContract
 * @notice Inherits from BaseContract with constructor
 * @dev Shows how to call parent constructor in derived contracts
 */
contract DerivedContract is BaseContract {
    string public name;
    uint256 public value;

    event DerivedInitialized(string name, uint256 value);

    // Constructor that calls parent constructor with default owner (msg.sender)
    constructor(string memory _name, uint256 _value) BaseContract() {
        name = _name;
        value = _value;
        emit DerivedInitialized(_name, _value);
    }

    // Constructor that calls parent constructor with custom owner
    constructor(string memory _name, uint256 _value, address _customOwner)
        BaseContract(_customOwner)
    {
        name = _name;
        value = _value;
        emit DerivedInitialized(_name, _value);
    }
}

/**
 * @title ConstructorWithoutParameters
 * @notice Shows a simple constructor without parameters
 * @dev Demonstrates basic constructor usage
 */
contract SimpleContract {
    string public message;
    address public deployer;
    uint256 public deployedAt;

    constructor() {
        message = "Hello from SimpleContract!";
        deployer = msg.sender;
        deployedAt = block.timestamp;
    }
}
