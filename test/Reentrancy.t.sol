// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "../lib/forge-std/src/Test.sol";
import {MiniBank} from "../src/VulnerableBank.sol";
import {Attacker} from "../src/Attacker.sol";      // ← 추가

contract VulnerableBankTest is Test {
    // ① 변수는 여기서 타입 붙여 선언만
    MiniBank vbank;
    Attacker attacker;
    address alice;
    address bob;

    // ② 준비 작업은 전부 setUp() 안으로
    function setUp() public {
        vbank = new MiniBank();
        alice = makeAddr("alice");
        bob   = makeAddr("bob");

        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);

        vm.prank(alice);
        vbank.deposit{value: 5 ether}();

        vm.prank(bob);
        vbank.deposit{value: 5 ether}();

        attacker = new Attacker(vbank);
    }

    // ③ 실제 공격 + 검증은 test_ 함수에 (이건 본인이 작성)
    function test_Attack() public {
        assertEq(address(vbank).balance, 10 ether);
        assertEq(address(attacker).balance, 0);

        vm.deal(address(this), 1 ether);
        attacker.attack{value: 1 ether}();

        assertEq(address(vbank).balance, 0);
        assertGt(address(attacker).balance, 1 ether);
    }
}