// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract ProposalContract is Ownable {
    error DescriptionNotProvided();

    uint256 private counter;

    struct Proposal {
        string description;
        uint256 approve;
        uint256 reject;
        uint256 pass;
        uint256 totalVoteToEnd;
        bool currentState;
        bool isActive;
    }

    mapping(uint256 => Proposal) proposalHistory;

    modifier active() {
        require(proposalHistory[counter].isActive == true, "Proposal not active yet");
        _;
    }

    modifier newVoter(address _address) {
        require(!isVoted(_address), "You already vote");
        _;
    }

    address[] private votedAddress;

    constructor() Ownable(msg.sender) {
        votedAddress.push(msg.sender);
    }

    function createProposal(string memory _description, uint256 _totalVoteToEnd) public {
        if (bytes(_description).length == 0) revert DescriptionNotProvided();
        counter++;
        proposalHistory[counter] = Proposal(_description, 0, 0, 0, _totalVoteToEnd, false, true);
    }

    function isVoted(address _address) public view returns (bool) {
        for (uint256 i = 0; i < votedAddress.length; ++i) {
            if (votedAddress[i] == _address) {
                return true;
            }
        }
        return false;
    }

    function calculateCurrentState() public view returns (bool) {
        Proposal memory proposal = proposalHistory[counter];
        uint256 approve = proposal.approve;
        uint256 reject = proposal.reject;
        uint256 pass = proposal.pass;

        if (proposal.pass % 2 == 1) {
            pass++;
        }
        pass = pass / 2;
        if (approve > reject + pass) {
            return true;
        } else {
            return false;
        }
    }

    function vote(uint8 _choice) public active newVoter(msg.sender) {
        // Get the current vote counts before updating
        uint256 totalVote = proposalHistory[counter].approve + proposalHistory[counter].reject + proposalHistory[counter].pass;
        votedAddress.push(msg.sender);

        /**
         * 1. Check if pass votes are odd: proposal pass = 2 — 1
         * 2. Round up if odd: If there's an odd number of pass votes, add 1
         * 3. Divide by 2: Convert pass votes to "effective rejection votes"
         *
         * Why this logic?
         * + Pass votes are treated as half-strength rejection votes
         * + The rounding up ensures pass votes always have some impact, even with just 1 pass vote
         */
        if (_choice == 1) {
            proposalHistory[counter].approve += 1;
        } else if (_choice == 2) {
            proposalHistory[counter].reject += 1;
        } else if (_choice == 0) {
            proposalHistory[counter].pass += 1;
        }
        
        // Update the current state
        proposalHistory[counter].currentState = calculateCurrentState();
        
        // Check if this vote ends the proposal
        if ((proposalHistory[counter].totalVoteToEnd - totalVote == 1) && (_choice == 1 || _choice == 2 || _choice == 0)) {
            proposalHistory[counter].isActive = false;
            votedAddress = [msg.sender];
        }
    }

    function terminatedProposal() public onlyOwner active {
        proposalHistory[counter].isActive = false;
    }

    function getCurrentProposal() external view returns (Proposal memory) {
        return proposalHistory[counter];
    }

    function getProposal(uint256 proposalNumber) external view returns (Proposal memory) {
        return proposalHistory[proposalNumber];
    }
}
