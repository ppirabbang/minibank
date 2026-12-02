// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MiniBank {
    // 상태 변수를 직접 설계하세요
    mapping(address => uint256) public balances;
    address public owner;
    bool public paused;
    
    // 이벤트를 직접 선언하세요
    event Deposit_(address sender, uint256 amount);
    event Withdraw_(address sender, uint256 amount);
    event PausedSet(bool paused);
    event Deposit(address indexed sender, uint256 amount, uint256 balance);

    // 에러를 직접 선언하세요
    error Unauthorized();
    error Insufficient();
    error TransferFailed();
    error Paused();

    // modifier를 직접 만드세요 (2개 이상)
    modifier onlyOwner() {
      require(msg.sender == owner, "Not equal sender and owner");
      _;
    }
    modifier whenNotPaused() {
      if (paused) revert Paused();
      _;
    }
  
    constructor() {
      owner = msg.sender;
    }

    function deposit() external payable whenNotPaused {
      balances[msg.sender] += msg.value;
      emit Deposit_(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external whenNotPaused {
      if (balances[msg.sender] < amount) {
        revert Insufficient();
      }
      balances[msg.sender] -= amount;
      (bool ok, ) = payable(msg.sender).call{value: amount}("");
      if(!ok) revert TransferFailed();
      emit Withdraw_(msg.sender, amount);
    }

    function balanceOf(address user) external view returns (uint256) {
      if (msg.sender != owner) {
        revert Unauthorized();
      }
      return balances[user];
    }

    function pause() external onlyOwner{
      paused = true;
      emit PausedSet(true);
    }

    function unpause() external onlyOwner{
      paused = false;
      emit PausedSet(false);
    }

    receive() external payable {
      balances[msg.sender] += msg.value;
      emit Deposit(msg.sender, msg.value, address(this).balance);
    }
}
