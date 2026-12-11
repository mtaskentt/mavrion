# MAVRION — Shasta test deployment runbook

This runbook is for the **six-allocation candidate only** on TRON Shasta. It does not deploy to Mainnet.

## Safety rules

- Never paste a private key, seed phrase, keystore password or wallet backup into ChatGPT, GitHub issues, chat, screenshots or source control.
- Use a newly created, disposable Shasta-only deployer wallet. Never use a Mainnet wallet key.
- The six allocation recipient addresses are public addresses, but verify each one in the wallet app before use. Address-format checks do not prove ownership.
- Keep the local `.env` file untracked. The repository ignores it.
- A successful testnet deployment does not authorize Mainnet deployment, a token sale, liquidity provisioning or exchange listing.

## Prerequisites

- A computer with Node.js 22+, npm and Git.
- Foundry installed for the Solidity unit tests.
- A fresh clone of this repository and the branch `feature/mavr-fixed-allocation-trc20`.
- A dedicated Shasta test deployer wallet with test TRX.
- The six approved allocation recipient addresses.

## 1. Prepare the project

```bash
git clone https://github.com/mtaskentt/mavrion.git
cd mavrion
git checkout feature/mavr-fixed-allocation-trc20
npm install
```

## 2. Create a local environment file

Copy `.env.example` to `.env` and fill it locally:

```bash
cp .env.example .env
```

Set:
- `TRON_PRIVATE_KEY`: private key of the dedicated Shasta-only deployer wallet.
- `MAVR_FOUNDER_WALLET`
- `MAVR_COMMUNITY_WALLET`
- `MAVR_TREASURY_WALLET`
- `MAVR_DEVELOPMENT_WALLET`
- `MAVR_LIQUIDITY_WALLET`
- `MAVR_STRATEGIC_WALLET`

Do not share the contents of `.env`. Confirm the six recipient addresses directly in the intended wallet accounts.

## 3. Run the no-transaction preflight

```bash
npm run preflight:shasta
```

This compiles the TRON artifact, derives the deployer address locally, checks all six recipient addresses for validity and uniqueness, queries the Shasta endpoint and checks the deployer's testnet balance. It does **not** sign or broadcast a transaction.

Stop if any address is unexpected, the balance is zero, the RPC is unavailable, or the artifact is missing.

## 4. Review before deployment

Read the terminal output and verify:
- The deployer address is the disposable Shasta test wallet.
- All six recipient addresses are exactly the intended addresses.
- The token supply is fixed at 150,000,000 MAVR with 18 decimals.
- You understand that all six allocations are immediately transferable; this candidate has no vesting or time locks.
- You have approved the testnet deployment transaction and its possible testnet fee.

The deployment script uses a 1,000 TRX feeLimit (a maximum fee cap, not a quoted or guaranteed actual cost). Actual network cost depends on Energy and Bandwidth. Do not proceed based only on the cap; check the current network requirements.

## 5. Deploy to Shasta only

Only after the preflight and manual review pass:

```bash
npm run deploy:shasta
```

The script is hard-coded to the Shasta endpoint. It waits for a solidified successful receipt, checks the contract address and bytecode availability, then verifies name, symbol, decimals, total supply and each of the six exact balances.

If the script reports an unknown receipt outcome, **do not run deployment again immediately**. First inspect the transaction ID it printed to avoid accidentally deploying a duplicate.

## 6. Save public verification evidence

After a successful deployment, record:
- Shasta contract address
- Deployment transaction ID
- Solidified block number
- On-chain total supply and decimals
- All six allocation balances
- Contract source verification status on the Shasta explorer

Never record or publish the deployer's private key.

## Current limitations

- This runbook is a local procedure; the repository maintainer must execute it on a trusted computer.
- It does not prove the recipient wallets are controlled by their named custodians.
- It does not provide an independent security audit.
- It does not complete Turkish legal review.
- It does not deploy or authorize a Mainnet token, public sale, liquidity pool or exchange listing.
