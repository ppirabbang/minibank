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

    // onlyOwner modifier가 안 붙는 이유 : 붙이면 owner가 아닌 사람은 withdraw 함수를 호출 조차 할 수 없음, 즉 자기 장부가 아닌 사람은 인출을 못하는게 아니라 호출 조차 못하게 됨,
    // 자기 장부는 balances[msg.sender]에서 걸러지는거임, alice가 호출하던 bob이 호출하던 자기 장부의 잔액만 인출할 수 있는거임
    function withdraw(uint256 amount) external whenNotPaused {
      if (balances[msg.sender] < amount) {
        revert Insufficient();
      }
      // 1. 취약 버전은 이더 먼저 전송
      (bool ok, ) = payable(msg.sender).call{value: amount}("");
      if(!ok) revert TransferFailed();

      // 2. 이더 전송 이후 장부 변경
      balances[msg.sender] = 0;
      emit Withdraw_(msg.sender, amount);

      // 왜 이게 뚫리냐면, 1에서 공격자에게 ETH를 보내는 순간 제어권이 공격자 컨트랙트로 넘어갑니다. 그 사이 2는 아직 실행 안 됐으니 장부는 여전히 그대로입니다. 공격자가 그 틈에 withdraw를 또 부르면, 장부상 잔액이 안 줄었으니 또 통과됩니다.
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

    receive() external payable whenNotPaused {
      balances[msg.sender] += msg.value;
      emit Deposit(msg.sender, msg.value, address(this).balance);
    }

    // bank.deposit{value: 1 ether}();
    // 봉투: "deposit을 실행해라, 1 ETH 실음"  → deposit() 실행
    // address(bank).call{value: 1 ether}("");
    // 봉투: "1 ETH 실음" + 지시는 비어 있음("")  → receive() 실행
}
