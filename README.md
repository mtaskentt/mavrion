# MAVRION NETWORK

**Beyond Every Network.**

Official website: https://mtaskentt.github.io/mavrion/  
Official contact: mavrionnetwork@gmail.com  
Repository: https://github.com/mtaskentt/mavrion

MAVRION NETWORK is an early-stage Web3 project focused on blockchain information, network tools, token research, wallet utilities and transparent on-chain data.

## MAVR token — current development status

| Field | Current candidate |
|---|---|
| Token name | MAVRION |
| Symbol | MAVR |
| Network target | TRON |
| Standard | TRC-20-compatible |
| Fixed total supply | 150,000,000 MAVR |
| Decimals | 18 |
| Contract source | `contracts/MAVR.sol` on `main` |
| Recorded Shasta deployment | `TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj` (transaction recorded successful) |

The current source on `main` defines a constructor that assigns the full fixed supply once across six distinct recipient wallets. The recorded Shasta deployment is listed below; exact deployed-bytecode correspondence to this source and final on-chain balances remain subject to reproducible-build and balance verification:

| Allocation | Share | MAVR |
|---|---:|---:|
| Founder | 25% | 37,500,000 |
| Community & ecosystem | 25% | 37,500,000 |
| Treasury | 15% | 22,500,000 |
| Protocol development | 15% | 22,500,000 |
| Liquidity & market operations | 15% | 22,500,000 |
| Strategic partnerships | 5% | 7,500,000 |
| **Total** | **100%** | **150,000,000** |

All six allocations are immediately transferable in the current candidate. The contract does not implement vesting or time locks. It has no public mint, owner/admin, pause, blacklist or upgrade function. The current candidate has not been independently audited.

## Latest Shasta testnet deployment record — not Mainnet

Project records for the latest Shasta test deployment:

- Shasta contract: `TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj`
- Deployment transaction: `7f28cce2c7a161c0d01a8214fdea79f6a18d2fee1f1a4868605468665c52f5fa`
- Founder / deployer wallet recorded for the current launch configuration: `TZAirtevyep43gNubEifv8eSF6tFRS8Dxw`
- [Shasta contract and source page](https://shasta.tronscan.org/contract/TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj/code)
- [Shasta deployment transaction](https://shasta.tronscan.org/transaction/7f28cce2c7a161c0d01a8214fdea79f6a18d2fee1f1a4868605468665c52f5fa)

The transaction is recorded as successful on Shasta. This is a testnet deployment only; Shasta tokens have no promised or implied monetary value. The Mainnet deployment must be created separately, and testnet balances do not migrate. The exact correspondence between deployed testnet bytecode and the current six-allocation source, plus the six resulting balances, must be confirmed by reproducible-build and on-chain balance checks before this configuration is treated as final.

## Important status disclosure

There is no claimed MAVR Mainnet contract, public token sale, exchange listing, or liquidity pool. Shasta testnet tokens have no promised or implied monetary value. No investment return or token price is promised.

A future Mainnet deployment is blocked pending reproducible build verification, independent smart-contract security review, wallet custody checks, Turkish legal review, deployment funding and explicit project-owner approval. Testnet balances do not migrate automatically to Mainnet.

## Project documentation

- [Sponsor brief](docs/MAVRION-SPONSOR-BRIEF.md)
- [TRON Builders League application draft](docs/TRON-BUILDERS-LEAGUE-APPLICATION-DRAFT.md)
- [Android-only Shasta workflow](docs/ANDROID-SHASTA-WORKFLOW.md)
- [Shasta test deployment runbook](docs/SHASTA-TEST-DEPLOYMENT-RUNBOOK.md)
- [Mainnet launch readiness plan](docs/MAVRION-MAINNET-LAUNCH-PLAN.md)
- [SunSwap liquidity launch checklist](docs/SUNSWAP-LIQUIDITY-READY.md)
- [TronScan token submission draft](docs/MAVR-TRONSCAN-SUBMISSION-DRAFT.md)
- [Initial paid service offers](docs/INITIAL-PAID-SERVICES.md)

## Product direction

The planned MAVRION ecosystem includes:
- Dashboard
- Web3 Toolkit
- Token Intelligence
- Wallet Tools
- Network Explorer
- Risk Intelligence
- Proofline

These are roadmap modules; availability and production readiness must be confirmed individually. The project prioritizes read-only public data and does not ask users for private keys or recovery phrases.

## Official contact

Email: mavrionnetwork@gmail.com

This repository is the official public source repository for MAVRION NETWORK.
