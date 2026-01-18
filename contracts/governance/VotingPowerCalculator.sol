// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title VotingPowerCalculator
/// @notice Library to calculate DAO voting power based on stake
library VotingPowerCalculator {
    /// @notice Calculates the integer square root of a number
    /// @param x The input number
    /// @return y The integer square root of x
    function sqrt(uint256 x) internal pure returns (uint256 y) {
        if (x == 0) return 0;
        uint256 approx = (x + 1) / 2;
        y = x;
        while (approx < y) {
            y = approx;
            approx = (x / approx + approx) / 2;
        }
    }

    /// @notice Calculates voting power from stake
    /// @param stake The stake amount in wei
    /// @return votingPower Voting power derived from stake
    function calculateVotingPower(uint256 stake) internal pure returns (uint256) {
        return sqrt(stake);
    }
}
