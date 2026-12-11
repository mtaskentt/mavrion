# MAVR Mainnet Launch Plan

**Status:** Preparation only. No mainnet deployment, public sale, liquidity operation, or exchange listing is authorized or completed.
**Target network:** TRON Mainnet (TRC-20)
**Token:** MAVRION (MAVR)
**Target supply:** 150,000,000 MAVR
**Decimals:** 18

## Current candidate contract

The candidate in contracts/MAVR.sol now mints the fixed 150,000,000 supply once and assigns six explicit genesis allocations at construction:

| Allocation | Share | MAVR |
|---|---:|---:|
| Founder | 25% | 37,500,000 |
| Community & ecosystem | 25% | 37,500,000 |
| Treasury | 15% | 22,500,000 |
| Protocol development | 15% | 22,500,000 |
| Liquidity & market operations | 15% | 22,500,000 |
| Strategic partnerships | 5% | 7,500,000 |
| **Total** | **100%** | **150,000,000** |

All six recipient addresses are constructor inputs and must be non-zero and distinct. The contract has no public mint, owner, pause, blacklist, or upgrade function. The token contract does not impose vesting or time locks: each recipient controls its allocation immediately. Do not describe any allocation as locked unless a separate, reviewed vesting/custody mechanism actually enforces it.

## Technical validation

- [ ] Pin the exact TRON Solidity compiler, optimizer settings, source commit and deployment bytecode.
- [ ] Compile with TronBox using the pinned TRON Solidity compiler.
- [ ] Run Foundry unit and negative tests against the exact candidate source.
- [ ] Run final candidate bytecode on Shasta and independently read back name, symbol, decimals, totalSupply and all six balances.
- [ ] Obtain an independent smart-contract security review.
- [ ] Verify the final Mainnet contract source and bytecode on TRONSCAN.
- [ ] Re-run compatibility checks against Mainnet settings before release; Shasta is not a substitute for Mainnet validation.

## Required before any deployment

- [ ] Confirm all six allocation wallet addresses, ownership, custody, and operational purpose.
- [ ] Confirm whether immediate, unlocked allocation to each wallet is acceptable. If vesting is required, design and independently review the vesting contracts before deployment.
- [ ] Obtain qualified Turkish legal advice on token classification, issuer obligations, public communications, initial distribution/sale, tax and the proposed trading route.
- [ ] Select a trading venue only after legal and technical review; obtain its current integration requirements and fees.
- [ ] If using a liquidity pool, determine the pair, initial liquidity amount, LP-token custody/lock policy and risk disclosures. A pool does not guarantee buyers, volume, price stability or profit.

## Operational safeguards

- Never request, store or share seed phrases or private keys.
- Never reuse a testnet key as a production custody key.
- The Shasta deployment script is testnet-only and must never be repurposed as a Mainnet deployment command.
- Do not publish a contract address until its deployment transaction and explorer record are independently verified.
- Do not accept payment for testnet MAVR.
- Mainnet deployment, token transfers, token sale, and liquidity funding each require separate explicit approval from the project owner.

## Release status

**Not ready for Mainnet.** This candidate resolves the single-wallet versus six-allocation mismatch in code, but it has not yet been compiled, tested, deployed to Shasta, independently reviewed, or legally cleared. The six intended public allocation addresses were supplied by the project owner and are kept out of the repository. Their TRON address formats and distinctness were checked; ownership, custody, and authority for each wallet have not been independently proven and must be verified before deployment. No deployment has been performed.
