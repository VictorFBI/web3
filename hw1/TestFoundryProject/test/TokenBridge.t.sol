// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyERC20Token.sol";
import "../src/TokenBridge.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract TokenBridgeTest is Test {
    MyERC20Token token;
    TokenBridge bridge;

    address owner = address(0x1);
    address user1 = address(0x2);
    address operator = address(0x3);

    function setUp() public {
        // Деплой токена и моста от owner
        vm.startPrank(owner);
        token = new MyERC20Token("MyToken", "MTK", 1000);
        bridge = new TokenBridge(address(token));

        bridge.grantRole(bridge.OPERATOR_ROLE(), operator);
        token.grantMinterAndBurner(address(bridge));
        vm.stopPrank();

        // Начальный баланс user1
        vm.deal(user1, 0);
    }

    
    // Депозит
    function testDeposit() public {
        vm.startPrank(owner);
        token.mint(user1, 100);
        vm.stopPrank();

        vm.startPrank(user1);
        vm.expectEmit(true, true, true, true);
        emit TokenBridge.Deposit(1, user1, 100, address(0x99));
        bridge.deposit(1, 100, address(0x99));
        vm.stopPrank();

        assertTrue(bridge.processedDeposits(1));
    }

    function testDepositFailsTwice() public {
        vm.startPrank(owner);
        token.mint(user1, 150);
        vm.stopPrank();

        vm.startPrank(user1);
        bridge.deposit(1, 100, address(0x99));

        vm.expectRevert(bytes("Deposit already processed"));
        bridge.deposit(1, 50, address(0x99));
        vm.stopPrank();
    }

    function testDepositFailsZeroAmount() public {
        vm.startPrank(user1);
        vm.expectRevert(bytes("Amount = 0"));
        bridge.deposit(2, 0, address(0x99));
        vm.stopPrank();
    }

    
    // Mint оператором
    function testMintByOperator() public {
        vm.startPrank(operator);

        uint256 depositId = 10;
        uint256 amount = 200;

        vm.expectEmit(true, true, true, true);
        emit TokenBridge.Withdraw(depositId, user1, amount);

        bridge.mint(depositId, user1, amount);

        vm.stopPrank();

        assertEq(token.balanceOf(user1), amount);
        assertTrue(bridge.processedDeposits(depositId));
    }

    function testMintFailsTwice() public {
        vm.startPrank(operator);
        bridge.mint(20, user1, 100);

        vm.expectRevert(bytes("Deposit already processed"));
        bridge.mint(20, user1, 50);
        vm.stopPrank();
    }

    function testMintFailsZeroAmount() public {
        vm.startPrank(operator);
        vm.expectRevert(bytes("Amount = 0"));
        bridge.mint(21, user1, 0);
        vm.stopPrank();
    }

    function testMintFailsNonOperator() public {
        vm.startPrank(user1);
        vm.expectRevert(
            "AccessControlUnauthorizedAccount(0x0000000000000000000000000000000000000002, 0x97667070c54ef182b0f5858b034beac1b6f3089aa2d3188bb1e8929f4fa9b929)"
        );
        bridge.mint(30, user1, 100);
        vm.stopPrank();
    }
}
