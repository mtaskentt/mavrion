# MAVR Tokenomics — Draft Allocation Proposal

**Document status:** Working proposal — not approved for deployment or token distribution  
**Project:** MAVRION NETWORK  
**Token:** MAVR  
**Target total supply:** 150,000,000 MAVR  
**Decimals:** 18  
**Supply policy:** Fixed supply; no future minting. Any future burn must come only from already allocated tokens, be publicly disclosed, and be irreversible.

> This document proposes an initial allocation framework for discussion and technical planning. It does not create legal rights, transfer tokens, reserve liquidity, promise returns, or authorize a sale. Percentages and schedules require explicit project-owner approval before implementation.

## 1. Proposed allocation — equal founder and community shares

| Allocation | Share | MAVR amount | Intended purpose |
|---|---:|---:|---|
| Founder | 25% | 37,500,000 | Long-term founder contribution, subject to vesting |
| Community & ecosystem | 25% | 37,500,000 | User growth, ecosystem grants, documented community incentives and adoption programs |
| Treasury reserve | 15% | 22,500,000 | Long-term operating reserve, security, infrastructure and unforeseen project needs |
| Protocol development | 15% | 22,500,000 | Core network engineering, maintenance, integrations, testing and security work |
| Liquidity & market operations | 15% | 22,500,000 | Potential future liquidity provisioning and exchange-related operational needs, subject to legal and market readiness |
| Strategic partnerships | 5% | 7,500,000 | Milestone-based ecosystem integrations and strategic contributors |
| **Total** | **100%** | **150,000,000** | |

The founder and community allocations are now proposed at equal 25% shares each (37,500,000 MAVR apiece). The remaining 50% is retained for treasury, protocol development, liquidity and strategic partnerships. This replaces the earlier 20% founder / 30% community proposal. It remains a draft, not a confirmed final allocation.

## 2. Proposed release and control rules

These are proposed safeguards, not existing on-chain locks.

- **Founder — 37.5M:** Proposed fully unlocked allocation from the outset. The founder may transfer, sell or otherwise use these tokens at their discretion. No founder vesting schedule or mandatory lock is proposed. This unrestricted status must be clearly disclosed to the community.
- **Community & ecosystem — 37.5M:** Release gradually over 60 months. Publish each program's purpose, eligibility, amount, recipient criteria and transaction references. Avoid a large unrestricted launch distribution.
- **Treasury — 22.5M:** Hold under a project-controlled multisignature wallet (proposed threshold: 3 of 5 independent signers). Publish wallet address, signer policy and every material outflow. Do not treat the full allocation as immediately spendable.
- **Protocol development — 22.5M:** Proposed 12-month cliff followed by 36 months of linear vesting. Payments to contributors should be tied to documented work or milestones.
- **Liquidity & market operations — 22.5M:** Keep segregated from treasury and founder funds. Do not deploy before legal review, market design, security review and a public liquidity policy. Any lock, unlock, market-maker arrangement or inventory movement must be disclosed. This allocation is not a promise of exchange listing or price support.
- **Strategic partnerships — 7.5M:** Proposed 12-month cliff followed by 24 months of milestone-based vesting. Publish recipient, purpose, agreement summary and release conditions where legally permissible.

## 3. Distribution principles

1. No allocation is considered circulating merely because it is assigned in this table.
2. Publish separate wallet addresses for each allocation before any mainnet distribution; never publish private keys or seed phrases.
3. Prefer independently controlled multisignature custody for treasury and operational reserves.
4. Use on-chain vesting/lock contracts where technically suitable and independently reviewed. A spreadsheet or public promise is not an enforceable lock.
5. Publish a monthly or quarterly transparency report showing opening balance, releases, transfers, burns and closing balance for each allocation wallet.
6. Do not promise a price, return, guaranteed liquidity, exchange listing or investment outcome.
7. Do not sell or accept funds for Shasta testnet tokens. Clearly distinguish the testnet prototype from any future mainnet token.

## 4. Critical implementation note

The current Shasta prototype was reported as deployed at:

- **Network:** TRON Shasta testnet
- **Contract:** `TH9T7zTM4frFHSTVYprr4hiSR13bFmr8Qw`
- **Founder/token recipient used in the deployment record:** `TAZarhoVvo42DhWQ2q69hP5k1Bw372XU2o`
- **Deployer:** `TZAirtevyep43gNubEifv8eSF6tFRS8Dxw`

These are testnet details, not a mainnet asset. The prototype constructor assigned the initial supply to one recipient wallet. This proposal does **not** mean the allocations above have already been separated, locked, or transferred on-chain.

Before a mainnet release, the project must decide whether to deploy with a carefully controlled initial recipient and then distribute to audited allocation/vesting wallets, or revise the deployment architecture. Any contract change requires fresh tests, review and explicit approval. Do not reuse a testnet private key as a production custody assumption.

## 5. Approval gates before implementation

- [ ] Project owner approves or revises all six allocation percentages and amounts.
- [ ] Confirm the founder allocation is fully unlocked and disclose this clearly; no founder vesting schedule applies.
- [ ] Treasury multisig signers and threshold are selected securely.
- [ ] Allocation wallet addresses are created and independently checked.
- [ ] Contract architecture supports the intended custody and vesting model.
- [ ] Independent smart-contract review and TRON-compatible build verification are completed.
- [ ] Qualified Turkish legal review covers distribution, promotion, sale, liquidity and any exchange or intermediary activity.
- [ ] Final tokenomics and wallet schedule are published before mainnet deployment.

**Current decision:** Draft only. No mainnet deployment, token sale, liquidity operation, or allocation transfer is authorized by this document.
