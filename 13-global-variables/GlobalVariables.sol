// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title GlobalVariables
 * @notice Comprehensive demonstration of Solidity global variables and functions
 * @dev Shows all major global variables: msg, block, tx, and abi
 */
contract GlobalVariables {
    // State variables to store global data
    address public lastCaller;
    uint256 public lastTimestamp;
    uint256 public lastBlockNumber;
    uint256 public transactionCount;
    bytes public lastCallData;
    uint256 public lastGasPrice;
    uint256 public lastValue;

    // Access control
    address public owner;
    mapping(address => uint256) public userCallCount;

    // Events
    event FunctionCalled(
        address indexed caller,
        uint256 timestamp,
        uint256 blockNumber,
        uint256 gasLeft,
        bytes data
    );

    event PaymentReceived(
        address indexed sender,
        uint256 value,
        uint256 gasPrice
    );

    constructor() {
        owner = msg.sender;
    }

    // ========== MSG OBJECT ==========

    /**
     * @notice Demonstrates msg.sender - address of caller
     */
    function recordCaller() public {
        lastCaller = msg.sender;
        userCallCount[msg.sender]++;

        emit FunctionCalled(
            msg.sender,
            block.timestamp,
            block.number,
            gasleft(),
            msg.data
        );
    }

    /**
     * @notice Shows msg.value - ETH sent with transaction
     */
    function recordPayment() public payable {
        lastValue = msg.value;
        lastCaller = msg.sender;

        emit PaymentReceived(
            msg.sender,
            msg.value,
            tx.gasprice
        );
    }

    /**
     * @notice Demonstrates msg.data - call data
     */
    function recordCallData() public {
        lastCallData = msg.data;
        lastCaller = msg.sender;
    }

    /**
     * @notice Shows msg.sig - function selector
     * @return Function selector (first 4 bytes of msg.data)
     */
    function getFunctionSelector() public view returns (bytes4) {
        return msg.sig;
    }

    // ========== BLOCK OBJECT ==========

    /**
     * @notice Records current block information
     */
    function recordBlockInfo() public {
        lastTimestamp = block.timestamp;
        lastBlockNumber = block.number;
        transactionCount++;
    }

    /**
     * @notice Shows block.difficulty (legacy - now prevrandao)
     * @return Block difficulty/randomness
     */
    function getBlockDifficulty() public view returns (uint256) {
        return block.prevrandao; // block.difficulty in older versions
    }

    /**
     * @notice Shows block gas limit
     * @return Current block gas limit
     */
    function getBlockGasLimit() public view returns (uint256) {
        return block.gaslimit;
    }

    /**
     * @notice Shows block base fee (EIP-1559)
     * @return Current block base fee
     */
    function getBlockBaseFee() public view returns (uint256) {
        return block.basefee;
    }

    /**
     * @notice Shows block.coinbase - miner address
     * @return Block miner address
     */
    function getBlockMiner() public view returns (address) {
        return block.coinbase;
    }

    /**
     * @notice Shows block.chainid - network ID
     * @return Chain ID
     */
    function getChainId() public view returns (uint256) {
        return block.chainid;
    }

    // ========== TX OBJECT ==========

    /**
     * @notice Records transaction information
     */
    function recordTransactionInfo() public payable {
        lastGasPrice = tx.gasprice;
        lastValue = msg.value;
        lastCaller = msg.sender;

        emit PaymentReceived(msg.sender, msg.value, tx.gasprice);
    }

    /**
     * @notice Shows tx.origin - transaction originator
     * @return Original transaction sender
     */
    function getTransactionOrigin() public view returns (address) {
        return tx.origin;
    }

    // ========== GAS FUNCTIONS ==========

    /**
     * @notice Shows gasleft() - remaining gas
     * @return Remaining gas in current call
     */
    function getRemainingGas() public view returns (uint256) {
        return gasleft();
    }

    /**
     * @notice Demonstrates gas usage tracking
     * @return Gas used by this function
     */
    function measureGasUsage() public returns (uint256) {
        uint256 startGas = gasleft();

        // Perform some operations
        uint256 sum = 0;
        for (uint256 i = 0; i < 100; i++) {
            sum += i;
        }

        uint256 endGas = gasleft();
        uint256 gasUsed = startGas - endGas;

        return gasUsed;
    }

    // ========== ABI FUNCTIONS ==========

    /**
     * @notice Demonstrates abi.encode - convert to bytes
     * @param _number Number to encode
     * @param _text Text to encode
     * @return Encoded bytes
     */
    function encodeData(uint256 _number, string memory _text) public pure returns (bytes memory) {
        return abi.encode(_number, _text);
    }

    /**
     * @notice Shows abi.encodePacked - compact encoding
     * @param _a First value
     * @param _b Second value
     * @return Packed bytes
     */
    function encodePacked(uint256 _a, uint256 _b) public pure returns (bytes memory) {
        return abi.encodePacked(_a, _b);
    }

    /**
     * @notice Demonstrates abi.decode - convert from bytes
     * @param _data Encoded data
     * @return Decoded values
     */
    function decodeData(bytes memory _data) public pure returns (uint256, string memory) {
        return abi.decode(_data, (uint256, string));
    }

    /**
     * @notice Shows abi.encodeWithSelector - encode function call
     * @param _target Target address
     * @param _amount Amount to send
     * @return Encoded function call
     */
    function encodeFunctionCall(address _target, uint256 _amount) public pure returns (bytes memory) {
        return abi.encodeWithSelector(
            bytes4(keccak256("transfer(address,uint256)")),
            _target,
            _amount
        );
    }

    /**
     * @notice Demonstrates abi.encodeWithSignature
     * @param _to Recipient
     * @param _amount Amount
     * @return Encoded call with signature
     */
    function encodeWithSignature(address _to, uint256 _amount) public pure returns (bytes memory) {
        return abi.encodeWithSignature("transfer(address,uint256)", _to, _amount);
    }

    // ========== PRACTICAL EXAMPLES ==========

    /**
     * @notice Access control using msg.sender
     */
    function ownerOnlyFunction() public view {
        require(msg.sender == owner, "Only owner can call this");
        // Function logic here
    }

    /**
     * @notice Time-based function using block.timestamp
     */
    function timeLockedFunction() public view returns (bool) {
        return block.timestamp >= lastTimestamp + 1 days;
    }

    /**
     * @notice Gas-aware function
     */
    function gasAwareFunction() public view returns (uint256) {
        uint256 gasStart = gasleft();

        // Some operations
        uint256 result = 0;
        for (uint256 i = 0; i < 10; i++) {
            result += i;
        }

        uint256 gasUsed = gasStart - gasleft();
        return gasUsed;
    }

    /**
     * @notice Multi-sig style function using transaction data
     */
    function validateTransaction(bytes memory _signature) public view returns (bool) {
        // In real implementation, would verify signature against msg.data
        bytes32 messageHash = keccak256(abi.encodePacked(
            address(this),
            msg.sender,
            block.timestamp
        ));

        // Simplified validation
        return _signature.length == 65; // Typical signature length
    }

    /**
     * @notice Chain-aware function
     */
    function isMainnet() public view returns (bool) {
        return block.chainid == 1; // Ethereum mainnet
    }

    /**
     * @notice Block-aware lottery function
     */
    function getRandomNumber() public view returns (uint256) {
        // WARNING: This is NOT secure for production use!
        // Use Chainlink VRF or similar for real randomness
        return uint256(keccak256(abi.encodePacked(
            block.timestamp,
            block.prevrandao,
            msg.sender
        )));
    }

    // ========== BLOCKCHAIN INTERACTION EXAMPLES ==========

    /**
     * @notice Send ETH using call (recommended method)
     * @param _to Recipient address
     * @param _amount Amount to send
     */
    function sendEther(address payable _to, uint256 _amount) public {
        require(address(this).balance >= _amount, "Insufficient balance");

        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed");
    }

    /**
     * @notice Get contract balance
     * @return Contract's ETH balance
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @notice Self-destruct (use with extreme caution!)
     */
    function selfDestruct() public {
        require(msg.sender == owner, "Only owner can destroy");
        selfdestruct(payable(owner));
    }

    // ========== ADVANCED GLOBAL VARIABLE USAGE ==========

    /**
     * @notice Comprehensive logging function
     */
    function logTransaction() public payable returns (
        address caller,
        uint256 value,
        uint256 timestamp,
        uint256 blockNum,
        uint256 gasPrice,
        bytes4 functionSig
    ) {
        emit FunctionCalled(
            msg.sender,
            block.timestamp,
            block.number,
            gasleft(),
            msg.data
        );

        return (
            msg.sender,
            msg.value,
            block.timestamp,
            block.number,
            tx.gasprice,
            msg.sig
        );
    }

    /**
     * @notice Block properties summary
     */
    function getBlockSummary() public view returns (
        uint256 number,
        uint256 timestamp,
        uint256 gasLimit,
        uint256 baseFee,
        uint256 difficulty,
        address coinbase,
        uint256 chainId
    ) {
        return (
            block.number,
            block.timestamp,
            block.gaslimit,
            block.basefee,
            block.prevrandao,
            block.coinbase,
            block.chainid
        );
    }

    /**
     * @notice Transaction properties summary
     */
    function getTransactionSummary() public view returns (
        address origin,
        uint256 gasPrice
    ) {
        return (
            tx.origin,
            tx.gasprice
        );
    }

    /**
     * @notice Message properties summary
     */
    function getMessageSummary() public view returns (
        address sender,
        uint256 value,
        bytes memory data,
        bytes4 sig
    ) {
        return (
            msg.sender,
            msg.value,
            msg.data,
            msg.sig
        );
    }

    // ========== SECURITY EXAMPLES ==========

    /**
     * @notice Secure withdrawal with checks
     */
    function secureWithdraw(uint256 _amount) public {
        // Check sender
        require(msg.sender != address(0), "Invalid sender");

        // Check balance
        require(address(this).balance >= _amount, "Insufficient balance");

        // Check authorization (simplified)
        require(userCallCount[msg.sender] > 0, "Not authorized");

        // Check gas (prevent griefing)
        require(gasleft() > 21000, "Insufficient gas");

        // External call last (checks-effects-interactions)
        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Transfer failed");
    }

    /**
     * @notice Time-locked function
     */
    function timeLockedAction() public {
        require(block.timestamp >= lastTimestamp + 1 hours, "Too early");
        lastTimestamp = block.timestamp;

        // Perform action
        transactionCount++;
    }

    /**
     * @notice Chain-specific behavior
     */
    function chainSpecificFunction() public view returns (string memory) {
        if (block.chainid == 1) {
            return "Running on Ethereum Mainnet";
        } else if (block.chainid == 5) {
            return "Running on Goerli Testnet";
        } else if (block.chainid == 11155111) {
            return "Running on Sepolia Testnet";
        } else {
            return "Running on Unknown Network";
        }
    }
}

/**
 * @title GlobalFunctionsDemo
 * @notice Demonstrates other global functions and utilities
 */
contract GlobalFunctionsDemo {
    bytes32 public hash;
    address public recoveredAddress;

    /**
     * @notice Demonstrates keccak256 hashing
     * @param _data Data to hash
     * @return Hash of the data
     */
    function hashData(string memory _data) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(_data));
    }

    /**
     * @notice Shows sha256 hashing
     * @param _data Data to hash
     * @return SHA256 hash
     */
    function sha256Hash(string memory _data) public pure returns (bytes32) {
        return sha256(abi.encodePacked(_data));
    }

    /**
     * @notice Demonstrates ripemd160
     * @param _data Data to hash
     * @return RIPEMD160 hash
     */
    function ripemd160Hash(string memory _data) public pure returns (bytes20) {
        return ripemd160(abi.encodePacked(_data));
    }

    /**
     * @notice Shows ecrecover for signature verification
     * @param _messageHash Hash of the message
     * @param _signature Signature
     * @return Recovered address
     */
    function recoverSigner(
        bytes32 _messageHash,
        bytes memory _signature
    ) public pure returns (address) {
        require(_signature.length == 65, "Invalid signature length");

        bytes32 r;
        bytes32 s;
        uint8 v;

        assembly {
            r := mload(add(_signature, 32))
            s := mload(add(_signature, 64))
            v := byte(0, mload(add(_signature, 96)))
        }

        return ecrecover(_messageHash, v, r, s);
    }

    /**
     * @notice Demonstrates blockhash
     * @param _blockNumber Block number to get hash for
     * @return Block hash
     */
    function getBlockHash(uint256 _blockNumber) public view returns (bytes32) {
        require(
            block.number > _blockNumber,
            "Block not yet mined"
        );
        require(
            block.number - _blockNumber <= 256,
            "Block too old"
        );

        return blockhash(_blockNumber);
    }

    /**
     * @notice Shows type information
     * @return Address type info
     */
    function getTypeInfo() public pure returns (
        uint256 addressSize,
        uint256 uint256Size,
        uint256 bytes32Size
    ) {
        return (
            type(address).max,
            type(uint256).max,
            type(bytes32).max
        );
    }
}
