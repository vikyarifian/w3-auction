// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./Auction.sol";

contract AuctionFactory {
    address[] public deployedAuctions;

    // solc limitation: mapping key cannot be string, using keccak256 hash of kode_aset
    mapping(bytes32 => address) public assetToAuction;

    event AuctionCreated(address indexed auctionAddress, string kode_aset, address seller);

    function createAuction(
        string memory kode_aset,
        uint256 biddingDuration,
        uint256 revealDuration
    ) external returns (address) {
        bytes32 assetHash = keccak256(abi.encodePacked(kode_aset));
        require(assetToAuction[assetHash] == address(0), "Auction for asset already exists");

        Auction newAuction = new Auction(
            msg.sender,
            kode_aset,
            biddingDuration,
            revealDuration
        );

        address auctionAddress = address(newAuction);
        deployedAuctions.push(auctionAddress);
        assetToAuction[assetHash] = auctionAddress;

        emit AuctionCreated(auctionAddress, kode_aset, msg.sender);

        return auctionAddress;
    }

    function getDeployedAuctions() external view returns (address[] memory) {
        return deployedAuctions;
    }
}
