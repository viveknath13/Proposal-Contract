// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {ProposalContract} from "../src/Voting.sol";

contract DeployContract is Script {
    function run() external {
        vm.startBroadcast();
        ProposalContract proposal = new ProposalContract();
        vm.stopBroadcast();
        console.log("Deployed Proposal contract is ", address(proposal));
    }
}
