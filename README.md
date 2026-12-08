# w3-auction

Internal smart contracts and deployment scripts for conducting sealed-bid auctions of retired corporate assets (e.g. company laptops, vehicles, office furniture) on the company EVM sidechain.

Automates bidding schedules, commitment reveals, winner settlement, and escrow refunds for bid security deposits.

![Auction Portal Setup Placeholder](https://via.placeholder.com/800x400.png?text=Internal+Auction+Portal+Interface)

## Architecture Overview

- `src/SealedBidAuction.sol`: Primary contract managing auction lifecycle, commit-reveal phases, and fund escrow.
- `script/DeployAuction.s.sol`: Foundry deployment script targeted at internal RPC nodes.
- `script/BatchBidder.s.sol`: Script helper for automated load testing and bid commitment generation.

## Prerequisites

- [Foundry](https://getfoundry.sh/) (forge, cast, anvil)
- Access to internal sidechain RPC endpoint

## Quickstart

1. **Build contracts**
   ```bash
   forge build
   ```

2. **Run tests**
   ```bash
   forge test
   ```

3. **Deploy to sidechain**
   Set environment variables in your shell:
   ```bash
   export INTERNAL_CHAIN_RPC="http://sidechain-node.corp.internal:8545"
   export ADMIN_PRIVATE_KEY="0x..."
   ```

   Execute deployment:
   ```bash
   forge script script/DeployAuction.s.sol --rpc-url $INTERNAL_CHAIN_RPC --broadcast --private-key $ADMIN_PRIVATE_KEY
   ```

## Usage Workflow

1. **Commit Phase**: Participants submit a hash `keccak256(abi.encodePacked(bidAmount, secret))` along with deposit (`nilai_titipan`).
2. **Reveal Phase**: Participants submit raw `bidAmount` and `secret`. If hash matches deposit, bid is validated.
3. **Finalize**: Highest valid bidder wins asset; outbid participants withdraw accrued refund (`pengembalian_dana`).
