// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/MyERC20Token.sol";
import "../src/TokenBridge.sol";

contract DeployTokenBridge is Script {
    function run() external {
        vm.startBroadcast();

        MyERC20Token token = new MyERC20Token("MyToken", "MTK", 1000);
        console.log("Deployed MyERC20Token at:", address(token));
        console.log("Initial balance of deployer:", token.balanceOf(msg.sender));

        TokenBridge bridge = new TokenBridge(address(token));
        console.log("Deployed TokenBridge at:", address(bridge));

        bridge.grantRole(bridge.OPERATOR_ROLE(), msg.sender);

        uint256 depositId = 1;
        uint256 depositAmount = 100;
        bridge.deposit(depositId, depositAmount, address(0x123));
        console.log("Deposit done:", depositId, depositAmount, address(0x123));

        uint256 mintId = 2;
        uint256 mintAmount = 200;
        bridge.mint(mintId, msg.sender, mintAmount);
        console.log("Mint done:", mintId, mintAmount, msg.sender);
        console.log("Balance after mint:", token.balanceOf(msg.sender));

        vm.stopBroadcast();
    }
}
