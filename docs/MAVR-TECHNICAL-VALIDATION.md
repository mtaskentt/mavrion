# MAVR (MAVRION) — Technical Validation Checklist

**Status:** Preparation only — no mainnet deployment authorized  
**Token target:** 150,000,000 MAVR fixed supply  
**Current deployment:** TRON Shasta testnet prototype

## What the repository currently shows

- `contracts/MAVR.sol` defines name `MAVRION`, symbol `MAVR`, 18 decimals and a constant supply of 150,000,000 × 10^18 base units.
- The constructor mints the initial supply once to its `founderWallet` argument.
- There is no external mint function or owner-controlled mint role in the source.
- Transfers, approvals and delegated transfers are implemented.
- The expanded Foundry test suite in this development branch completed successfully in GitHub Actions: workflow run **#1**, commit `babb1eef53887edf71742a4be4b3c68f7e4fb202`, conclusion **success**. The existing Solidity checks also completed successfully in the same pull-request validation.
- A successful Foundry run validates the tested source-level behavior in that build environment. It does **not** prove TRON TVM compatibility, deployed Shasta state, independent contract audit, or mainnet readiness.
- `foundry.toml` currently pins Solidity 0.8.33, while the existing launch-plan text mentions 0.8.31 as a tentative compiler version. `package.json` also declares solc 0.8.33. The final compiler and all build settings must be reconciled and pinned before source verification or deployment.

## Tokenomics proposal

A separate working allocation proposal has been added at [MAVR-TOKENOMICS-DRAFT.md](./MAVR-TOKENOMICS-DRAFT.md). It proposes a 100% allocation of the fixed 150,000,000 MAVR supply, including community/ecosystem, treasury, protocol development, liquidity/market operations, founder and strategic partnerships.

**Important:** The allocation percentages and vesting schedules are drafts only. They have not been approved, deployed, locked, transferred or made enforceable on-chain. Owner approval and legal/security review are required before implementation.

## Immediate validation sequence

1. **Completed:** Run the Foundry test suite in GitHub Actions. Preserve the workflow result and commit reference above.
2. Compile with the exact TRON-compatible toolchain intended for deployment; do not assume an EVM/Foundry pass proves TVM compatibility.
3. Reproduce the Shasta deployment bytecode using the exact source commit, compiler, optimizer and constructor argument.
4. Compare deployed bytecode/source verification and read on-chain `name`, `symbol`, `decimals`, `totalSupply` and `balanceOf` values from an independent TRON endpoint/explorer.
5. Confirm the founder wallet and all custody controls directly with the project owner. Never request or store seed phrases/private keys.
6. Approve the tokenomics allocation schedule, vesting/lockups and wallet control model before any mainnet deployment.
7. Obtain an independent smart-contract review and qualified Turkish legal advice covering the actual distribution, promotion, sale, exchange and liquidity model.
8. Only after all gates pass, create a separate mainnet deployment release, verify it on TRONSCAN and publish the mainnet address.

## Test coverage now present in the development branch

The Foundry test file covers:
- Exact initial supply and founder balance.
- 18 decimals.
- Normal transfer and balance changes.
- Approval and transferFrom allowance accounting.
- Rejection of zero constructor wallet, zero recipient and zero spender.
- Insufficient balance and insufficient allowance.
- Supply invariance after transfers and self-transfer behavior.

These are source-level unit tests. They do not replace TRON testnet integration tests, independent audit, deployed-bytecode verification or legal review.

## Release and communication guardrails

Until a separate TRON Mainnet deployment is completed and independently verified:
- Describe MAVR only as a Shasta testnet prototype.
- Do not accept funds for testnet tokens or present them as purchasable.
- Do not claim a live market, liquidity, price, exchange listing, audit or guaranteed return.
- Marketing may describe the project, development progress and intended fixed-supply design, with the testnet status clearly visible.

**Release decision:** No mainnet deployment or public token sale is approved by this checklist. All technical, custody, allocation, security, funding and legal gates require explicit sign-off.
