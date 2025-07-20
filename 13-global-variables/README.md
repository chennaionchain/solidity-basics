# 13 - Global Variables in Solidity

## What Are Global Variables?

Global variables and functions are special identifiers that are available in all Solidity contracts without needing to be declared. They provide information about the blockchain, current transaction, and allow interaction with the Ethereum Virtual Machine (EVM).

## msg Object - Message/Transaction Data

### msg.sender
- **Type**: `address`
- **Description**: Address of the account that called this function
- **Use Case**: Access control, authentication

```solidity
function recordCaller() public {
    address caller = msg.sender; // Who called this function?
    // Store caller for access control
}
```

### msg.value
- **Type**: `uint256`
- **Description**: Amount of ETH (in wei) sent with the transaction
- **Use Case**: Payments, deposits

```solidity
function deposit() public payable {
    uint256 amount = msg.value; // How much ETH was sent?
    balances[msg.sender] += amount;
}
```

### msg.data
- **Type**: `bytes`
- **Description**: Complete call data (function selector + parameters)
- **Use Case**: Function identification, raw data processing

```solidity
function logCallData() public {
    bytes memory callData = msg.data; // Raw transaction data
    emit CallReceived(callData);
}
```

### msg.sig
- **Type**: `bytes4`
- **Description**: First 4 bytes of msg.data (function selector)
- **Use Case**: Function identification

```solidity
function getFunctionId() public view returns (bytes4) {
    return msg.sig; // Which function was called?
}
```

## block Object - Block Information

### block.timestamp
- **Type**: `uint256`
- **Description**: Current block timestamp (seconds since Unix epoch)
- **Use Case**: Time-based logic, deadlines

```solidity
function isExpired() public view returns (bool) {
    return block.timestamp > deadline;
}
```

### block.number
- **Type**: `uint256`
- **Description**: Current block number
- **Use Case**: Block-based timing, ordering

```solidity
function getBlockInfo() public view returns (uint256) {
    return block.number; // Current block height
}
```

### block.prevrandao (formerly block.difficulty)
- **Type**: `uint256`
- **Description**: Randomness value for current block
- **Use Case**: Random number generation (not secure!)

```solidity
function getRandom() public view returns (uint256) {
    // WARNING: Not cryptographically secure!
    return uint256(keccak256(abi.encodePacked(block.prevrandao)));
}
```

### block.gaslimit
- **Type**: `uint256`
- **Description**: Gas limit for current block
- **Use Case**: Gas-aware programming

```solidity
function canExecute() public view returns (bool) {
    return gasleft() < block.gaslimit / 2; // Check available gas
}
```

### block.basefee (EIP-1559)
- **Type**: `uint256`
- **Description**: Base fee for current block
- **Use Case**: Gas price calculations

```solidity
function getBaseFee() public view returns (uint256) {
    return block.basefee; // Current base fee
}
```

### block.coinbase
- **Type**: `address`
- **Description**: Address of block miner/validator
- **Use Case**: Mining rewards, validator identification

```solidity
function getMiner() public view returns (address) {
    return block.coinbase; // Who mined this block?
}
```

### block.chainid
- **Type**: `uint256`
- **Description**: Chain ID of current network
- **Use Case**: Network-specific logic

```solidity
function isMainnet() public view returns (bool) {
    return block.chainid == 1; // Ethereum mainnet
}
```

## tx Object - Transaction Information

### tx.origin
- **Type**: `address`
- **Description**: Address that originally initiated the transaction
- **Security Note**: Can be spoofed by malicious contracts!

```solidity
function getOrigin() public view returns (address) {
    return tx.origin; // Original transaction sender
}
```

### tx.gasprice
- **Type**: `uint256`
- **Description**: Gas price of current transaction
- **Use Case**: Fee calculations, gas optimization

```solidity
function recordGasPrice() public {
    uint256 price = tx.gasprice; // How much are you paying per gas?
}
```

## Global Functions

### gasleft()
- **Returns**: `uint256`
- **Description**: Remaining gas in current execution
- **Use Case**: Gas monitoring, preventing out-of-gas

```solidity
function gasAwareFunction() public returns (uint256 gasUsed) {
    uint256 startGas = gasleft();

    // Perform operations
    doWork();

    uint256 endGas = gasleft();
    return startGas - endGas;
}
```

### blockhash(uint256)
- **Returns**: `bytes32`
- **Description**: Hash of given block number
- **Limitations**: Only works for last 256 blocks

```solidity
function getRecentBlockHash(uint256 _blockNumber) public view returns (bytes32) {
    require(block.number - _blockNumber <= 256, "Block too old");
    return blockhash(_blockNumber);
}
```

### keccak256(bytes memory)
- **Returns**: `bytes32`
- **Description**: Keccak-256 hash of input
- **Use Case**: Hashing, signatures, unique identifiers

```solidity
function hashData(string memory _data) public pure returns (bytes32) {
    return keccak256(abi.encodePacked(_data));
}
```

### sha256(bytes memory)
- **Returns**: `bytes32`
- **Description**: SHA-256 hash of input

```solidity
function sha256Data(string memory _data) public pure returns (bytes32) {
    return sha256(abi.encodePacked(_data));
}
```

### ripemd160(bytes memory)
- **Returns**: `bytes20`
- **Description**: RIPEMD-160 hash of input

```solidity
function ripemd160Data(string memory _data) public pure returns (bytes20) {
    return ripemd160(abi.encodePacked(_data));
}
```

### ecrecover(bytes32, uint8, bytes32, bytes32)
- **Returns**: `address`
- **Description**: Recover signer address from signature

```solidity
function recoverSigner(bytes32 _hash, bytes memory _signature) public pure returns (address) {
    bytes32 r;
    bytes32 s;
    uint8 v;

    // Extract signature components
    assembly {
        r := mload(add(_signature, 32))
        s := mload(add(_signature, 64))
        v := byte(0, mload(add(_signature, 96)))
    }

    return ecrecover(_hash, v, r, s);
}
```

## abi Object - Application Binary Interface

### abi.encode(...)
- **Returns**: `bytes memory`
- **Description**: Encode values into bytes

```solidity
function encodeData(uint256 _number, string memory _text) public pure returns (bytes memory) {
    return abi.encode(_number, _text);
}
```

### abi.encodePacked(...)
- **Returns**: `bytes memory`
- **Description**: Encode values into compact bytes (no padding)

```solidity
function encodeCompact(uint256 _a, uint256 _b) public pure returns (bytes memory) {
    return abi.encodePacked(_a, _b); // More compact than abi.encode
}
```

### abi.decode(bytes memory, (...))
- **Returns**: Decoded values
- **Description**: Decode bytes back into values

```solidity
function decodeData(bytes memory _data) public pure returns (uint256, string memory) {
    return abi.decode(_data, (uint256, string));
}
```

### abi.encodeWithSelector(bytes4, ...)
- **Returns**: `bytes memory`
- **Description**: Encode function call with selector

```solidity
function encodeFunctionCall(address _target, uint256 _amount) public pure returns (bytes memory) {
    bytes4 selector = bytes4(keccak256("transfer(address,uint256)"));
    return abi.encodeWithSelector(selector, _target, _amount);
}
```

### abi.encodeWithSignature(string memory, ...)
- **Returns**: `bytes memory`
- **Description**: Encode function call with signature string

```solidity
function encodeWithSig(address _to, uint256 _amount) public pure returns (bytes memory) {
    return abi.encodeWithSignature("transfer(address,uint256)", _to, _amount);
}
```

## Understanding the Code

### GlobalVariables Contract

Demonstrates comprehensive usage of global variables:

```solidity
contract GlobalVariables {
    function recordCaller() public {
        // msg object
        address caller = msg.sender;      // Who called?
        bytes memory data = msg.data;     // What data?

        // block object
        uint256 timestamp = block.timestamp; // When?
        uint256 blockNum = block.number;     // Which block?

        // tx object
        uint256 gasPrice = tx.gasprice;      // Gas price?

        emit FunctionCalled(caller, timestamp, blockNum, gasleft(), data);
    }

    function recordPayment() public payable {
        // msg.value for payments
        uint256 amount = msg.value;

        emit PaymentReceived(msg.sender, amount, tx.gasprice);
    }
}
```

### Key Examples:

#### Access Control
```solidity
function ownerOnlyFunction() public view {
    require(msg.sender == owner, "Only owner can call this");
    // Only contract owner can execute
}
```

#### Time-Based Logic
```solidity
function timeLockedFunction() public view returns (bool) {
    return block.timestamp >= unlockTime; // Time-locked functionality
}
```

#### Gas Monitoring
```solidity
function measureGasUsage() public returns (uint256) {
    uint256 startGas = gasleft();
    // Perform operations
    uint256 endGas = gasleft();
    return startGas - endGas; // Gas used
}
```

#### Chain Awareness
```solidity
function isMainnet() public view returns (bool) {
    return block.chainid == 1; // Network-specific behavior
}
```

### GlobalFunctionsDemo Contract

Shows cryptographic and utility functions:

```solidity
contract GlobalFunctionsDemo {
    function hashData(string memory _data) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(_data)); // Hash data
    }

    function recoverSigner(bytes32 _hash, bytes memory _sig) public pure returns (address) {
        // Extract signature components
        bytes32 r = bytes32(_sig[0:32]);
        bytes32 s = bytes32(_sig[32:64]);
        uint8 v = uint8(_sig[64]);

        return ecrecover(_hash, v, r, s); // Recover signer
    }
}
```

## Try It Yourself

1. **Deploy GlobalVariables Contract**
   - Call `recordCaller()` and check `lastCaller()`
   - Send ETH to `recordPayment()` and check recorded values
   - Try `getBlockSummary()` and `getTransactionSummary()`

2. **Test Global Functions**
   - Call `gasAwareFunction()` and see gas usage
   - Try `encodeData()` and `decodeData()` for ABI functions
   - Test `chainSpecificFunction()` on different networks

3. **Security Examples**
   - Try `secureWithdraw()` with proper setup
   - Test `timeLockedAction()` after waiting

## Security Considerations

### tx.origin vs msg.sender
```solidity
// PROBLEMATIC: Can be exploited by malicious contracts
function badAuth() public {
    require(tx.origin == owner, "Not owner"); // tx.origin can be spoofed!
}

// BETTER: Use msg.sender
function goodAuth() public {
    require(msg.sender == owner, "Not owner"); // Direct caller
}
```

### Block Timestamp Manipulation
```solidity
// PROBLEMATIC: Miners can manipulate timestamp slightly
function badTimeLock() public {
    require(block.timestamp > deadline, "Too early");
}

// BETTER: Allow some tolerance
function goodTimeLock() public {
    require(block.timestamp > deadline + 15 minutes, "Too early");
}
```

### Gas Price Dependencies
```solidity
// CAUTION: Gas price can vary significantly
function gasDependent() public {
    uint256 price = tx.gasprice;
    // Don't rely on gas price for business logic
}
```

## Common Use Cases

### Access Control
```solidity
modifier onlyOwner() {
    require(msg.sender == owner, "Not owner");
    _;
}

function sensitiveFunction() public onlyOwner {
    // Only owner can call
}
```

### Time-Based Operations
```solidity
function startAuction() public {
    require(block.timestamp >= auctionStart, "Auction not started");
    require(block.timestamp <= auctionEnd, "Auction ended");
    // Auction logic
}
```

### Network-Specific Behavior
```solidity
function getNetworkName() public view returns (string memory) {
    if (block.chainid == 1) return "Mainnet";
    if (block.chainid == 5) return "Goerli";
    if (block.chainid == 11155111) return "Sepolia";
    return "Unknown";
}
```

### Gas-Aware Programming
```solidity
function safeBatchOperation(uint256[] memory _ids) public {
    uint256 gasStart = gasleft();

    for (uint256 i = 0; i < _ids.length; i++) {
        // Check remaining gas
        if (gasleft() < 50000) break; // Prevent out-of-gas

        processItem(_ids[i]);
    }
}
```

### Signature Verification
```solidity
function verifySignature(
    bytes32 _messageHash,
    bytes memory _signature
) public pure returns (address) {

    bytes32 r;
    bytes32 s;
    uint8 v;

    if (_signature.length != 65) return address(0);

    assembly {
        r := mload(add(_signature, 32))
        s := mload(add(_signature, 64))
        v := byte(0, mload(add(_signature, 96)))
    }

    return ecrecover(_messageHash, v, r, s);
}
```

## Gas Costs and Optimization

| Global Variable | Gas Cost | Use Case |
|----------------|----------|----------|
| `msg.sender` | ~2 gas | Access control |
| `block.timestamp` | ~2 gas | Time logic |
| `block.number` | ~2 gas | Block references |
| `gasleft()` | ~2 gas | Gas monitoring |
| `keccak256()` | ~30 + 6*N gas | Hashing |
| `ecrecover()` | ~3,000 gas | Signature verification |

## Best Practices

### 1. **Security First**
```solidity
// Always validate inputs
require(msg.sender != address(0), "Invalid sender");
require(msg.value > 0, "No payment");

// Use msg.sender for authorization, not tx.origin
require(msg.sender == authorizedUser, "Not authorized");
```

### 2. **Time-Based Logic**
```solidity
// Account for miner manipulation (±15 seconds)
uint256 constant TIME_TOLERANCE = 15 seconds;

function isExpired() public view returns (bool) {
    return block.timestamp > deadline + TIME_TOLERANCE;
}
```

### 3. **Gas Awareness**
```solidity
function gasSafeOperation() public {
    require(gasleft() > 50000, "Insufficient gas");

    // Perform operation
    doWork();

    // Check gas again if needed
    if (gasleft() < 10000) {
        // Emergency exit
        return;
    }
}
```

### 4. **Network Awareness**
```solidity
function networkSpecificLogic() public view returns (uint256) {
    if (block.chainid == 1) {
        return mainnetValue;
    } else {
        return testnetValue;
    }
}
```

### 5. **ABI Encoding**
```solidity
// Use appropriate encoding
bytes memory data1 = abi.encode(a, b);        // Padded encoding
bytes memory data2 = abi.encodePacked(a, b);  // Compact encoding
bytes memory callData = abi.encodeWithSelector(selector, arg1, arg2);
```

## Common Mistakes

### 1. **Using tx.origin for Authorization**
```solidity
// WRONG: Vulnerable to phishing
function withdraw() public {
    require(tx.origin == owner, "Not owner"); // Attacker can trick owner
}

// RIGHT: Use msg.sender
function withdraw() public {
    require(msg.sender == owner, "Not owner");
}
```

### 2. **Block Timestamp for Randomness**
```solidity
// WRONG: Predictable and manipulable
function badRandom() public view returns (uint256) {
    return uint256(keccak256(abi.encodePacked(block.timestamp)));
}

// RIGHT: Use Chainlink VRF or similar
function goodRandom() public view returns (uint256) {
    // Use secure randomness oracle
}
```

### 3. **Ignoring Gas Limits**
```solidity
// WRONG: Can cause out-of-gas
function processArray(uint256[] memory _data) public {
    for (uint256 i = 0; i < _data.length; i++) {
        // Heavy computation for each item
        complexCalculation(_data[i]);
    }
}

// RIGHT: Process in batches
function batchProcess(uint256[] memory _data, uint256 _batchSize) public {
    uint256 start = lastProcessed;
    uint256 end = start + _batchSize < _data.length ? start + _batchSize : _data.length;

    for (uint256 i = start; i < end; i++) {
        processItem(_data[i]);
    }

    lastProcessed = end;
}
```

### 4. **Incorrect ABI Decoding**
```solidity
// WRONG: Wrong type order
function badDecode(bytes memory _data) public pure returns (uint256, string memory) {
    return abi.decode(_data, (string, uint256)); // Wrong order
}

// RIGHT: Match encoding order
function goodDecode(bytes memory _data) public pure returns (uint256, string memory) {
    return abi.decode(_data, (uint256, string)); // Correct order
}
```

## What's Next?

In the next lesson, we'll explore **contract balance and payments** - how to handle ETH transfers, manage contract balances, and implement payment systems!

Happy coding!
