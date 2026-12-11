# MAVR Tokenomics — Draft Allocation Proposal

**Document status:** Founder-approved allocation baseline for planning; technical, legal and distribution implementation still pending  
**Project:** MAVRION NETWORK  
**Token:** MAVR  
**Target total supply:** 150,000,000 MAVR  
**Decimals:** 18  
**Supply policy:** Fixed supply; no future minting. Any future burn must come only from already allocated tokens, be publicly disclosed, and be irreversible.

 > The six allocation percentages and amounts below reflect the founder's current project decision for planning. This document does not create legal rights, transfer tokens, reserve liquidity, promise returns, or authorize a sale. Operational controls, wallet setup, legal review and mainnet implementation remain pending.

## 1. Agreed allocation baseline — equal founder and community shares

| Allocation | Share | MAVR amount | Intended purpose |
|---|---:|---:|---|
| Founder | 25% | 37,500,000 | Long-term founder contribution, subject to vesting |
| Community & ecosystem | 25% | 37,500,000 | User growth, ecosystem grants, documented community incentives and adoption programs |
| Treasury reserve | 15% | 22,500,000 | Long-term operating reserve, security, infrastructure and unforeseen project needs |
| Protocol development | 15% | 22,500,000 | Core network engineering, maintenance, integrations, testing and security work |
| Liquidity & market operations | 15% | 22,500,000 | Potential future liquidity provisioning and exchange-related operational needs, subject to legal and market readiness |
| Strategic partnerships | 5% | 7,500,000 | Milestone-based ecosystem integrations and strategic contributors |
| **Total** | **100%** | **150,000,000** | |

The current allocation decision is 25% founder and 25% community (37,500,000 MAVR each). The remaining 50% is assigned to treasury, protocol development, liquidity and strategic partnerships. This supersedes the earlier 20% founder / 30% community proposal. The allocation is the approved planning baseline; it has not yet been implemented on-chain.

## 2. Proposed release and control rules

The founder's unlocked status is part of the current decision. Other controls below are implementation proposals, not existing on-chain locks.

- **Founder — 37.5M:** Proposed fully unlocked allocation from the outset. The founder may transfer, sell or otherwise use these tokens at their discretion. No founder vesting schedule or mandatory lock is proposed. This unrestricted status must be clearly disclosed to the community.
- **Community & ecosystem — 37.5M:** Release gradually over 60 months. Use controlled, staged community programs. Keep internal campaign tactics and unreleased roadmap details confidential, while disclosing material token distributions and any information required by law.
- **Treasury — 22.5M:** Hold under a project-controlled multisignature wallet (proposed threshold: 3 of 5 independent signers). Use a documented multisignature policy and appropriate public disclosures for material movements. Do not treat the full allocation as immediately spendable.
- **Protocol development — 22.5M:** Proposed 12-month cliff followed by 36 months of linear vesting. Payments to contributors should be tied to documented work or milestones.
- **Liquidity & market operations — 22.5M:** Keep segregated from treasury and founder funds. Do not deploy before legal review, market design, security review and a public liquidity policy. Any lock, unlock, market-maker arrangement or inventory movement must be disclosed. This allocation is not a promise of exchange listing or price support.
- **Strategic partnerships — 7.5M:** Proposed 12-month cliff followed by 24 months of milestone-based vesting. Keep partnership negotiations and unreleased plans confidential; make disclosures required by law and disclose material token transfers.

## 3. Distribution principles

1. No allocation is considered circulating merely because it is assigned in this table.
2. Publish separate wallet addresses for each allocation before any mainnet distribution; never publish private keys or seed phrases.
3. Prefer independently controlled multisignature custody for treasury and operational reserves.
4. Use on-chain vesting/lock contracts where technically suitable and independently reviewed. A spreadsheet or public promise is not an enforceable lock.
5. Maintain internal allocation and transaction records; make material disclosures at an appropriate cadence and comply with applicable legal disclosure duties. Unreleased strategy and campaign details may remain confidential.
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

- [x] Founder has approved the six allocation percentages and amounts as the planning baseline.
- [x] Founder allocation is fully unlocked; no founder vesting schedule or mandatory lock applies.
- [ ] Treasury multisig signers and threshold are selected securely.
- [ ] Allocation wallet addresses are created and independently checked.
- [ ] Contract architecture supports the intended custody and vesting model.
- [ ] Independent smart-contract review and TRON-compatible build verification are completed.
- [ ] Qualified Turkish legal review covers distribution, promotion, sale, liquidity and any exchange or intermediary activity.
- [ ] Final tokenomics and wallet schedule are published before mainnet deployment.

**Current decision:** Allocation baseline approved for planning. No mainnet deployment, token sale, liquidity operation, or allocation transfer is authorized by this document.
