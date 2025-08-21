ProposalContract
This Solidity smart contract is a basic on-chain voting system that allows a designated owner to create proposals and enables external users to vote on them. The contract manages one active proposal at a time and maintains a history of past proposals.

Contract Overview
The ProposalContract inherits from OpenZeppelin's Ownable contract, giving it a single address that can perform administrative actions. The contract's primary function is to manage and track the state of a single, active proposal. It supports three types of votes: approve, reject, and pass (neutral). The outcome of a proposal is determined by a unique calculation that treats pass votes as half-strength rejection votes.

Key Features
Single-Active Proposal: The contract can only handle one proposal at a time. Once the current proposal ends, the contract is ready for a new one.

Three Vote Choices: Voters can choose to approve (1), reject (2), or pass (0) on a proposal.

Unique Voting Logic: Pass votes are counted as fractional rejection votes, a clever mechanism to prevent proposals from passing too easily with a large number of neutral votes.

Immutable History: All completed proposals are stored permanently in a history mapping.

Owner Control: The contract owner has the ability to create new proposals and, if necessary, terminate an active one.

Voter Restriction: Each address can only vote once per proposal.

Data Structures
Proposal struct
The Proposal struct is the core data model for the contract. It stores all the necessary information about a single proposal.

Field

Type

Description

description

string

A brief text description of the proposal.

approve

uint256

The number of approve votes.

reject

uint256

The number of reject votes.

pass

uint256

The number of pass (neutral) votes.

totalVoteToEnd

uint256

The required number of total votes to automatically conclude the proposal.

currentState

bool

The current state of the proposal based on the vote count (true for approved, false for rejected).

isActive

bool

Indicates whether the proposal is currently open for voting.

Functions & Modifiers
constructor()
Access: public

Description: Initializes the contract by setting the deploying address as the owner and adds the owner's address to the votedAddress list.

createProposal(string memory \_description, uint256 \_totalVoteToEnd)
Access: public

Description: Creates a new proposal. This function can only be called after the previous proposal has been terminated (either manually or by reaching totalVoteToEnd). It increments the proposal counter and initializes a new Proposal struct.

Parameters:

\_description: The text description of the proposal.

\_totalVoteToEnd: The minimum number of total votes required to end the proposal automatically.

isVoted(address \_address)
Access: public view

Description: A helper function to check if a specific address has already voted on the current proposal. It iterates through the votedAddress array to check for a match.

vote(uint8 \_choice)
Access: public

Description: Allows a user to cast their vote on the current active proposal. The function checks two conditions using modifiers:

The proposal must be active (active() modifier).

The caller must not have voted before (newVoter() modifier).

Parameters:

\_choice: An 8-bit integer representing the vote: 1 for approve, 2 for reject, and 0 for pass.

calculateCurrentState()
Access: public view

Description: A key function that determines the current state of the proposal. It applies a unique rule for pass votes:

If the number of pass votes is odd, it's rounded up to the nearest even number.

The total number of pass votes is then halved.

The proposal is considered approved (true) if the number of approve votes is strictly greater than the sum of reject votes and the "effective" pass votes. Otherwise, it is rejected (false).

terminatedProposal()
Access: public onlyOwner active

Description: Allows the contract owner to manually terminate an active proposal before the vote count reaches totalVoteToEnd.

getCurrentProposal()
Access: external view

Description: Returns the Proposal struct for the current active proposal.

getProposal(uint256 proposalNumber)
Access: external view

Description: Returns the Proposal struct for a specific proposal by its number, allowing a review of historical proposals.

Modifiers
active(): Ensures that the proposal is currently active before any action is taken.

newVoter(address \_address): Ensures that the address casting the vote has not voted on the current proposal yet.
