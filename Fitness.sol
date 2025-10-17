// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FitToken {
    string public name = "FitToken";
    string public symbol = "FIT";
    uint8 public decimals = 0;
    uint256 public totalSupply;

    address public admin;

    mapping(address => uint256) public balanceOf;
    mapping(address => bool) public verifiedUsers;

    event GoalAchieved(address indexed user, uint256 reward);
    event TokensRedeemed(address indexed user, uint256 amount);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this");
        _;
    }

    function rewardUser(address user, uint256 amount) external onlyAdmin {
        balanceOf[user] += amount;
        totalSupply += amount;
        emit GoalAchieved(user, amount);
    }

    function redeemTokens(uint256 amount) external {
        require(balanceOf[msg.sender] >= amount, "Insufficient tokens");
        balanceOf[msg.sender] -= amount;
        totalSupply -= amount;
        emit TokensRedeemed(msg.sender, amount);
    }

    function revokeTokens(address user, uint256 amount) external onlyAdmin {
        require(balanceOf[user] >= amount, "Not enough tokens to revoke");
        balanceOf[user] -= amount;
        totalSupply -= amount;
    }
}
