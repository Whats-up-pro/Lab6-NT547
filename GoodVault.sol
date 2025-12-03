// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract GoodVault {
    mapping(address => uint256) public balances;
    address public immutable owner;

    bool private locked;

    modifier nonReentrant() {
        require(!locked, "ReentrancyGuard: reentrant call");
        locked = true;
        _;
        locked = false;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // Deposit uses msg.sender (not tx.origin)
    function deposit() public payable {
        require(msg.value > 0, "No ETH sent");
        balances[msg.sender] += msg.value;
    }

    // Withdraw follows Checks-Effects-Interactions and has reentrancy guard
    function withdraw(uint256 amount) public nonReentrant {
        require(amount > 0, "Amount must be > 0");
        uint256 balance = balances[msg.sender];
        require(balance >= amount, "Insufficient balance");

        // Effects
        balances[msg.sender] = balance - amount;

        // Interaction
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    // Remove destructive functionality; if needed, provide owner-controlled withdraw of contract balance
    function emergencyWithdraw(uint256 amount) public onlyOwner nonReentrant {
        require(amount > 0, "Amount must be > 0");
        require(address(this).balance >= amount, "Vault balance low");
        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
