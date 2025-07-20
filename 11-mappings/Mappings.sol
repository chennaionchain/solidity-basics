// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title MappingExamples
 * @notice Comprehensive demonstration of mappings in Solidity
 * @dev Mappings are key-value stores, similar to hash tables or dictionaries
 */
contract MappingExamples {
    // Simple mappings
    mapping(address => uint256) public balances;
    mapping(address => bool) public isRegistered;
    mapping(uint256 => string) public idToName;
    
    // Nested mappings
    mapping(address => mapping(address => uint256)) public allowances;
    mapping(address => mapping(uint256 => bool)) public userCompletedLevel;
    
    // Mapping with struct values
    struct User {
        string name;
        uint256 age;
        bool isActive;
        uint256 registrationTime;
    }
    mapping(address => User) public users;
    
    // Array to keep track of all addresses (mappings aren't iterable)
    address[] public userAddresses;
    
    // Events
    event BalanceUpdated(address indexed user, uint256 newBalance);
    event UserRegistered(address indexed user, string name);
    event AllowanceSet(address indexed owner, address indexed spender, uint256 amount);

    /**
     * @notice Deposits funds and updates balance
     */
    function deposit() public payable {
        balances[msg.sender] += msg.value;
        emit BalanceUpdated(msg.sender, balances[msg.sender]);
    }

    /**
     * @notice Withdraws funds
     * @param _amount Amount to withdraw
     */
    function withdraw(uint256 _amount) public {
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        balances[msg.sender] -= _amount;
        payable(msg.sender).transfer(_amount);
        emit BalanceUpdated(msg.sender, balances[msg.sender]);
    }

    /**
     * @notice Registers a new user
     * @param _name User's name
     * @param _age User's age
     */
    function registerUser(string memory _name, uint256 _age) public {
        require(!isRegistered[msg.sender], "Already registered");
        require(bytes(_name).length > 0, "Name cannot be empty");
        require(_age > 0 && _age < 150, "Invalid age");

        users[msg.sender] = User({
            name: _name,
            age: _age,
            isActive: true,
            registrationTime: block.timestamp
        });

        isRegistered[msg.sender] = true;
        userAddresses.push(msg.sender);

        emit UserRegistered(msg.sender, _name);
    }

    /**
     * @notice Updates user information
     * @param _name New name
     * @param _age New age
     */
    function updateUser(string memory _name, uint256 _age) public {
        require(isRegistered[msg.sender], "Not registered");
        
        User storage user = users[msg.sender];
        user.name = _name;
        user.age = _age;
    }

    /**
     * @notice Gets user information
     * @param _user User address
     * @return name User's name
     * @return age User's age
     * @return isActive Active status
     * @return registrationTime When user registered
     */
    function getUser(address _user) public view returns (
        string memory name,
        uint256 age,
        bool isActive,
        uint256 registrationTime
    ) {
        require(isRegistered[_user], "User not registered");
        User memory user = users[_user];
        return (user.name, user.age, user.isActive, user.registrationTime);
    }

    /**
     * @notice Sets allowance for another address (like ERC20 approve)
     * @param _spender Address allowed to spend
     * @param _amount Amount they can spend
     */
    function setAllowance(address _spender, uint256 _amount) public {
        require(_spender != address(0), "Invalid spender");
        allowances[msg.sender][_spender] = _amount;
        emit AllowanceSet(msg.sender, _spender, _amount);
    }

    /**
     * @notice Transfers from another account using allowance
     * @param _from Address to transfer from
     * @param _to Address to transfer to
     * @param _amount Amount to transfer
     */
    function transferFrom(address _from, address _to, uint256 _amount) public {
        require(allowances[_from][msg.sender] >= _amount, "Allowance exceeded");
        require(balances[_from] >= _amount, "Insufficient balance");

        allowances[_from][msg.sender] -= _amount;
        balances[_from] -= _amount;
        balances[_to] += _amount;

        emit BalanceUpdated(_from, balances[_from]);
        emit BalanceUpdated(_to, balances[_to]);
    }

    /**
     * @notice Marks a level as completed for the user
     * @param _level Level number
     */
    function completeLevel(uint256 _level) public {
        require(isRegistered[msg.sender], "Not registered");
        userCompletedLevel[msg.sender][_level] = true;
    }

    /**
     * @notice Checks if user completed a level
     * @param _user User address
     * @param _level Level number
     * @return true if completed, false otherwise
     */
    function hasCompletedLevel(address _user, uint256 _level) public view returns (bool) {
        return userCompletedLevel[_user][_level];
    }

    /**
     * @notice Gets total number of registered users
     * @return Total user count
     */
    function getTotalUsers() public view returns (uint256) {
        return userAddresses.length;
    }

    /**
     * @notice Gets all registered user addresses
     * @return Array of user addresses
     */
    function getAllUsers() public view returns (address[] memory) {
        return userAddresses;
    }

    /**
     * @notice Checks if an address is registered
     * @param _user Address to check
     * @return true if registered, false otherwise
     */
    function checkRegistration(address _user) public view returns (bool) {
        return isRegistered[_user];
    }
}

/**
 * @title AdvancedMappings
 * @notice Demonstrates advanced mapping patterns
 */
contract AdvancedMappings {
    // Mapping of mapping of mapping (3 levels deep)
    mapping(address => mapping(uint256 => mapping(string => bool))) public complexData;
    
    // Mapping with array values
    mapping(address => uint256[]) public userScores;
    mapping(address => string[]) public userTags;

    /**
     * @notice Adds a score for the user
     * @param _score Score to add
     */
    function addScore(uint256 _score) public {
        userScores[msg.sender].push(_score);
    }

    /**
     * @notice Gets all scores for a user
     * @param _user User address
     * @return Array of scores
     */
    function getScores(address _user) public view returns (uint256[] memory) {
        return userScores[_user];
    }

    /**
     * @notice Adds a tag for the user
     * @param _tag Tag to add
     */
    function addTag(string memory _tag) public {
        userTags[msg.sender].push(_tag);
    }

    /**
     * @notice Gets all tags for a user
     * @param _user User address
     * @return Array of tags
     */
    function getTags(address _user) public view returns (string[] memory) {
        return userTags[_user];
    }

    /**
     * @notice Sets complex nested data
     */
    function setComplexData(uint256 _id, string memory _key, bool _value) public {
        complexData[msg.sender][_id][_key] = _value;
    }

    /**
     * @notice Gets complex nested data
     */
    function getComplexData(address _user, uint256 _id, string memory _key) 
        public 
        view 
        returns (bool) 
    {
        return complexData[_user][_id][_key];
    }
}
