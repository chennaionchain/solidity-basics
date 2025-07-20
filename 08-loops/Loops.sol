// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title LoopExamples
 * @notice Comprehensive demonstration of loops in Solidity
 * @dev Shows for, while, and do-while loops with practical examples
 */
contract LoopExamples {
    // State variables for demonstration
    uint256[] public numbers;
    mapping(uint256 => bool) public processed;
    uint256 public totalProcessed;

    // Events
    event NumberAdded(uint256 number);
    event ProcessingStarted(uint256 count);
    event ProcessingCompleted(uint256 total);

    /**
     * @notice Adds multiple numbers to the array using a for loop
     * @param count Number of elements to add
     */
    function addNumbers(uint256 count) public {
        for (uint256 i = 1; i <= count; i++) {
            numbers.push(i * 10);
            emit NumberAdded(i * 10);
        }
    }

    // ========== FOR LOOPS ==========

    /**
     * @notice Calculates sum using for loop
     * @return Sum of all numbers in array
     */
    function sumWithFor() public view returns (uint256) {
        uint256 sum = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            sum += numbers[i];
        }
        return sum;
    }

    /**
     * @notice Finds maximum value using for loop
     * @return Maximum value in array
     */
    function findMaxWithFor() public view returns (uint256) {
        require(numbers.length > 0, "Array is empty");
        uint256 max = numbers[0];
        for (uint256 i = 1; i < numbers.length; i++) {
            if (numbers[i] > max) {
                max = numbers[i];
            }
        }
        return max;
    }

    /**
     * @notice Counts even numbers using for loop
     * @return Count of even numbers
     */
    function countEvensWithFor() public view returns (uint256) {
        uint256 count = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            if (numbers[i] % 2 == 0) {
                count++;
            }
        }
        return count;
    }

    /**
     * @notice Creates multiplication table using nested for loops
     * @param size Size of the table (e.g., 5 creates 5x5 table)
     * @return 2D array representing multiplication table
     */
    function multiplicationTable(uint256 size) public pure returns (uint256[][] memory) {
        uint256[][] memory table = new uint256[][](size);
        for (uint256 i = 0; i < size; i++) {
            table[i] = new uint256[](size);
            for (uint256 j = 0; j < size; j++) {
                table[i][j] = (i + 1) * (j + 1);
            }
        }
        return table;
    }

    // ========== WHILE LOOPS ==========

    /**
     * @notice Processes numbers until a condition is met using while loop
     * @param target Target sum to reach
     * @return Final sum and numbers processed
     */
    function processUntilSum(uint256 target) public returns (uint256 finalSum, uint256 processed) {
        require(numbers.length > 0, "Array is empty");
        emit ProcessingStarted(numbers.length);

        uint256 sum = 0;
        uint256 index = 0;

        while (sum < target && index < numbers.length) {
            sum += numbers[index];
            processed++;
            index++;
        }

        totalProcessed += processed;
        emit ProcessingCompleted(sum);
        return (sum, processed);
    }

    /**
     * @notice Finds first number greater than threshold using while loop
     * @param threshold Minimum value to find
     * @return Found number and its index
     */
    function findFirstAboveThreshold(uint256 threshold) public view returns (uint256 value, uint256 index) {
        uint256 i = 0;
        while (i < numbers.length) {
            if (numbers[i] > threshold) {
                return (numbers[i], i);
            }
            i++;
        }
        revert("No number found above threshold");
    }

    /**
     * @notice Generates Fibonacci sequence using while loop
     * @param count Number of Fibonacci numbers to generate
     * @return Array of Fibonacci numbers
     */
    function fibonacciWhile(uint256 count) public pure returns (uint256[] memory) {
        require(count > 0, "Count must be positive");
        uint256[] memory fib = new uint256[](count);

        if (count >= 1) fib[0] = 0;
        if (count >= 2) fib[1] = 1;

        uint256 i = 2;
        while (i < count) {
            fib[i] = fib[i - 1] + fib[i - 2];
            i++;
        }

        return fib;
    }

    // ========== DO-WHILE LOOPS ==========

    /**
     * @notice Processes at least one item using do-while loop
     * @param minItems Minimum items to process
     * @return Items processed and total sum
     */
    function processMinimumItems(uint256 minItems) public returns (uint256 processed, uint256 sum) {
        require(numbers.length > 0, "Array is empty");

        uint256 index = 0;
        sum = 0;

        do {
            if (index < numbers.length) {
                sum += numbers[index];
                processed++;
            }
            index++;
        } while (index < minItems && index < numbers.length);

        return (processed, sum);
    }

    /**
     * @notice Validates array elements using do-while (always runs at least once)
     * @return Valid count and invalid count
     */
    function validateArrayElements() public view returns (uint256 valid, uint256 invalid) {
        if (numbers.length == 0) {
            return (0, 0);
        }

        uint256 i = 0;
        do {
            if (numbers[i] > 0 && numbers[i] < 1000) {
                valid++;
            } else {
                invalid++;
            }
            i++;
        } while (i < numbers.length);

        return (valid, invalid);
    }

    // ========== LOOP CONTROL STATEMENTS ==========

    /**
     * @notice Demonstrates break statement
     * @param target Value to search for
     * @return Index of target or -1 if not found
     */
    function findWithBreak(uint256 target) public view returns (int256) {
        for (uint256 i = 0; i < numbers.length; i++) {
            if (numbers[i] == target) {
                return int256(i); // Found, exit loop
            }
        }
        return -1; // Not found
    }

    /**
     * @notice Demonstrates continue statement
     * @return Count of numbers greater than 50
     */
    function countGreaterThan50() public view returns (uint256) {
        uint256 count = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            if (numbers[i] <= 50) {
                continue; // Skip numbers <= 50
            }
            count++;
        }
        return count;
    }

    /**
     * @notice Filters array using continue
     * @param minValue Minimum value to include
     * @return Filtered array
     */
    function filterArray(uint256 minValue) public view returns (uint256[] memory) {
        // First pass: count valid elements
        uint256 validCount = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            if (numbers[i] >= minValue) {
                validCount++;
            }
        }

        // Second pass: create filtered array
        uint256[] memory filtered = new uint256[](validCount);
        uint256 index = 0;
        for (uint256 i = 0; i < numbers.length; i++) {
            if (numbers[i] >= minValue) {
                filtered[index] = numbers[i];
                index++;
            }
        }

        return filtered;
    }

    // ========== PRACTICAL EXAMPLES ==========

    /**
     * @notice Batch processes unprocessed items
     * @param batchSize Maximum items to process in one call
     * @return Processed count
     */
    function batchProcess(uint256 batchSize) public returns (uint256) {
        uint256 processed = 0;
        uint256 startIndex = totalProcessed;

        for (uint256 i = 0; i < batchSize && startIndex + i < numbers.length; i++) {
            uint256 currentIndex = startIndex + i;
            if (!processed[currentIndex]) {
                processed[currentIndex] = true;
                processed++;
            }
        }

        totalProcessed += processed;
        return processed;
    }

    /**
     * @notice Calculates moving average using sliding window
     * @param windowSize Size of the moving window
     * @return Array of moving averages
     */
    function movingAverage(uint256 windowSize) public view returns (uint256[] memory) {
        require(windowSize > 0 && windowSize <= numbers.length, "Invalid window size");

        uint256[] memory averages = new uint256[](numbers.length - windowSize + 1);

        for (uint256 i = 0; i <= numbers.length - windowSize; i++) {
            uint256 sum = 0;
            for (uint256 j = 0; j < windowSize; j++) {
                sum += numbers[i + j];
            }
            averages[i] = sum / windowSize;
        }

        return averages;
    }

    // ========== GAS OPTIMIZATION EXAMPLES ==========

    /**
     * @notice Gas-optimized loop (cache array length)
     * @return Sum of array elements
     */
    function optimizedSum() public view returns (uint256) {
        uint256 sum = 0;
        uint256 length = numbers.length; // Cache length to save gas

        for (uint256 i = 0; i < length; i++) {
            sum += numbers[i];
        }

        return sum;
    }

    /**
     * @notice Gas-optimized loop (early exit)
     * @param target Value to search for
     * @return Index of target or max uint if not found
     */
    function optimizedSearch(uint256 target) public view returns (uint256) {
        uint256 length = numbers.length;

        for (uint256 i = 0; i < length; i++) {
            if (numbers[i] == target) {
                return i; // Early exit saves gas
            }
        }

        return type(uint256).max; // Not found
    }

    // ========== LOOP SAFETY ==========

    /**
     * @notice Safe loop with gas limit consideration
     * @param maxIterations Maximum iterations to prevent gas exhaustion
     * @return Processed count and total sum
     */
    function safeLoop(uint256 maxIterations) public view returns (uint256 processed, uint256 sum) {
        uint256 length = numbers.length;
        uint256 iterations = length < maxIterations ? length : maxIterations;

        for (uint256 i = 0; i < iterations; i++) {
            sum += numbers[i];
            processed++;
        }

        return (processed, sum);
    }
}

/**
 * @title LoopPatterns
 * @notice Common loop patterns and best practices
 */
contract LoopPatterns {
    uint256[] public data;

    /**
     * @notice Pattern: Initialize array with loop
     * @param size Size of array to create
     */
    function initializeArray(uint256 size) public {
        // Clear existing data
        delete data;

        // Initialize with sequential values
        for (uint256 i = 0; i < size; i++) {
            data.push(i + 1);
        }
    }

    /**
     * @notice Pattern: Transform array elements
     * @param multiplier Value to multiply each element by
     * @return Transformed array
     */
    function transformArray(uint256 multiplier) public view returns (uint256[] memory) {
        uint256[] memory transformed = new uint256[](data.length);

        for (uint256 i = 0; i < data.length; i++) {
            transformed[i] = data[i] * multiplier;
        }

        return transformed;
    }

    /**
     * @notice Pattern: Accumulate results
     * @return Sum, product, and average
     */
    function accumulateResults() public view returns (uint256 sum, uint256 product, uint256 average) {
        require(data.length > 0, "Array is empty");

        sum = 0;
        product = 1;

        for (uint256 i = 0; i < data.length; i++) {
            sum += data[i];
            product *= data[i];
        }

        average = sum / data.length;
    }

    /**
     * @notice Pattern: Find and collect elements
     * @param threshold Minimum value to collect
     * @return Array of elements meeting criteria
     */
    function collectElements(uint256 threshold) public view returns (uint256[] memory) {
        // Count qualifying elements
        uint256 count = 0;
        for (uint256 i = 0; i < data.length; i++) {
            if (data[i] >= threshold) {
                count++;
            }
        }

        // Collect qualifying elements
        uint256[] memory result = new uint256[](count);
        uint256 index = 0;
        for (uint256 i = 0; i < data.length; i++) {
            if (data[i] >= threshold) {
                result[index] = data[i];
                index++;
            }
        }

        return result;
    }
}
