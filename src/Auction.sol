// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract Auction {
    address public seller;
    string public kode_aset;

    uint256 public startTime;
    uint256 public biddingEndTime;
    uint256 public revealEndTime;

    address public highestBidder;
    uint256 public highestBid;

    bool public ended;

    mapping(address => bytes32) public commitments;
    mapping(address => uint256) public bids;
    mapping(address => uint256) public deposits;
    mapping(address => uint256) public pendingRefunds;

    event BidCommitted(address indexed bidder, bytes32 commitment, uint256 amount);
    event BidRevealed(address indexed bidder, uint256 value);
    event AuctionFinalized(address winner, uint256 highestBid);
    event RefundWithdrawn(address indexed bidder, uint256 amount);

    constructor(
        address _seller,
        string memory _kode_aset,
        uint256 _biddingDuration,
        uint256 _revealDuration
    ) {
        seller = _seller;
        kode_aset = _kode_aset;
        startTime = block.timestamp;
        biddingEndTime = block.timestamp + _biddingDuration;
        revealEndTime = biddingEndTime + _revealDuration;
    }

    function commitBid(bytes32 commitment) external payable {
        require(block.timestamp >= startTime && block.timestamp < biddingEndTime, "Bidding period is closed");
        require(commitments[msg.sender] == bytes32(0), "Bid already committed");
        require(msg.value > 0, "Deposit must be greater than zero");

        commitments[msg.sender] = commitment;
        deposits[msg.sender] = msg.value;

        emit BidCommitted(msg.sender, commitment, msg.value);
    }

    function revealBid(uint256 value, bytes32 secret) external {
        require(block.timestamp >= biddingEndTime && block.timestamp < revealEndTime, "Reveal period is closed");
        bytes32 commitment = keccak256(abi.encodePacked(value, secret));
        require(commitments[msg.sender] == commitment, "Invalid bid revelation");

        commitments[msg.sender] = bytes32(0);
        bids[msg.sender] = value;

        emit BidRevealed(msg.sender, value);

        if (deposits[msg.sender] >= value) {
            if (value > highestBid) {
                if (highestBidder != address(0)) {
                    pendingRefunds[highestBidder] += deposits[highestBidder];
                }
                highestBid = value;
                highestBidder = msg.sender;
                uint256 refund = deposits[msg.sender] - value;
                if (refund > 0) {
                    pendingRefunds[msg.sender] += refund;
                }
            } else {
                pendingRefunds[msg.sender] += deposits[msg.sender];
            }
        } else {
            pendingRefunds[msg.sender] += deposits[msg.sender];
        }
    }

    function finalizeAuction() external {
        require(block.timestamp >= revealEndTime, "Reveal phase not finished");
        require(!ended, "Auction already finalized");

        ended = true;
        emit AuctionFinalized(highestBidder, highestBid);

        if (highestBidder != address(0) && highestBid > 0) {
            (bool success, ) = payable(seller).call{value: highestBid}("");
            require(success, "Transfer to seller failed");
        }
    }

    function withdrawRefund() external {
        uint256 amount = pendingRefunds[msg.sender];
        require(amount > 0, "No pending refund");

        pendingRefunds[msg.sender] = 0;
        emit RefundWithdrawn(msg.sender, amount);

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Refund transfer failed");
    }
}
