// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

import "forge-std/Script.sol";
import "../src/ConquerToken.sol";
import "../src/TokenSale.sol";

contract DeployConquerToken is Script {
    function run() external {
        vm.startBroadcast();

        // Deploy the token
        ConquerToken token = new ConquerToken();
        console.log("ConquerToken deployed at:", address(token));

        // Deploy the sale contract
        TokenSale sale = new TokenSale(address(token));
        console.log("TokenSale deployed at:", address(sale));

        // Mint tokens to the sale contract
        token.mintTokens(10000);
        token.transfer(address(sale), 5000 * 10 ** token.decimals());
        console.log("Funded TokenSale with 5000 CNQ");

        vm.stopBroadcast();
    }
}
