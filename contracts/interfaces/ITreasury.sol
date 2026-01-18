// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../governance/DAOGovernance.sol";

/// @title ITreasury
/// @notice Interface for interacting with the DAO treasury
interface ITreasury {
    /// @notice Get the available balance for a specific proposal type
    /// @param pType Type of the proposal
    /// @return Balance allocated for this proposal type
    function getBalance(DAOGovernance.ProposalType pType) external view returns (uint256);

    /// @notice Spend a specified amount from the treasury for a given proposal type
    /// @dev Should only be callable by executed proposals or governance-approved actors
    /// @param pType Type of the proposal
    /// @param amount Amount of ETH to spend
    function spend(DAOGovernance.ProposalType pType, uint256 amount) external;
}
