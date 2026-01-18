// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../access/DAOAccessControl.sol";
import "./DAOGovernance.sol";

/// @title Timelock
/// @notice Enforces a delay between proposal approval and execution
contract Timelock is DAOAccessControl {
    /// @notice Mapping from proposalId to execution timestamp
    mapping(uint256 => uint256) public eta;

    DAOGovernance public governance;

    /// @notice Events
    event ProposalQueued(uint256 indexed proposalId, uint256 eta);
    event ProposalExecuted(uint256 indexed proposalId);
    event ProposalCanceled(uint256 indexed proposalId);

    /// @param _governance Address of the governance contract
    constructor(address _governance) {
        governance = DAOGovernance(_governance);
    }

    /// @notice Queue a proposal for execution
    /// @param proposalId ID of the proposal
    /// @param delay Time in seconds before execution
    function queue(uint256 proposalId, uint256 delay) external onlyRole(EXECUTOR_ROLE) {
        require(governance.proposals(proposalId).id != 0, "Proposal does not exist");
        eta[proposalId] = block.timestamp + delay;
        emit ProposalQueued(proposalId, eta[proposalId]);
    }

    /// @notice Execute a queued proposal
    /// @param proposalId ID of the proposal
    function execute(uint256 proposalId) external onlyRole(EXECUTOR_ROLE) {
        require(eta[proposalId] != 0 && block.timestamp >= eta[proposalId], "Timelock not expired");
        eta[proposalId] = 0;
        emit ProposalExecuted(proposalId);
    }

    /// @notice Cancel a queued proposal
    /// @param proposalId ID of the proposal
    function cancel(uint256 proposalId) external onlyRole(GUARDIAN_ROLE) {
        require(eta[proposalId] != 0, "Not queued");
        eta[proposalId] = 0;
        emit ProposalCanceled(proposalId);
    }
}
