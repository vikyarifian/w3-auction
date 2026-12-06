// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import "../src/AuctionFactory.sol";

contract DeployAuction is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));

        vm.startBroadcast(deployerPrivateKey);

        AuctionFactory factory = new AuctionFactory();

        // Seed initial asset auctions for retired hardware (lelang_inventaris)
        factory.createAuction("LAP-IT-2022-089", 1 days, 2 days);
        factory.createAuction("PC-FIN-2021-014", 1 days, 2 days);

        vm.stopBroadcast();
    }
}
