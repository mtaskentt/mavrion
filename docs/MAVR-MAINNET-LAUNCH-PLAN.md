# MAVR Mainnet Launch Plan

**Status:** Preparation only. No mainnet deployment, public sale, liquidity operation, or exchange listing is authorized or completed.
**Target network:** TRON Mainnet (TRC-20)
**Token:** MAVRION (MAVR)
**Target supply:** 150,000,000 MAVR
**Decimals:** 18

## Current verified repository facts

- The current source file `contracts/MAVR.sol` declares name `MAVRION`, symbol `MAVR`, 18 decimals and a fixed initial supply of 150,000,000 × 10^18 base units.
- The constructor assigns the entire initial supply to one `founderWallet` address.
- There is no public/external mint function in the source.
- This source inspection is not an independent audit and does not establish TRON Mainnet compatibility.
- The repository's current source is a prototype; a Shasta testnet deployment is not a mainnet asset and has no financial value.

## Required launch gates

### 1. Resolve token distribution before deployment
- [ ] Decide and document whether the 150M supply is deployed to one initial wallet and then distributed, or whether the deployment architecture is changed to support allocation wallets.
- [ ] Independently verify all six allocation wallet addresses and custody arrangements.
- [ ] Implement and test any required vesting/lock contracts before claiming that allocations are locked.
- [ ] Reconcile the on-chain distribution with the founder-approved planning baseline:
  - Founder: 37,500,000 (25%), fully unlocked.
  - Community & ecosystem: 37,500,000 (25%).
  - Treasury: 22,500,000 (15%).
  - Protocol development: 22,500,000 (15%).
  - Liquidity & market operations: 22,500,000 (15%).
  - Strategic partnerships: 7,500,000 (5%).
- [ ] Publish which amounts are circulating, reserved, locked, vested, or not yet distributed. Do not imply a paper allocation is an on-chain lock.

### 2. Technical validation
- [ ] Pin the exact Solidity compiler, optimizer settings, source commit and deployment bytecode.
- [ ] Compile with a TRON-compatible toolchain and confirm TVM compatibility; an EVM/Foundry test pass alone is insufficient.
- [ ] Run unit, integration and negative tests on Shasta using the final candidate bytecode.
- [ ] Obtain an independent smart-contract security review.
- [ ] Verify the final mainnet contract source and bytecode on TRONSCAN.
- [ ] Independently read back name, symbol, decimals, totalSupply, balances and transfer behavior after deployment.

### 3. Legal and distribution review
- [ ] Obtain qualified Turkish legal advice on token classification, issuer obligations, public communications, initial distribution/sale, tax and the proposed trading route.
- [ ] Do not operate an exchange, broker, custody service, order book or customer-fund collection flow without the required authorization.
- [ ] If seeking a centralized-platform listing, apply directly to a platform whose current authorization/status has been checked against official SPK information.
- [ ] Do not describe a platform's temporary activity-list status as a full operating authorization.
- [ ] Do not treat a decentralized liquidity pool as a regulatory workaround.

### 4. Market access and liquidity
- [ ] Select the intended first trading venue only after legal and technical review.
- [ ] Obtain the venue's written token-integration requirements, fees, custody requirements and review process.
- [ ] Prepare a factual listing pack: verified contract address, source verification, tokenomics, allocation wallet disclosures, risk disclosures, project contacts, security review and operational plan.
- [ ] Decide whether a liquidity pool is appropriate, and document the pair, initial liquidity amount, ownership/control, LP-token handling, lock policy and risk disclosures.
- [ ] Never claim that a pool or listing guarantees buyers, volume, price stability or profit.

## Non-negotiable safeguards

- Never request, store or share seed phrases or private keys.
- Never reuse a testnet key as a production custody key.
- Do not publish a mainnet contract address until the deployment transaction and explorer record are independently verified.
- Do not accept payment for testnet MAVR.
- Do not promise a listing, price, return, liquidity or buyer demand.
- Mainnet deployment, token transfers, token sale, and liquidity funding each require separate explicit approval from the project owner.

## Release status

**Not ready for mainnet deployment.** The most important blocker is that the current contract constructor assigns all 150M MAVR to a single wallet, while the agreed allocation framework has not yet been implemented as separate on-chain controls. Resolve distribution, technical compatibility, independent security review and legal review before any mainnet release.
