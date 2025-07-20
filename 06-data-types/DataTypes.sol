// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title DataTypes
 * @notice Comprehensive demonstration of Solidity data types
 * @dev Shows all fundamental data types with practical examples
 */
contract DataTypes {
    // ========== VALUE TYPES ==========

    // Boolean - true or false
    bool public isActive;
    bool public isComplete;

    // Integer types (signed and unsigned)
    uint8 public smallNumber;     // 0 to 255
    uint256 public bigNumber;     // 0 to 2^256-1
    int8 public negativeNumber;   // -128 to 127
    int256 public signedNumber;   // -2^255 to 2^255-1

    // Address types
    address public owner;
    address payable public payableAddress;

    // Bytes (fixed-size byte arrays)
    bytes1 public singleByte;
    bytes32 public fixedBytes;

    // Enums
    enum Status { Pending, Active, Completed, Cancelled }
    Status public currentStatus;

    // Events
    event BooleanUpdated(string variable, bool value);
    event NumberUpdated(string variable, int256 value);
    event AddressUpdated(string variable, address value);
    event StatusChanged(Status oldStatus, Status newStatus);

    constructor() {
        // Initialize with default values
        isActive = true;
        isComplete = false;
        smallNumber = 42;
        bigNumber = 1000000;
        negativeNumber = -10;
        signedNumber = -500;
        owner = msg.sender;
        singleByte = 0x41;  // 'A' in ASCII
        fixedBytes = "Hello, Solidity!";
        currentStatus = Status.Pending;
    }

    // ========== BOOLEAN OPERATIONS ==========

    /**
     * @notice Toggles the isActive boolean
     */
    function toggleActive() public {
        isActive = !isActive;
        emit BooleanUpdated("isActive", isActive);
    }

    /**
     * @notice Sets completion status
     * @param _complete New completion status
     */
    function setComplete(bool _complete) public {
        isComplete = _complete;
        emit BooleanUpdated("isComplete", _complete);
    }

    /**
     * @notice Checks if both conditions are true
     * @return true if both isActive and isComplete are true
     */
    function areBothTrue() public view returns (bool) {
        return isActive && isComplete;
    }

    /**
     * @notice Checks if either condition is true
     * @return true if either isActive or isComplete is true
     */
    function isEitherTrue() public view returns (bool) {
        return isActive || isComplete;
    }

    // ========== INTEGER OPERATIONS ==========

    /**
     * @notice Increments small number (uint8)
     */
    function incrementSmallNumber() public {
        // Careful with overflow! Solidity ^0.8.0 has built-in overflow protection
        if (smallNumber < 255) {
            smallNumber++;
            emit NumberUpdated("smallNumber", smallNumber);
        }
    }

    /**
     * @notice Sets big number
     * @param _number New big number value
     */
    function setBigNumber(uint256 _number) public {
        bigNumber = _number;
        emit NumberUpdated("bigNumber", _number);
    }

    /**
     * @notice Sets negative number
     * @param _number New negative number value
     */
    function setNegativeNumber(int8 _number) public {
        negativeNumber = _number;
        emit NumberUpdated("negativeNumber", _number);
    }

    /**
     * @notice Performs arithmetic operations
     * @param a First number
     * @param b Second number
     * @return sum Addition result
     * @return difference Subtraction result
     * @return product Multiplication result
     * @return quotient Division result
     */
    function arithmeticOperations(uint256 a, uint256 b) public pure returns (
        uint256 sum,
        uint256 difference,
        uint256 product,
        uint256 quotient
    ) {
        require(b != 0, "Cannot divide by zero");
        return (a + b, a - b, a * b, a / b);
    }

    // ========== ADDRESS OPERATIONS ==========

    /**
     * @notice Sets the owner address
     * @param _newOwner New owner address
     */
    function setOwner(address _newOwner) public {
        require(_newOwner != address(0), "Invalid address");
        owner = _newOwner;
        emit AddressUpdated("owner", _newOwner);
    }

    /**
     * @notice Sets payable address
     * @param _payableAddr New payable address
     */
    function setPayableAddress(address payable _payableAddr) public {
        payableAddress = _payableAddr;
        emit AddressUpdated("payableAddress", _payableAddr);
    }

    /**
     * @notice Gets address information
     * @return ownerAddr Current owner
     * @return payableAddr Current payable address
     * @return contractAddr This contract's address
     * @return senderAddr Caller's address
     */
    function getAddressInfo() public view returns (
        address ownerAddr,
        address payableAddr,
        address contractAddr,
        address senderAddr
    ) {
        return (owner, payableAddress, address(this), msg.sender);
    }

    // ========== BYTES OPERATIONS ==========

    /**
     * @notice Sets single byte value
     * @param _byte New byte value
     */
    function setSingleByte(bytes1 _byte) public {
        singleByte = _byte;
    }

    /**
     * @notice Sets fixed bytes value
     * @param _bytes New bytes32 value
     */
    function setFixedBytes(bytes32 _bytes) public {
        fixedBytes = _bytes;
    }

    /**
     * @notice Gets byte information
     * @return single The single byte
     * @return fixed The fixed bytes
     * @return length Length of fixed bytes
     */
    function getByteInfo() public view returns (
        bytes1 single,
        bytes32 fixed,
        uint256 length
    ) {
        return (singleByte, fixedBytes, fixedBytes.length);
    }

    // ========== ENUM OPERATIONS ==========

    /**
     * @notice Sets the status to Active
     */
    function activate() public {
        Status oldStatus = currentStatus;
        currentStatus = Status.Active;
        emit StatusChanged(oldStatus, currentStatus);
    }

    /**
     * @notice Sets the status to Completed
     */
    function complete() public {
        Status oldStatus = currentStatus;
        currentStatus = Status.Completed;
        emit StatusChanged(oldStatus, currentStatus);
    }

    /**
     * @notice Cancels the current operation
     */
    function cancel() public {
        Status oldStatus = currentStatus;
        currentStatus = Status.Cancelled;
        emit StatusChanged(oldStatus, currentStatus);
    }

    /**
     * @notice Gets status information
     * @return status Current status
     * @return statusString String representation of status
     * @return isPending True if status is Pending
     * @return isActive True if status is Active
     */
    function getStatusInfo() public view returns (
        Status status,
        string memory statusString,
        bool isPending,
        bool isActive
    ) {
        string memory statusStr;
        if (currentStatus == Status.Pending) {
            statusStr = "Pending";
        } else if (currentStatus == Status.Active) {
            statusStr = "Active";
        } else if (currentStatus == Status.Completed) {
            statusStr = "Completed";
        } else if (currentStatus == Status.Cancelled) {
            statusStr = "Cancelled";
        }

        return (
            currentStatus,
            statusStr,
            currentStatus == Status.Pending,
            currentStatus == Status.Active
        );
    }
}

/**
 * @title ReferenceTypes
 * @notice Demonstrates reference types (strings, arrays, structs)
 * @dev Shows how reference types work in Solidity
 */
contract ReferenceTypes {
    // String (dynamic array of bytes)
    string public message;

    // Dynamic arrays
    uint256[] public numbers;
    address[] public addresses;

    // Fixed arrays
    uint256[5] public fixedNumbers;
    address[3] public fixedAddresses;

    // Struct definition
    struct Person {
        string name;
        uint256 age;
        address wallet;
        bool isActive;
    }

    // Struct instances
    Person public defaultPerson;
    Person[] public people;

    // Mapping
    mapping(address => Person) public addressToPerson;

    // Events
    event MessageUpdated(string oldMessage, string newMessage);
    event PersonAdded(string name, uint256 age, address wallet);
    event NumberAdded(uint256 number, uint256 newLength);

    constructor() {
        message = "Hello, Reference Types!";
        // Initialize fixed arrays with some values
        fixedNumbers = [1, 2, 3, 4, 5];
        fixedAddresses = [address(0x1), address(0x2), address(0x3)];
    }

    // ========== STRING OPERATIONS ==========

    /**
     * @notice Updates the message
     * @param _newMessage New message to set
     */
    function setMessage(string memory _newMessage) public {
        string memory oldMessage = message;
        message = _newMessage;
        emit MessageUpdated(oldMessage, _newMessage);
    }

    /**
     * @notice Gets message length
     * @return The length of the message
     */
    function getMessageLength() public view returns (uint256) {
        return bytes(message).length;
    }

    /**
     * @notice Concatenates two strings
     * @param str1 First string
     * @param str2 Second string
     * @return The concatenated result
     */
    function concatenateStrings(string memory str1, string memory str2)
        public
        pure
        returns (string memory)
    {
        return string(abi.encodePacked(str1, " ", str2));
    }

    // ========== DYNAMIC ARRAY OPERATIONS ==========

    /**
     * @notice Adds a number to the dynamic array
     * @param _number Number to add
     */
    function addNumber(uint256 _number) public {
        numbers.push(_number);
        emit NumberAdded(_number, numbers.length);
    }

    /**
     * @notice Removes the last number from the array
     */
    function removeLastNumber() public {
        require(numbers.length > 0, "Array is empty");
        numbers.pop();
    }

    /**
     * @notice Gets array information
     * @return length Current array length
     * @return firstElement First element (if exists)
     * @return lastElement Last element (if exists)
     */
    function getArrayInfo() public view returns (
        uint256 length,
        uint256 firstElement,
        uint256 lastElement
    ) {
        uint256 first = 0;
        uint256 last = 0;

        if (numbers.length > 0) {
            first = numbers[0];
            last = numbers[numbers.length - 1];
        }

        return (numbers.length, first, last);
    }

    // ========== STRUCT OPERATIONS ==========

    /**
     * @notice Adds a new person
     * @param _name Person's name
     * @param _age Person's age
     * @param _wallet Person's wallet address
     */
    function addPerson(string memory _name, uint256 _age, address _wallet) public {
        Person memory newPerson = Person({
            name: _name,
            age: _age,
            wallet: _wallet,
            isActive: true
        });

        people.push(newPerson);
        addressToPerson[_wallet] = newPerson;

        emit PersonAdded(_name, _age, _wallet);
    }

    /**
     * @notice Gets person count
     * @return Number of people stored
     */
    function getPersonCount() public view returns (uint256) {
        return people.length;
    }

    /**
     * @notice Gets person by index
     * @param index Array index
     * @return name Person's name
     * @return age Person's age
     * @return wallet Person's wallet
     * @return isActive Person's active status
     */
    function getPerson(uint256 index) public view returns (
        string memory name,
        uint256 age,
        address wallet,
        bool isActive
    ) {
        require(index < people.length, "Index out of bounds");
        Person memory person = people[index];
        return (person.name, person.age, person.wallet, person.isActive);
    }

    /**
     * @notice Gets person by wallet address
     * @param _wallet Wallet address to lookup
     * @return name Person's name
     * @return age Person's age
     * @return isActive Person's active status
     */
    function getPersonByWallet(address _wallet) public view returns (
        string memory name,
        uint256 age,
        bool isActive
    ) {
        Person memory person = addressToPerson[_wallet];
        return (person.name, person.age, person.isActive);
    }
}

/**
 * @title TypeConversions
 * @notice Demonstrates type conversions in Solidity
 * @dev Shows implicit and explicit type conversions
 */
contract TypeConversions {
    uint256 public bigNumber;
    uint8 public smallNumber;
    address public addr;
    bool public flag;

    event ConversionPerformed(string conversionType, uint256 result);

    constructor() {
        bigNumber = 1000;
        smallNumber = 42;
        addr = msg.sender;
        flag = true;
    }

    /**
     * @notice Demonstrates implicit conversions (smaller to larger types)
     */
    function implicitConversions() public view returns (
        uint256 fromUint8,
        int256 fromInt8,
        bytes32 fromBytes1
    ) {
        uint8 small = 255;
        int8 negative = -10;
        bytes1 single = 0xFF;

        // These convert implicitly
        return (
            uint256(small),     // uint8 to uint256
            int256(negative),   // int8 to int256
            bytes32(single)     // bytes1 to bytes32 (pads with zeros)
        );
    }

    /**
     * @notice Demonstrates explicit conversions (larger to smaller types)
     */
    function explicitConversions() public view returns (
        uint8 fromUint256,
        int8 fromInt256,
        bytes1 fromBytes32
    ) {
        // These require explicit casting (be careful of overflow!)
        return (
            uint8(bigNumber % 256),    // uint256 to uint8 (with modulo)
            int8(int256(smallNumber)), // uint8 to int8
            bytes1(fixedBytes)         // bytes32 to bytes1 (takes first byte)
        );
    }

    /**
     * @notice Converts address to uint256 and back
     * @return uintFromAddr Address as uint256
     * @return addrFromUint Uint256 as address
     */
    function addressConversions() public view returns (
        uint256 uintFromAddr,
        address addrFromUint
    ) {
        // Address to uint256
        uint256 addrAsUint = uint256(uint160(addr));

        // Uint256 to address (be careful!)
        address uintAsAddr = address(uint160(bigNumber));

        return (addrAsUint, uintAsAddr);
    }

    /**
     * @notice Converts between numeric types
     * @param input Input number
     * @return asUint8 As uint8
     * @return asInt256 As int256
     */
    function numericConversions(uint256 input) public pure returns (
        uint8 asUint8,
        int256 asInt256
    ) {
        // Careful: these can overflow!
        return (
            uint8(input % 256),    // uint256 to uint8 with modulo
            int256(input)          // uint256 to int256
        );
    }

    // Fixed bytes for demonstration
    bytes32 public fixedBytes = "Hello Conversions!";
}
