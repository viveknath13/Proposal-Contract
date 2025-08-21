// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test,console} from "forge-std/Test.sol";
import {ProposalContract} from "../src/Voting.sol";

contract TestProposal is Test {
    ProposalContract public proposal;
    address public Vivek = makeAddr("vivkek");
    address public Bobby = makeAddr("Bobby");
    address public alice  = makeAddr("alice");
    address public charlie = makeAddr("charlie");
    address public Bob = makeAddr("Bob");

    function setUp() external {
        proposal = new ProposalContract();
    }

    function testCreateProposal() external {
        vm.prank(Vivek);
        string memory Description = "Linux";
        uint256 totalVoteToEnd = 100;
        proposal.createProposal(Description, totalVoteToEnd);
        ProposalContract.Proposal memory createProposal = proposal.getProposal(1);

        assertEq(createProposal.description, Description);
        assertEq(createProposal.approve, 0);
        assertEq(createProposal.reject, 0);
        assertEq(createProposal.pass, 0);
        assertEq(createProposal.totalVoteToEnd, totalVoteToEnd);
        assertEq(createProposal.isActive, true);
    }

    function testMultipleProposal() external {
        vm.prank(Vivek);

        string memory description = "Vivek";
        uint256 totalVoteToEnd = 10;

        proposal.createProposal(description, totalVoteToEnd);

        vm.prank(Bobby);
        string memory description2 = "Bobby";
        uint256 totalVoteToEnd2 = 20;

        proposal.createProposal(description2, totalVoteToEnd2);
        ProposalContract.Proposal memory vivekProposal = proposal.getProposal(1);
        ProposalContract.Proposal memory BobbyProposal = proposal.getProposal(2);

        assertEq(vivekProposal.description, description);
        assertEq(vivekProposal.totalVoteToEnd, totalVoteToEnd);
        assertEq(BobbyProposal.description, description2);
        assertEq(BobbyProposal.totalVoteToEnd, totalVoteToEnd2);
    }


    function testRevertIfDescriptionNotProvided() external{

        vm.prank(Vivek);
        vm.expectRevert(ProposalContract.DescriptionNotProvided.selector);
        proposal.createProposal("",0);
    }

    function testProposalWithZeroVote() external{
        vm.prank(Bobby);
        proposal.createProposal("Zero Vote",0);
        ProposalContract.Proposal memory createProposal = proposal.getProposal(1);


        assertEq(createProposal.totalVoteToEnd,0);
    
    }

    function testVoteApprove() external {
        vm.prank(Bobby);
        string memory description = "Bobby";
        uint256 totalVoteToEnd  = 40;
        proposal.createProposal(description,totalVoteToEnd);

        vm.prank(Vivek);
        proposal.vote(1);

        ProposalContract.Proposal memory getProposal = proposal.getProposal(1);

        assertEq(getProposal.description,description);
        assertEq(getProposal.approve,1);
        assertEq(getProposal.reject ,0);
        assertEq(getProposal.pass,0);
        assertEq(getProposal.totalVoteToEnd,totalVoteToEnd);

    }

    function testVoteRejected() external {
        vm.prank(Bobby);
        proposal.createProposal("This proposal should be reject",10);
        vm.prank(Vivek);
        proposal.vote(2);

        ProposalContract.Proposal memory getProposal = proposal.getProposal(1);

        assertEq(getProposal.description,"This proposal should be reject");
        assertEq(getProposal.approve,0);
        assertEq(getProposal.reject ,1);
        assertEq(getProposal.pass,0);
        assertEq(getProposal.totalVoteToEnd,10);
    }

    function testVotePass() external {

        vm.prank(Bobby);
        proposal.createProposal("This proposal should be reject",10);
        vm.prank(Vivek);
        proposal.vote(0);

        ProposalContract.Proposal memory getProposal = proposal.getProposal(1);

        assertEq(getProposal.description,"This proposal should be reject");
        assertEq(getProposal.approve,0);
        assertEq(getProposal.reject ,0);
        assertEq(getProposal.pass,1);
        assertEq(getProposal.totalVoteToEnd,10);

    }


    function testMultipleVoter() external {

        vm.prank(Bobby);
        string memory Description = "Web3 is the future of internet";
        uint256 totalVoteToEnd = 10;

        proposal.createProposal(Description, totalVoteToEnd);
        vm.prank(Vivek);
        proposal.vote(1);
        vm.prank(alice);
        proposal.vote(1);
        vm.prank(charlie);
        proposal.vote(2);
        vm.prank(Bob);
        proposal.vote(0);


        ProposalContract.Proposal memory result = proposal.getProposal(1);


        assertEq(result.description,Description);
        assertEq(result.approve,2);
        assertEq(result.reject,1);
        assertEq(result.pass,1);
        assertEq(result.totalVoteToEnd,totalVoteToEnd);
        assertEq(result.isActive,true);

        console.log("total vote approved",result.approve);
        console.log("total vote Rejected",result.reject);
        console.log("total vote pass",result.pass);

    }



}
