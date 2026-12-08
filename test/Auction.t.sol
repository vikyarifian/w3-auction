// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/AuctionFactory.sol";

contract AuctionTest is Test {
    AuctionFactory factory;

    function setUp() public {
        factory = new AuctionFactory();
    }

    function testCreateAuction() public {
        address auctionAddr = factory.createAuction("LAP-IT-2022-089", 1 days, 2 days);
        assertTrue(auctionAddr != address(0));
    }
}
