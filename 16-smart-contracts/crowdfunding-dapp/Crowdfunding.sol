// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title CrowdfundingPlatform
 * @notice A decentralized crowdfunding platform with voting mechanism
 * @dev Allows users to contribute funds, request refunds, and vote on fund allocation
 */
contract CrowdfundingPlatform {
    // Struct to represent a spending request
    struct Request {
        string description;
        address payable recipient;
        uint256 value;
        bool completed;
        uint256 noOfVoters;
        mapping(address => bool) voters;
    }

    // State variables
    address public immutable manager;
    uint256 public minimumContribution;
    uint256 public target;
    uint256 public deadline;
    uint256 public raisedAmount;
    uint256 public noOfContributors;
    
    mapping(address => uint256) public contributors;
    mapping(uint256 => Request) public requests;
    uint256 public numRequests;

    // Events
    event ContributionReceived(address indexed contributor, uint256 amount, uint256 totalRaised);
    event RefundIssued(address indexed contributor, uint256 amount);
    event RequestCreated(uint256 indexed requestId, string description, uint256 value);
    event RequestVoted(uint256 indexed requestId, address indexed voter);
    event PaymentMade(uint256 indexed requestId, address indexed recipient, uint256 amount);

    // Modifiers
    modifier onlyManager() {
        require(msg.sender == manager, "Only manager can call this function");
        _;
    }

    modifier onlyContributor() {
        require(contributors[msg.sender] > 0, "You must be a contributor");
        _;
    }

    /**
     * @notice Constructor to initialize the crowdfunding campaign
     * @param _target Target amount to raise (in wei)
     * @param _deadline Duration of the campaign (in seconds)
     */
    constructor(uint256 _target, uint256 _deadline) {
        require(_target > 0, "Target must be greater than 0");
        require(_deadline > 0, "Deadline must be in the future");
        
        target = _target;
        deadline = block.timestamp + _deadline;
        minimumContribution = 0.01 ether;
        manager = msg.sender;
    }

    /**
     * @notice Allows users to contribute to the campaign
     * @dev Payable function that accepts ETH
     */
    function contribute() public payable {
        require(block.timestamp < deadline, "Campaign deadline has passed");
        require(msg.value >= minimumContribution, "Contribution below minimum amount");

        // Track new contributors
        if (contributors[msg.sender] == 0) {
            noOfContributors++;
        }

        contributors[msg.sender] += msg.value;
        raisedAmount += msg.value;

        emit ContributionReceived(msg.sender, msg.value, raisedAmount);
    }

    /**
     * @notice Returns the contract's balance
     * @return Current balance in wei
     */
    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @notice Allows contributors to get refund if campaign fails
     * @dev Only available after deadline if target not met
     */
    function refund() public onlyContributor {
        require(block.timestamp > deadline, "Campaign is still active");
        require(raisedAmount < target, "Campaign was successful, no refunds");
        require(contributors[msg.sender] > 0, "No contribution to refund");

        uint256 refundAmount = contributors[msg.sender];
        contributors[msg.sender] = 0;
        
        payable(msg.sender).transfer(refundAmount);
        
        emit RefundIssued(msg.sender, refundAmount);
    }

    /**
     * @notice Manager creates a spending request
     * @param _description Description of the request
     * @param _recipient Address to receive the funds
     * @param _value Amount to be transferred
     */
    function createRequest(
        string memory _description,
        address payable _recipient,
        uint256 _value
    ) public onlyManager {
        require(_recipient != address(0), "Invalid recipient address");
        require(_value > 0, "Value must be greater than 0");
        require(_value <= address(this).balance, "Insufficient contract balance");
        require(bytes(_description).length > 0, "Description cannot be empty");

        Request storage newRequest = requests[numRequests];
        newRequest.description = _description;
        newRequest.recipient = _recipient;
        newRequest.value = _value;
        newRequest.completed = false;
        newRequest.noOfVoters = 0;

        emit RequestCreated(numRequests, _description, _value);
        numRequests++;
    }

    /**
     * @notice Contributors vote on a spending request
     * @param _requestNo Request number to vote on
     */
    function voteRequest(uint256 _requestNo) public onlyContributor {
        require(_requestNo < numRequests, "Invalid request number");
        
        Request storage thisRequest = requests[_requestNo];
        require(!thisRequest.completed, "Request already completed");
        require(!thisRequest.voters[msg.sender], "You have already voted");

        thisRequest.voters[msg.sender] = true;
        thisRequest.noOfVoters++;

        emit RequestVoted(_requestNo, msg.sender);
    }

    /**
     * @notice Manager executes approved spending request
     * @param _requestNo Request number to execute
     */
    function makePayment(uint256 _requestNo) public onlyManager {
        require(_requestNo < numRequests, "Invalid request number");
        require(raisedAmount >= target, "Campaign target not reached");

        Request storage thisRequest = requests[_requestNo];
        require(!thisRequest.completed, "Request already completed");
        require(
            thisRequest.noOfVoters > noOfContributors / 2,
            "Majority approval required"
        );

        thisRequest.completed = true;
        thisRequest.recipient.transfer(thisRequest.value);

        emit PaymentMade(_requestNo, thisRequest.recipient, thisRequest.value);
    }

    /**
     * @notice Gets request details
     * @param _requestNo Request number
     * @return description Request description
     * @return recipient Recipient address
     * @return value Amount requested
     * @return completed Whether request is completed
     * @return noOfVoters Number of votes received
     */
    function getRequestDetails(uint256 _requestNo) public view returns (
        string memory description,
        address recipient,
        uint256 value,
        bool completed,
        uint256 noOfVoters
    ) {
        require(_requestNo < numRequests, "Invalid request number");
        Request storage req = requests[_requestNo];
        return (req.description, req.recipient, req.value, req.completed, req.noOfVoters);
    }

    /**
     * @notice Checks if user has voted on a request
     * @param _requestNo Request number
     * @param _voter Voter address
     * @return true if voted, false otherwise
     */
    function hasVoted(uint256 _requestNo, address _voter) public view returns (bool) {
        require(_requestNo < numRequests, "Invalid request number");
        return requests[_requestNo].voters[_voter];
    }

    /**
     * @notice Gets campaign summary
     * @return _manager Manager address
     * @return _target Target amount
     * @return _deadline Campaign deadline
     * @return _raisedAmount Amount raised so far
     * @return _noOfContributors Number of contributors
     * @return _numRequests Number of spending requests
     * @return _balance Contract balance
     */
    function getCampaignSummary() public view returns (
        address _manager,
        uint256 _target,
        uint256 _deadline,
        uint256 _raisedAmount,
        uint256 _noOfContributors,
        uint256 _numRequests,
        uint256 _balance
    ) {
        return (
            manager,
            target,
            deadline,
            raisedAmount,
            noOfContributors,
            numRequests,
            address(this).balance
        );
    }

    /**
     * @notice Checks if campaign is active
     * @return true if active, false otherwise
     */
    function isActive() public view returns (bool) {
        return block.timestamp < deadline;
    }

    /**
     * @notice Checks if campaign was successful
     * @return true if target reached, false otherwise
     */
    function isSuccessful() public view returns (bool) {
        return raisedAmount >= target;
    }

    /**
     * @notice Gets time remaining in campaign
     * @return Seconds remaining (0 if expired)
     */
    function getTimeRemaining() public view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        }
        return deadline - block.timestamp;
    }
}
