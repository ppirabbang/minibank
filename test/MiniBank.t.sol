// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MiniBank} from "../src/MiniBank.sol";

contract MiniBankTest is Test {
  MiniBank bank;
  address alice = makeAddr("alice");

  function setUp() public {
    bank = new MiniBank();
    vm.deal(alice, 10 ether);
  }

  function test_Deposit() public {
    vm.prank(alice);
    bank.deposit{value: 1 ether}();
    // alice 지갑에는 10 이더가 있는거고 이거는 컨트랙트 장부에 1 이더 예금하는거라 alice 지갑에는 9 이더, 컨트랙트 장부에는 1 이더
    assertEq(bank.balances(alice), 1 ether);
  }
  // setUp() — 테스트 하나를 실행할 때마다 먼저 실행됩니다. 매번 깨끗한 상태에서 시작하게 해 줍니다.
  // makeAddr("alice") — 가짜 지갑 주소를 하나 만듭니다. 사람 이름을 주면 그에 맞는 주소가 나옵니다.
  // vm.deal(alice, 10 ether) — alice에게 10 ETH를 그냥 줍니다. 테스트에서만 가능합니다.
  // vm.prank(alice) — 다음 호출 한 번만 alice가 한 것으로 위장합니다. 그래서 deposit 안에서 msg.sender가 alice가 됩니다.

  function test_Withdraw() public {
    vm.prank(alice);
    bank.deposit{value: 1 ether}();

    uint256 balancesBefore = alice.balance;

    vm.prank(alice);
    bank.withdraw(0.5 ether);

    assertEq(bank.balances(alice), 0.5 ether);
    assertEq(alice.balance, balancesBefore + 0.5 ether);
  }

  function test_RevertWhen_WithdrawTooMuch() public {
    vm.prank(alice);
    bank.deposit{value: 1 ether}();
    // 장부에 1 이더 예금

    vm.prank(alice);
    vm.expectRevert(MiniBank.Insufficient.selector);
    bank.withdraw(2 ether);
    // 예금된게 1 이더인데 2 이더 인출을 요청했으니 실패하는게 당연
  }

  // alice.balance — alice 지갑에 실제로 들어 있는 ETH입니다. bank.balances(alice)는 컨트랙트가 장부에 적어 둔 숫자이고, 이건 진짜 잔액입니다. 둘을 같이 확인하는 게 중요합니다. 장부만 줄고 ETH는 안 나가는 버그가 가장 흔하기 때문입니다. 처음에 고치셨던 withdraw가 정확히 그 버그였습니다.

  // vm.expectRevert(...) — "다음 호출은 실패해야 정상"이라고 선언합니다. 실패하면 테스트가 통과하고, 성공해 버리면 테스트가 깨집니다.

  // MiniBank.Insufficient.selector — 어떤 에러로 실패했는지까지 확인합니다. vm.expectRevert()만 쓰면 아무 이유로 실패해도 통과해 버려서, 엉뚱한 에러를 놓칩니다.

  // 순서 — vm.prank을 먼저, vm.expectRevert를 그 다음, 실제 호출을 마지막에 둡니다.
}