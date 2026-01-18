// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../access/DAOAccessControl.sol";
import "../treasury/Treasury.sol";
import "./VotingPowerCalculator.sol";

/// @title DAOGovernance
/// @notice Core governance contract for proposal creation, voting, and delegation
contract DAOGovernance is DAOAccessControl {
    using VotingPowerCalculator for uint256;

    /// @notice Types of proposals
    enum ProposalType { HighConviction, Experimental, Operational }

    /// @notice States of a proposal
    enum ProposalState { Pending, Active, Defeated, Queued, Executed, Canceled }

    /// @notice Proposal structure
    struct Proposal {
        uint256 id;
        address proposer;
        ProposalType proposalType;
        address recipient;
        uint256 amount;
        string description;
        uint256 startBlock;
        uint256 endBlock;
        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;
        ProposalState state;
        uint256 eta;
        mapping(address => bool) hasVoted;
    }

    /// @notice Mapping of proposal ID to Proposal
    mapping(uint256 => Proposal) private proposals;
    uint256 public proposalCount;

    /// @notice Stakes and delegation
    mapping(address => uint256) public stakes;
    mapping(address => address) public delegates;
    mapping(address => uint256) public delegatedPower;

    /// @notice Treasury contract
    Treasury public treasury;

    /// @notice Minimum voting stake to create proposal
    uint256 public minProposalStake = 1 ether;

    /// @notice Events
    event ProposalCreated(
        uint256 indexed proposalId,
        address indexed proposer,
        ProposalType proposalType,
        uint256 amount,
        address recipient
    );
    event VoteCast(uint256 indexed proposalId, address indexed voter, uint8 support, uint256 weight);
    event DelegationChanged(address indexed delegator, address indexed fromDelegate, address indexed toDelegate);

    /// @notice Constructor
    /// @param _treasury Address of the treasury contract
    constructor(address _treasury) {
        treasury = Treasury(_treasury);
    }

    /// @notice Deposit ETH to gain voting power
    function deposit() external payable {
        require(msg.value > 0, "Must deposit ETH");
        stakes[msg.sender] += msg.value;
    }

    /// @notice Get total voting power of a member including delegated votes
    /// @param member Address of the member
    /// @return Voting power
    function getVotingPower(address member) public view returns (uint256) {
        uint256 ownPower = stakes[member].calculateVotingPower();
        return ownPower + delegatedPower[member];
    }

    /// @notice Delegate your voting power to another member
    /// @param delegatee Address to delegate to
    function delegate(address delegatee) external {
        require(delegatee != msg.sender, "Cannot self-delegate");
        address currentDelegate = delegates[msg.sender];
        delegates[msg.sender] = delegatee;

        if(currentDelegate != address(0)) {
            delegatedPower[currentDelegate] -= stakes[msg.sender].calculateVotingPower();
        }

        delegatedPower[delegatee] += stakes[msg.sender].calculateVotingPower();
        emit DelegationChanged(msg.sender, currentDelegate, delegatee);
    }

    /// @notice Create a new proposal
    /// @param pType Type of the proposal
    /// @param recipient Recipient address for treasury funds
    /// @param amount Amount of funds requested
    /// @param description Text description
    /// @return Proposal ID
    function propose(
        ProposalType pType,
        address recipient,
        uint256 amount,
        string calldata description
    ) external returns (uint256) {
        require(getVotingPower(msg.sender) >= minProposalStake, "Insufficient stake");
        require(amount <= treasury.getBalance(pType), "Exceeds treasury allocation");

        proposalCount++;
        Proposal storage p = proposals[proposalCount];
        p.id = proposalCount;
        p.proposer = msg.sender;
        p.proposalType = pType;
        p.recipient = recipient;
        p.amount = amount;
        p.description = description;
        p.startBlock = block.number;
        p.endBlock = block.number + votingPeriod(pType);
        p.state = ProposalState.Active;

        emit ProposalCreated(proposalCount, msg.sender, pType, amount, recipient);
        return proposalCount;
    }

    /// @notice Get voting period in blocks for a proposal type
    function votingPeriod(ProposalType pType) public pure returns (uint256) {
        if (pType == ProposalType.HighConviction) return 5760;
        if (pType == ProposalType.Experimental) return 2880;
        return 960;
    }

    /// @notice Cast vote on a proposal
    /// @param proposalId Proposal ID
    /// @param support 0=Against, 1=For, 2=Abstain
    function castVote(uint256 proposalId, uint8 support) external {
        Proposal storage p = proposals[proposalId];
        require(p.state == ProposalState.Active, "Proposal not active");
        require(block.number >= p.startBlock && block.number <= p.endBlock, "Voting not active");
        require(!p.hasVoted[msg.sender], "Already voted");

        uint256 votingPower = getVotingPower(msg.sender);
        require(votingPower > 0, "No voting power");

        p.hasVoted[msg.sender] = true;
        if(support == 0) p.againstVotes += votingPower;
        else if(support == 1) p.forVotes += votingPower;
        else p.abstainVotes += votingPower;

        emit VoteCast(proposalId, msg.sender, support, votingPower);
    }

    /// @notice Check if an address has voted on a proposal
    function hasVoted(uint256 proposalId, address voter) external view returns (bool) {
        return proposals[proposalId].hasVoted[voter];
    }
}
