// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MyERC20Token.sol";

contract DeployMyERC20Token is Script {
    function run() external {
        // Смена адреса на deployer
        address deployer = msg.sender;

        vm.startBroadcast();

        MyERC20Token token = new MyERC20Token("MyToken", "MTK", 1000);

        console.log("Deployed MyERC20Token at:", address(token));

        // Пример mint и burn
        token.mint(deployer, 500);
        console.log("Balance after mint:", token.balanceOf(deployer));

        token.burn(deployer, 200);
        console.log("Balance after burn:", token.balanceOf(deployer));

        vm.stopBroadcast();
    }
}
