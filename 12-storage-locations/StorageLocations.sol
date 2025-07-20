// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title StorageLocations
 * @notice Comprehensive demonstration of data locations in Solidity
 * @dev Shows storage, memory, and calldata with practical examples
 */
contract StorageLocations {
    // ========== STORAGE VARIABLES ==========
    // These are stored permanently on the blockchain

    uint256 public storedNumber;
    string public storedMessage;
    address public storedAddress;
    uint256[] public storedArray;
    mapping(address => uint256) public storedMapping;

    struct Person {
        string name;
        uint256 age;
        address wallet;
    }

    Person public storedPerson;
    Person[] public storedPeople;

    // Events
    event StorageUpdated(string variable, uint256 value);
    event ArrayModified(uint256 index, uint256 value);
    event PersonAdded(string name, uint256 age);

    constructor() {
        storedNumber = 42;
        storedMessage = "Hello Storage";
        storedAddress = msg.sender;
        storedArray = [1, 2, 3, 4, 5];
        storedPerson = Person("Alice", 30, msg.sender);
    }

    // ========== STORAGE OPERATIONS ==========

    /**
     * @notice Update storage variable (costs gas)
     * @param _number New number to store
     */
    function updateStoredNumber(uint256 _number) public {
        storedNumber = _number;
        emit StorageUpdated("storedNumber", _number);
    }

    /**
     * @notice Update storage array element
     * @param _index Index to update
     * @param _value New value
     */
    function updateStoredArray(uint256 _index, uint256 _value) public {
        require(_index < storedArray.length, "Index out of bounds");
        storedArray[_index] = _value;
        emit ArrayModified(_index, _value);
    }

    /**
     * @notice Add person to storage array
     * @param _name Person's name
     * @param _age Person's age
     * @param _wallet Person's wallet
     */
    function addPersonToStorage(string memory _name, uint256 _age, address _wallet) public {
        Person memory newPerson = Person(_name, _age, _wallet);
        storedPeople.push(newPerson);
        emit PersonAdded(_name, _age);
    }

    /**
     * @notice Update person in storage
     * @param _index Index of person to update
     * @param _name New name
     * @param _age New age
     */
    function updatePersonInStorage(uint256 _index, string memory _name, uint256 _age) public {
        require(_index < storedPeople.length, "Index out of bounds");
        storedPeople[_index].name = _name;
        storedPeople[_index].age = _age;
    }

    // ========== MEMORY OPERATIONS ==========

    /**
     * @notice Create and return memory array (no gas cost for storage)
     * @param _size Size of array to create
     * @return Memory array filled with sequential numbers
     */
    function createMemoryArray(uint256 _size) public pure returns (uint256[] memory) {
        uint256[] memory tempArray = new uint256[](_size);

        for (uint256 i = 0; i < _size; i++) {
            tempArray[i] = i + 1;
        }

        return tempArray; // Returns memory array
    }

    /**
     * @notice Process array in memory (modifications don't persist)
     * @param _input Input array
     * @return Sum of all elements
     */
    function processInMemory(uint256[] memory _input) public pure returns (uint256) {
        uint256 sum = 0;

        // Create a copy in memory
        uint256[] memory tempArray = new uint256[](_input.length);
        for (uint256 i = 0; i < _input.length; i++) {
            tempArray[i] = _input[i] * 2; // Modify copy
            sum += tempArray[i];
        }

        // tempArray is discarded after function ends
        return sum;
    }

    /**
     * @notice Create person in memory and return info
     * @param _name Name
     * @param _age Age
     * @param _wallet Wallet
     * @return Person info as strings
     */
    function createPersonInMemory(
        string memory _name,
        uint256 _age,
        address _wallet
    ) public pure returns (string memory info, address wallet) {

        // Create person in memory
        Person memory tempPerson = Person(_name, _age, _wallet);

        // Process data
        info = string(abi.encodePacked(
            "Name: ", tempPerson.name,
            ", Age: ", uintToString(tempPerson.age)
        ));

        return (info, tempPerson.wallet);
    }

    /**
     * @notice Demonstrate memory vs storage behavior
     * @param _modifyStorage Whether to modify storage or just return
     * @return Result based on operation
     */
    function memoryVsStorage(bool _modifyStorage) public returns (string memory) {
        // Create memory copy of storage array
        uint256[] memory memArray = storedArray;

        // Modify memory copy
        if (memArray.length > 0) {
            memArray[0] = 999;
        }

        if (_modifyStorage) {
            // Modify actual storage
            storedArray[0] = 999;
            return "Modified storage";
        } else {
            // Memory modification is lost
            return "Memory modified (storage unchanged)";
        }
    }

    // ========== CALLDATA OPERATIONS ==========

    /**
     * @notice Process calldata array (read-only, gas efficient)
     * @param _data Read-only array in calldata
     * @return Sum of elements
     */
    function processCalldata(uint256[] calldata _data) public pure returns (uint256) {
        uint256 sum = 0;
        for (uint256 i = 0; i < _data.length; i++) {
            sum += _data[i];
        }
        return sum;
    }

    /**
     * @notice Process multiple parameters in calldata
     * @param _numbers Array of numbers
     * @param _message String message
     * @param _user User address
     * @return Processed result
     */
    function processMultipleCalldata(
        uint256[] calldata _numbers,
        string calldata _message,
        address _user
    ) public pure returns (string memory) {

        uint256 sum = 0;
        for (uint256 i = 0; i < _numbers.length; i++) {
            sum += _numbers[i];
        }

        return string(abi.encodePacked(
            "User: ", addressToString(_user),
            ", Message: ", _message,
            ", Sum: ", uintToString(sum)
        ));
    }

    /**
     * @notice External function that uses calldata for efficiency
     * @param _data Large array passed as calldata
     */
    function externalFunction(uint256[] calldata _data) external pure returns (uint256) {
        return _data.length;
    }

    // ========== STORAGE REFERENCE EXAMPLES ==========

    /**
     * @notice Modify storage array via reference
     * @param _index Index to modify
     * @param _value New value
     */
    function modifyStorageReference(uint256 _index, uint256 _value) public {
        // This creates a reference to storage
        uint256[] storage arrayRef = storedArray;

        require(_index < arrayRef.length, "Index out of bounds");
        arrayRef[_index] = _value; // Modifies storage directly

        emit ArrayModified(_index, _value);
    }

    /**
     * @notice Modify struct via storage reference
     * @param _index Index of person
     * @param _newAge New age
     */
    function modifyStructReference(uint256 _index, uint256 _newAge) public {
        // Storage reference to struct
        Person storage personRef = storedPeople[_index];

        require(_index < storedPeople.length, "Index out of bounds");
        personRef.age = _newAge; // Modifies storage directly
    }

    /**
     * @notice Push to storage array via reference
     * @param _value Value to add
     */
    function pushToStorageReference(uint256 _value) public {
        uint256[] storage arrayRef = storedArray;
        arrayRef.push(_value);
        emit ArrayModified(arrayRef.length - 1, _value);
    }

    // ========== COST COMPARISON EXAMPLES ==========

    /**
     * @notice Storage operation (expensive)
     */
    function storageOperation(uint256 _value) public {
        storedNumber = _value; // ~20,000 gas
    }

    /**
     * @notice Memory operation (cheap)
     * @param _value Value to process
     * @return Processed value
     */
    function memoryOperation(uint256 _value) public pure returns (uint256) {
        uint256 temp = _value * 2; // ~3 gas
        return temp;
    }

    /**
     * @notice Calldata operation (cheapest for reading)
     * @param _data Data to read
     * @return First element
     */
    function calldataOperation(uint256[] calldata _data) public pure returns (uint256) {
        return _data.length > 0 ? _data[0] : 0; // ~3 gas
    }

    // ========== PRACTICAL PATTERNS ==========

    /**
     * @notice Batch update using memory array first
     * @param _indices Indices to update
     * @param _values Values to set
     */
    function batchUpdate(uint256[] memory _indices, uint256[] memory _values) public {
        require(_indices.length == _values.length, "Arrays length mismatch");

        // Validate all indices first (memory operations)
        for (uint256 i = 0; i < _indices.length; i++) {
            require(_indices[i] < storedArray.length, "Index out of bounds");
        }

        // Then perform storage operations
        for (uint256 i = 0; i < _indices.length; i++) {
            storedArray[_indices[i]] = _values[i];
            emit ArrayModified(_indices[i], _values[i]);
        }
    }

    /**
     * @notice Efficient data processing with mixed locations
     * @param _input Input data in calldata
     * @param _multiplier Multiplier for processing
     * @return Processed results
     */
    function efficientProcessing(
        uint256[] calldata _input,
        uint256 _multiplier
    ) public pure returns (uint256[] memory) {

        // Create result array in memory
        uint256[] memory result = new uint256[](_input.length);

        // Process each element
        for (uint256 i = 0; i < _input.length; i++) {
            result[i] = _input[i] * _multiplier;
        }

        return result;
    }

    /**
     * @notice Complex struct operations with different locations
     * @param _people People data in memory
     * @return Number of valid people added
     */
    function addMultiplePeople(Person[] memory _people) public returns (uint256) {
        uint256 added = 0;

        for (uint256 i = 0; i < _people.length; i++) {
            // Validate in memory
            if (_people[i].age >= 18 && _people[i].age <= 120) {
                // Add to storage
                storedPeople.push(_people[i]);
                added++;
            }
        }

        return added;
    }

    // ========== HELPER FUNCTIONS ==========

    /**
     * @notice Convert uint256 to string
     * @param _value Value to convert
     * @return String representation
     */
    function uintToString(uint256 _value) internal pure returns (string memory) {
        if (_value == 0) {
            return "0";
        }

        uint256 temp = _value;
        uint256 digits;

        while (temp != 0) {
            digits++;
            temp /= 10;
        }

        bytes memory buffer = new bytes(digits);

        while (_value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(_value % 10)));
            _value /= 10;
        }

        return string(buffer);
    }

    /**
     * @notice Convert address to string
     * @param _addr Address to convert
     * @return String representation
     */
    function addressToString(address _addr) internal pure returns (string memory) {
        bytes memory addressBytes = abi.encodePacked(_addr);
        bytes memory hexString = new bytes(42); // 0x + 40 hex chars

        hexString[0] = '0';
        hexString[1] = 'x';

        for (uint256 i = 0; i < 20; i++) {
            uint8 byteValue = uint8(addressBytes[i]);
            hexString[2 + i * 2] = getHexChar(byteValue >> 4);
            hexString[3 + i * 2] = getHexChar(byteValue & 0x0f);
        }

        return string(hexString);
    }

    /**
     * @notice Get hex character for nibble
     * @param _nibble 4-bit value
     * @return Hex character
     */
    function getHexChar(uint8 _nibble) internal pure returns (bytes1) {
        if (_nibble < 10) {
            return bytes1(uint8(_nibble + 48)); // 0-9
        } else {
            return bytes1(uint8(_nibble + 87)); // a-f
        }
    }
}

/**
 * @title StorageOptimization
 * @notice Demonstrates gas optimization techniques with data locations
 */
contract StorageOptimization {
    // Packed storage for gas efficiency
    uint128 public a;
    uint128 public b;
    uint256 public c; // This gets its own slot

    // Unpacked storage (less efficient)
    uint256 public x;
    uint256 public y;
    uint256 public z;

    /**
     * @notice Packed storage update (more efficient)
     * @param _a New value for a
     * @param _b New value for b
     */
    function updatePacked(uint128 _a, uint128 _b) public {
        a = _a;
        b = _b;
        // a and b share a storage slot
    }

    /**
     * @notice Unpacked storage update (less efficient)
     * @param _x New value for x
     * @param _y New value for y
     */
    function updateUnpacked(uint256 _x, uint256 _y) public {
        x = _x;
        y = _y;
        // x and y use separate slots
    }

    /**
     * @notice Memory-efficient processing
     * @param _data Input data
     * @return Processed result
     */
    function memoryEfficient(uint256[] calldata _data) external pure returns (uint256) {
        uint256 result = 0;

        // Process directly from calldata (no memory copy)
        for (uint256 i = 0; i < _data.length; i++) {
            result += _data[i];
        }

        return result;
    }

    /**
     * @notice Storage-efficient batch operation
     * @param _updates Updates to apply
     */
    function batchUpdateStorage(uint256[] calldata _updates) external {
        // Process in batches to avoid gas limits
        uint256 batchSize = 50;

        for (uint256 i = 0; i < _updates.length; i += batchSize) {
            uint256 end = i + batchSize < _updates.length ? i + batchSize : _updates.length;

            // Process batch
            for (uint256 j = i; j < end; j++) {
                // Apply update to storage
                if (j < 10) { // Example condition
                    c = _updates[j];
                }
            }
        }
    }
}
