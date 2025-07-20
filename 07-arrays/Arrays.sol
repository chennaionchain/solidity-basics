// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ArrayExamples
 * @notice Comprehensive demonstration of arrays in Solidity
 * @dev Shows fixed arrays, dynamic arrays, and various array operations
 */
contract ArrayExamples {
    // Fixed-size arrays
    uint256[5] public fixedArray;
    string[3] public names;

    // Dynamic arrays
    uint256[] public dynamicArray;
    address[] public users;
    string[] public messages;

    // Events
    event ElementAdded(uint256 value);
    event ElementRemoved(uint256 index);
    event ArrayCleared();

    /**
     * @notice Constructor initializes some arrays
     */
    constructor() {
        // Initialize fixed array
        fixedArray = [1, 2, 3, 4, 5];
        
        // Initialize names
        names = ["Alice", "Bob", "Charlie"];
        
        // Add some initial values to dynamic array
        dynamicArray.push(10);
        dynamicArray.push(20);
        dynamicArray.push(30);
    }

    // ========== DYNAMIC ARRAY OPERATIONS ==========

    /**
     * @notice Adds an element to the dynamic array
     * @param _value Value to add
     */
    function addElement(uint256 _value) public {
        dynamicArray.push(_value);
        emit ElementAdded(_value);
    }

    /**
     * @notice Removes the last element from the array
     */
    function removeLastElement() public {
        require(dynamicArray.length > 0, "Array is empty");
        dynamicArray.pop();
        emit ElementRemoved(dynamicArray.length);
    }

    /**
     * @notice Gets the length of the dynamic array
     * @return Length of the array
     */
    function getArrayLength() public view returns (uint256) {
        return dynamicArray.length;
    }

    /**
     * @notice Gets an element at a specific index
     * @param _index Index to retrieve
     * @return Value at the index
     */
    function getElement(uint256 _index) public view returns (uint256) {
        require(_index < dynamicArray.length, "Index out of bounds");
        return dynamicArray[_index];
    }

    /**
     * @notice Updates an element at a specific index
     * @param _index Index to update
     * @param _value New value
     */
    function updateElement(uint256 _index, uint256 _value) public {
        require(_index < dynamicArray.length, "Index out of bounds");
        dynamicArray[_index] = _value;
    }

    /**
     * @notice Deletes an element (sets it to 0, doesn't change length)
     * @param _index Index to delete
     */
    function deleteElement(uint256 _index) public {
        require(_index < dynamicArray.length, "Index out of bounds");
        delete dynamicArray[_index];
    }

    /**
     * @notice Gets the entire dynamic array
     * @return The complete array
     */
    function getFullArray() public view returns (uint256[] memory) {
        return dynamicArray;
    }

    /**
     * @notice Clears the entire array
     */
    function clearArray() public {
        delete dynamicArray;
        emit ArrayCleared();
    }

    // ========== ARRAY ALGORITHMS ==========

    /**
     * @notice Calculates the sum of all elements
     * @return Sum of array elements
     */
    function sumArray() public view returns (uint256) {
        uint256 sum = 0;
        for (uint256 i = 0; i < dynamicArray.length; i++) {
            sum += dynamicArray[i];
        }
        return sum;
    }

    /**
     * @notice Finds the maximum value in the array
     * @return Maximum value
     */
    function findMax() public view returns (uint256) {
        require(dynamicArray.length > 0, "Array is empty");
        
        uint256 max = dynamicArray[0];
        for (uint256 i = 1; i < dynamicArray.length; i++) {
            if (dynamicArray[i] > max) {
                max = dynamicArray[i];
            }
        }
        return max;
    }

    /**
     * @notice Finds the minimum value in the array
     * @return Minimum value
     */
    function findMin() public view returns (uint256) {
        require(dynamicArray.length > 0, "Array is empty");
        
        uint256 min = dynamicArray[0];
        for (uint256 i = 1; i < dynamicArray.length; i++) {
            if (dynamicArray[i] < min) {
                min = dynamicArray[i];
            }
        }
        return min;
    }

    /**
     * @notice Checks if a value exists in the array
     * @param _value Value to search for
     * @return true if found, false otherwise
     */
    function contains(uint256 _value) public view returns (bool) {
        for (uint256 i = 0; i < dynamicArray.length; i++) {
            if (dynamicArray[i] == _value) {
                return true;
            }
        }
        return false;
    }

    /**
     * @notice Finds the index of a value
     * @param _value Value to search for
     * @return index Index of the value (-1 if not found, represented as max uint)
     * @return found Whether the value was found
     */
    function indexOf(uint256 _value) public view returns (uint256 index, bool found) {
        for (uint256 i = 0; i < dynamicArray.length; i++) {
            if (dynamicArray[i] == _value) {
                return (i, true);
            }
        }
        return (0, false);
    }

    // ========== MEMORY ARRAYS ==========

    /**
     * @notice Creates and returns a memory array
     * @param _size Size of the array to create
     * @return A new array filled with sequential numbers
     */
    function createMemoryArray(uint256 _size) public pure returns (uint256[] memory) {
        uint256[] memory arr = new uint256[](_size);
        for (uint256 i = 0; i < _size; i++) {
            arr[i] = i + 1;
        }
        return arr;
    }

    /**
     * @notice Reverses the dynamic array
     * @return Reversed array
     */
    function reverseArray() public view returns (uint256[] memory) {
        uint256[] memory reversed = new uint256[](dynamicArray.length);
        for (uint256 i = 0; i < dynamicArray.length; i++) {
            reversed[i] = dynamicArray[dynamicArray.length - 1 - i];
        }
        return reversed;
    }

    // ========== STRING ARRAY OPERATIONS ==========

    /**
     * @notice Adds a message to the messages array
     * @param _message Message to add
     */
    function addMessage(string memory _message) public {
        messages.push(_message);
    }

    /**
     * @notice Gets all messages
     * @return Array of messages
     */
    function getAllMessages() public view returns (string[] memory) {
        return messages;
    }

    /**
     * @notice Gets the number of messages
     * @return Message count
     */
    function getMessageCount() public view returns (uint256) {
        return messages.length;
    }

    // ========== ADDRESS ARRAY OPERATIONS ==========

    /**
     * @notice Adds a user address
     * @param _user User address to add
     */
    function addUser(address _user) public {
        require(_user != address(0), "Invalid address");
        users.push(_user);
    }

    /**
     * @notice Checks if an address is a user
     * @param _user Address to check
     * @return true if user exists, false otherwise
     */
    function isUser(address _user) public view returns (bool) {
        for (uint256 i = 0; i < users.length; i++) {
            if (users[i] == _user) {
                return true;
            }
        }
        return false;
    }

    /**
     * @notice Gets all users
     * @return Array of user addresses
     */
    function getAllUsers() public view returns (address[] memory) {
        return users;
    }
}

/**
 * @title ByteArrayExamples
 * @notice Demonstrates byte arrays (bytes and bytes32)
 */
contract ByteArrayExamples {
    bytes public dynamicBytes;
    bytes32 public fixedBytes;

    /**
     * @notice Sets dynamic bytes
     * @param _data Data to set
     */
    function setDynamicBytes(bytes memory _data) public {
        dynamicBytes = _data;
    }

    /**
     * @notice Gets dynamic bytes length
     * @return Length of bytes array
     */
    function getDynamicBytesLength() public view returns (uint256) {
        return dynamicBytes.length;
    }

    /**
     * @notice Sets fixed bytes32
     * @param _data Data to set
     */
    function setFixedBytes(bytes32 _data) public {
        fixedBytes = _data;
    }

    /**
     * @notice Converts string to bytes
     * @param _str String to convert
     * @return Bytes representation
     */
    function stringToBytes(string memory _str) public pure returns (bytes memory) {
        return bytes(_str);
    }
}
