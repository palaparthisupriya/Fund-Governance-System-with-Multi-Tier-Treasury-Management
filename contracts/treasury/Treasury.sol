// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../governance/DAOGovernance.sol";

/// @title Treasury
/// @notice Manages DAO funds allocated for different proposal types
contract Treasury {
    mapping(DAOGovernance.ProposalType => uint256) public totalAllocated;
    mapping(DAOGovernance.ProposalType => uint256) public spent;

    address public governance;

    /// @notice Emitted when funds are spent from the treasury
    event FundsSpent(DAOGovernance.ProposalType indexed pType, uint256 amount, address indexed spender);

    /// @param initialBalance Total initial ETH allocation
    /// @param _governance DAO governance contract allowed to spend
    constructor(uint256 initialBalance, address _governance) {
        governance = _governance;
        totalAllocated[DAOGovernance.ProposalType.HighConviction] = (initialBalance * 60) / 100;
        totalAllocated[DAOGovernance.ProposalType.Experimental] = (initialBalance * 30) / 100;
        totalAllocated[DAOGovernance.ProposalType.Operational] = (initialBalance * 10) / 100;
    }

    /// @notice Returns remaining balance for a proposal type
    function getBalance(DAOGovernance.ProposalType pType) external view returns (uint256) {
        return totalAllocated[pType] - spent[pType];
    }

    /// @notice Spend allocated funds for a proposal type
    /// @dev Only callable by the governance contract
    function spend(DAOGovernance.ProposalType pType, uint256 amount) external {
        require(msg.sender == governance, "Only governance can spend");
        require(amount <= totalAllocated[pType] - spent[pType], "Insufficient funds");
        spent[pType] += amount;
        emit FundsSpent(pType, amount, msg.sender);
    }

    /// @notice Accept ETH deposits
    receive() external payable {}
}
