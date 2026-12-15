# MIYA — testnet preparation

This is an isolated development area for the MIYA token inside the MAVRION repository. It does not modify the existing MAVR token contract or the public website.

## Agreed token model

- Name / symbol: MIYA / MIYA
- Intended network: BNB Smart Chain
- Standard: ERC-20 compatible with BEP-20
- Fixed supply: 100,000,000,000 MIYA
- Decimals: 18
- Founder allocation: 25,000,000,000 MIYA (25%)
- One project wallet: 75,000,000,000 MIYA (75%)
- Project-wallet accounting buckets: community 10B, early sale up to 15B, market allocation 50B
- Token transfer tax: 0%
- No post-deployment minting, owner/admin role, blacklist, pause, arbitrary balance changes, transfer restrictions, or upgrade mechanism.

The three project accounting buckets are not separate on-chain wallets. The base token contract only transfers the 75B project allocation to the single project wallet. Sale processing, community reward campaigns, and the staged market-release process are not implemented in this token contract.

## Test network

- Network: BNB Smart Chain Testnet
- Chain ID: 97
- Native test currency: tBNB
- RPC: https://bsc-testnet-dataseed.bnbchain.org
- Explorer: https://testnet.bscscan.com/

Testnet tokens have no monetary value. The testnet deployment is a rehearsal only.

## Build and test

From this directory, with Foundry installed:

```sh
forge install OpenZeppelin/openzeppelin-contracts@v5.2.0 --no-commit
forge build
forge test -vv
```

## Deployment is intentionally not automated

No deployment script, private key, seed phrase, wallet connection, sale activation, liquidity operation, or mainnet action is included here. Testnet deployment must be reviewed and explicitly approved before any wallet transaction.

Before mainnet:
1. Confirm the two wallet addresses and verify control of both.
2. Review the exact source and compiler settings.
3. Complete independent security review.
4. Test deployment and verify allocations and transfers on testnet.
5. Confirm sale, giveaway, treasury-use, and liquidity procedures.
6. Obtain explicit approval for the mainnet deployment.

This repository content is a development draft, not an audit report or a claim that MIYA is already deployed or available to trade.
