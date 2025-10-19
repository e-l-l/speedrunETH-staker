// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;
    uint256 public constant threshold = 0.01 ether;

    // Deadline is set to 60 seconds from contract deployment time
    // block.timestamp returns the current block's timestamp
    // Adding 60 seconds creates a deadline 1 minute in the future
    uint256 public deadline = block.timestamp + 72 hours;
    
    mapping(address => uint256) public balances;

    constructor(address exampleExternalContractAddress) {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
    }

    event Stake(address indexed staker, uint256 amount);

    error NotAfterDeadline();
    error ThresholdNotMet();
    error WithrawOnMetThreshold();
    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)
    function stake() public payable {
        balances[msg.sender] += msg.value;
        emit Stake(msg.sender, msg.value);
    }
    // After some `deadline` allow anyone to call an `execute()` function
        // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`
    function execute() public {
        if (block.timestamp < deadline) {
            revert NotAfterDeadline();
        }
        if (address(this).balance >= threshold) {
            exampleExternalContract.complete{value: address(this).balance}();
        }
    }
    
    function canWithdraw() public view returns (bool) {
        return block.timestamp >= deadline && address(this).balance < threshold;
    }

    // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
    function withdraw() public {
        if (block.timestamp < deadline) {
            revert NotAfterDeadline();
        }
        if (address(this).balance < threshold) {
        uint256 balance = balances[msg.sender];
        payable(msg.sender).transfer(balance);
        balances[msg.sender] = 0;
        }
        else {
            revert WithrawOnMetThreshold();
        }
    }
    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        }
        return deadline - block.timestamp;
    }
    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable {
        stake();
    }
}
