// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Crowdfund {
    struct Campaign {
        address payable creator;
        string title;
        uint goal;
        uint deadline;
        uint pledged;
        bool claimed;
        mapping(address => uint) contributions;
    }

    uint public campaignCount;
    mapping(uint => Campaign) public campaigns;

    event CampaignCreated(uint id, address creator, uint goal, uint deadline);
    event Funded(uint campaignId, address backer, uint amount);
    event Claimed(uint campaignId);
    event Refunded(uint campaignId, address backer, uint amount);

    function createCampaign(string memory _title, uint _goal, uint _duration) external {
        require(_goal > 0, "Goal must be > 0");
        require(_duration > 0, "Duration must be > 0");

        campaignCount++;
        Campaign storage c = campaigns[campaignCount];
        c.creator = payable(msg.sender);
        c.title = _title;
        c.goal = _goal;
        c.deadline = block.timestamp + _duration;

        emit CampaignCreated(campaignCount, msg.sender, _goal, c.deadline);
    }

    function fundCampaign(uint _id) external payable {
        Campaign storage c = campaigns[_id];
        require(block.timestamp < c.deadline, "Campaign ended");
        require(msg.value > 0, "Must send ETH");

        c.pledged += msg.value;
        c.contributions[msg.sender] += msg.value;

        emit Funded(_id, msg.sender, msg.value);
    }

    function claimFunds(uint _id) external {
        Campaign storage c = campaigns[_id];
        require(msg.sender == c.creator, "Not campaign creator");
        require(block.timestamp >= c.deadline, "Campaign still active");
        require(c.pledged >= c.goal, "Goal not reached");
        require(!c.claimed, "Already claimed");

        c.claimed = true;
        c.creator.transfer(c.pledged);
        emit Claimed(_id);
    }

    function refund(uint _id) external {
        Campaign storage c = campaigns[_id];
        require(block.timestamp >= c.deadline, "Campaign still active");
        require(c.pledged < c.goal, "Goal was met");

        uint amount = c.contributions[msg.sender];
        require(amount > 0, "No contributions to refund");

        c.contributions[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
        emit Refunded(_id, msg.sender, amount);
    }
}
