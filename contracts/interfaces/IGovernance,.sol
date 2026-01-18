// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../governance/DAOGovernance.sol";

/// @title IGovernance
/// @notice Interface for interacting with the DAO governance system
interface IGovernance {
    /// @notice Propose a new DAO proposal
    /// @param pType Type of proposal
    /// @param recipient Address to receive funds
    /// @param amount Amount of ETH requested
    /// @param description Description of the proposal
    /// @return proposalId ID of the created proposal
    function propose(
        DAOGovernance.ProposalType pType,
        address recipient,
        uint256 amount,
        string calldata description
    ) external returns (uint256);

    /// @notice Cast a vote for a proposal
    /// @param proposalId ID of the proposal
    /// @param support 0 = Against, 1 = For, 2 = Abstain
    function castVote(uint256 proposalId, uint8 support) external;

    /// @notice Delegate your voting power to another member
    /// @param delegatee Address of the delegate
    function delegate(address delegatee) external;

    /// @notice Queue a proposal for execution after timelock
    /// @param proposalId ID of the proposal
    /// @param delay Delay in seconds before execution
    function queue(uint256 proposalId, uint256 delay) external;

    /// @notice Execute a queued proposal
    /// @param proposalId ID of the proposal
    function execute(uint256 proposalId) external;

    /// @notice Cancel a queued proposal
    /// @param proposalId ID of the proposal
    function cancel(uint256 proposalId) external;
}
