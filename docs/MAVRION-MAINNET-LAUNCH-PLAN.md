# MAVRION — TRON Mainnet Launch Readiness Plan

**Version:** 1.1  
**Date:** 13 December 2026  
**Current status:** NOT READY FOR MAINNET DEPLOYMENT

## 1. Current deployment facts

- Network: TRON Shasta testnet
- Repository-recorded Shasta contract reference: `TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj`
- Repository-recorded deployment transaction: `7f28cce2c7a161c0d01a8214fdea79f6a18d2fee1f1a4868605468665c52f5fa`
- Token: MAVRION (MAVR)
- Intended fixed supply in the current source: 150,000,000 × 10^18 base units
- Decimals in the current source: 18
- Repository-recorded deployer address: `TZAirtevyep43gNubEifv8eSF6tFRS8Dxw`

**Verification status:** The contract address, transaction receipt, deployed bytecode, constructor arguments and six resulting token balances have not yet been independently confirmed in this plan revision. Treat the address and transaction above as repository records, not as verified on-chain facts. A previously recorded Shasta address, `TLwJHA3FowoVEphWBRAWLfaHyy8oSTikbg`, also exists in project history; its relationship to the repository-recorded address is unresolved. Do not publish either as the definitive MAVR contract until the transaction and deployed contract are checked.

**Wallet distinction:** The deployer is the account that submitted the deployment transaction. It is not automatically the founder allocation wallet. The current source constructor requires six distinct allocation wallet addresses in this exact order: founder, community, treasury, development, liquidity and strategic partnerships. The deployer address alone does not identify or verify any of those six allocation roles.

The Shasta contract, once verified, is still not the TRON Mainnet token. Mainnet deployment creates a separate contract address and a separate token instance. Testnet balances do not migrate automatically.

## 2. Source review snapshot

The current repository source is `contracts/MAVR.sol`.

Recorded properties in the source:

- `name = "MAVRION"`
- `symbol = "MAVR"`
- `decimals = 18`
- `TOTAL_SUPPLY = 150_000_000 * 10 ** 18`
- The current candidate constructor accepts six distinct allocation wallets and mints the fixed supply once:
  - Founder: 37,500,000 MAVR (25%)
  - Community & ecosystem: 37,500,000 MAVR (25%)
  - Treasury: 22,500,000 MAVR (15%)
  - Protocol development: 22,500,000 MAVR (15%)
  - Liquidity & market operations: 22,500,000 MAVR (15%)
  - Strategic partnerships: 7,500,000 MAVR (5%)
- All six allocations are immediately transferable; no vesting or time-lock logic is implemented.
- No external mint function, owner/admin role, pause, blacklist or upgrade function is present.
- Includes `balanceOf`, `transfer`, `approve`, `allowance`, and `transferFrom`.
- Emits `Transfer` and `Approval` events.
- Repository-recorded Shasta deployment: `TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj` (TXID: `7f28cce2c7a161c0d01a8214fdea79f6a18d2fee1f1a4868605468665c52f5fa`). The project record reports a successful Shasta transaction, but this revision has not independently confirmed the receipt, deployed bytecode, constructor arguments or balances. Reproducible-build comparison and on-chain read checks remain required.

This is a source-level review only. It is not a formal audit, proof of safe deployment, or proof that the deployed bytecode exactly matches the current default-branch source.

## 3. No-funds preparation already added to the repository

- `scripts/preflight-mainnet.mjs` performs a read-only check against the TRON Mainnet endpoint.
- It checks the public deployer address, six distinct allocation addresses, compiled MAVR artifact, and six-address constructor.
- It reads the current Mainnet block and deployer TRX balance but does not sign or broadcast a transaction and does not spend TRX.
- GitHub Actions runs this read-only Mainnet preflight after compiling the TRON artifact, using only the public addresses in `.env.example`; it does not require a private key and does not broadcast a transaction.
- Run locally after installing dependencies and copying `.env.example` to `.env`: `npm run preflight:mainnet`.
- A CI preflight pass confirms only RPC reachability, the current block/balance read, address format/distinctness, and artifact/constructor shape. It is not an audit, legal clearance, wallet-ownership proof, deployment, or final Energy quote.
- Last automated check: GitHub Actions run `48866209597` passed on 11 December 2026. It read Mainnet block `88781747`, validated the six distinct addresses and compiled constructor, and reported the founder/deployer balance as `0.000000 TRX`. This is a timestamped check, not a permanent balance guarantee. No transaction was created, signed, or broadcast.

## 4. Mandatory gates before mainnet

Do not deploy until every gate below is complete.

### Gate A — Wallet custody and authority

- [ ] Confirm the founder wallet is controlled by the project founder.
- [ ] Confirm the deployer wallet is controlled by the authorized deployer.
- [ ] Confirm recovery backups are safely stored offline.
- [ ] Never place seed phrases or private keys in this repository, a browser page, chat, email or shared document.
- [ ] Agree whether deployer and founder should be separate accounts.
- [ ] Record who is authorized to approve the deployment transaction.

### Gate B — Contract and build validation

- [ ] Freeze the exact source commit intended for production.
- [ ] Pin the exact Solidity compiler version and build settings.
- [ ] Reproduce the bytecode from the frozen source in a clean environment.
- [ ] Compare deployed Shasta behavior with the intended specification.
- [ ] Review constructor parameter encoding and verify all six allocation wallet addresses in role order.
- [ ] Separately verify the deployer address and founder allocation wallet; do not assume they are the same account.
- [ ] Run tests for zero-address rejection, initial supply, balances, transfer, insufficient balance, approval, transferFrom and insufficient allowance.
- [ ] Obtain an independent smart-contract security review before production use.
- [ ] Resolve all critical and high-severity findings.

### Gate C — Token allocation and governance

- [ ] Approve a written allocation schedule for all 150,000,000 MAVR.
- [ ] Approve the six-wallet allocation schedule: Founder 25%, Community & ecosystem 25%, Treasury 15%, Protocol development 15%, Liquidity & market operations 15%, Strategic partnerships 5%.
- [ ] Explicitly acknowledge that the current candidate has no vesting or time locks and that all allocations are immediately transferable; if vesting is required, redesign and retest before deployment.
- [ ] Confirm no additional minting will be possible.
- [ ] If future burns are contemplated, document the source of tokens, authorization, execution and public proof. Burns must not be represented as guaranteed.
- [ ] Publish the allocation wallet addresses only after custody and controls are verified.

### Gate D — Legal and compliance

- [ ] Obtain written advice from qualified Turkish counsel on the token, project structure, marketing, distribution, sale, custody and any exchange/liquidity activity.
- [ ] Determine whether any registration, authorization, disclosure or other obligation applies before offering or distributing the asset.
- [ ] Do not announce a public pre-sale, accept public funds or promise listing/returns before legal clearance.
- [ ] Prepare risk disclosures, privacy terms and project terms where applicable.

### Gate E — Deployment funding and resources

- [ ] Secure a documented deployment budget.
- [ ] Estimate deployment Energy and Bandwidth against current TRON Mainnet parameters.
- [ ] Decide whether resources will be supplied by staked TRX, delegated Energy/Bandwidth or TRX burn.
- [ ] Check the current chain parameter for maximum fee limit; do not copy a stale value into production.
- [ ] Fund only the dedicated deployer account with the approved amount.
- [ ] Have a second person independently verify the network and transaction details before signing.

TRON smart-contract deployment requires Energy and Bandwidth. Energy can be obtained through staking, delegation or TRX burn; Bandwidth can be obtained through eligible account resources, free quota where sufficient, delegation or TRX burn. Actual cost depends on the compiled bytecode, constructor execution and current network parameters. The current deployment script sets `feeLimit` to 1,000,000,000 SUN (1,000 TRX) as a transaction cap, not as a quote or expected spend. Current TRON documentation states that `fee_limit` is capped by a live chain parameter (currently documented maximum 15,000 TRX) and Energy pricing / dynamic factors can change. Re-check current chain parameters and estimate the actual deployment Energy before signing; never assume the configured cap will be charged or that it guarantees success.

### Gate F — Mainnet deployment and verification

- [ ] Deploy only to TRON Mainnet after Gates A–E are signed off.
- [ ] Record the transaction ID and resulting contract address.
- [ ] Wait for a solidified receipt.
- [ ] Confirm the receipt reports successful execution.
- [ ] Confirm contract bytecode exists at the resulting address.
- [ ] Verify source code on TRONSCAN using the exact compiler and settings.
- [ ] Read and record `name`, `symbol`, `decimals` and `totalSupply`.
- [ ] Read and record `balanceOf` for each of the six constructor wallets; confirm the exact allocation amounts: 37.5M, 37.5M, 22.5M, 22.5M, 22.5M and 7.5M MAVR.
- [ ] Confirm the total supply equals exactly 150,000,000 × 10^18 base units.
- [ ] Confirm all six intended wallet balances and the complete allocation schedule.
- [ ] Publish the mainnet address only after all checks pass.

## 5. Mainnet deployment configuration — values to confirm

| Parameter | Planned value |
|---|---|
| Network | TRON Mainnet |
| Contract | MAVR |
| Name | MAVRION |
| Symbol | MAVR |
| Decimals | 18 |
| Fixed supply | 150,000,000 MAVR |
| Constructor arguments | Six independently verified allocation wallet addresses, checked in the exact role order |
| Solidity compiler | 0.8.31, subject to reproducible build validation |
| Optimizer | Must match the final verified build |
| EVM version | Must match the final verified build |
| Fee limit | Estimate from current network conditions; never assume a fixed fee |
| Source verification | Required after deployment |

Do not copy the Shasta deployment page and merely change its network check. It is a testnet-only page with a hardcoded Shasta endpoint assumption and must not be used to deploy to Mainnet.

## 6. Launch communications rules

Until mainnet deployment is confirmed:

- Say “Shasta testnet prototype” or “testnet contract”.
- Do not call the testnet contract a live mainnet coin.
- Do not claim exchange listings, liquidity, market price, audited status or guaranteed returns.
- Do not imply that testnet tokens have monetary value.
- Do not publish a mainnet launch date until the required gates and funding are complete.

After deployment, publish the verified mainnet contract address, source verification link, supply, allocation, risks and current product status.

## 7. Official technical references

- TRON deployment guide: https://developers.tron.network/docs/deploying
- TRON Bandwidth and Energy: https://developers.tron.network/docs/bandwidth-and-energy
- TRON FeeLimit and Energy cost: https://developers.tron.network/docs/set-feelimit
- Current test contract: https://shasta.tronscan.org/contract/TPh8DrFdUWQa8PfCSh6M3auPkxXFUqnjwj
- Source repository: https://github.com/mtaskentt/mavrion

## 8. Sign-off record

| Role | Name / organization | Approval date | Evidence |
|---|---|---|---|
| Founder / project owner | TBD | TBD | TBD |
| Contract reviewer | TBD | TBD | TBD |
| Legal counsel | TBD | TBD | TBD |
| Deployment operator | TBD | TBD | TBD |

---

**Release decision:** Mainnet deployment is blocked until all mandatory gates are complete. This plan is an operational checklist, not an audit or legal opinion. No-cost repository preparation does not establish wallet ownership, independent security approval, legal clearance, funding, TronScan approval or a live SunSwap market.
