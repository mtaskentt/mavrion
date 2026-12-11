# MAVRION — SunSwap liquidity launch checklist

This document prepares the SunSwap path without spending TRX. It does not create a pool, approve tokens, or sign transactions.

## Current state

- Network: TRON Mainnet (not yet deployed)
- Token: MAVRION (MAVR), planned fixed supply 150,000,000, 18 decimals
- Mainnet token contract: not assigned yet
- SunSwap pair: not created
- Liquidity: not deposited
- No public market price exists until a pool is created and funded.

## Verified protocol references

The SunSwap V2 contracts repository publishes these TRON Mainnet deployments:
- V2 Factory: `TKWJdrQkqHisa1X8HUdHEfREvTzw4pMAaY`
- V2 Router: `TNJVzGqKBWkJxJB5XYSqGAwUTV15U24pPq`

Source: https://github.com/sun-protocol/sunswap-v2-contracts

SUN.io's current liquidity guide says a new token must first be submitted to TronScan with its contract address, name, symbol, and logo; pool creation follows approval. It lists V2 as the passive, full-range liquidity option and V3/V4 as concentrated-liquidity options.

Source: https://docs.sun.io/liquidity/how-to-create-liquidity/

## Required sequence after Mainnet deployment

1. Verify the MAVR contract source and token metadata on TronScan.
2. Submit MAVR token information and logo to TronScan; wait until it is displayed/approved.
3. Re-check the official SUN.io documentation and router/factory addresses before signing anything.
4. Choose the pool protocol. V2 is the simpler passive/full-range route; V3/V4 require additional range/fee decisions.
5. Decide the initial MAVR/TRX price from the amount of MAVR and TRX actually committed. For a new pool, the initial deposit ratio sets the starting price; it does not guarantee that price will hold.
6. Approve the required MAVR amount from the liquidity wallet.
7. Create/fund the pool from the liquidity wallet and record the transaction, pair address, and LP receipt.
8. Verify the pair on-chain and check that swaps are available through SUN.io.

## Important liquidity controls

- The planned liquidity allocation is 22,500,000 MAVR (15% of supply), but this is only a token allocation; it is not TRX liquidity.
- A MAVR/TRX pool requires both MAVR and TRX of chosen values. The TRX side is deposited capital exposed to price movement, not a deployment fee.
- The first deposit ratio determines the initial pool price. Do not choose it casually or promise a target market price.
- LP positions are redeemable; fees are variable and not guaranteed. Impermanent loss and price volatility can reduce the value withdrawn.
- Do not transfer the entire liquidity allocation into a pool automatically. Decide a controlled initial amount and retain a clear record of the remaining allocation.
- Never share a seed phrase or private key. All approvals and deposits must be signed in the user's wallet after reviewing the exact transaction.

## What can be completed with no TRX

- Keep the token source, allocation addresses, and deployment scripts ready.
- Prepare and review the token listing information and logo.
- Confirm the protocol version and exact contract addresses from official sources immediately before launch.
- Prepare the initial-price and liquidity worksheet.

## What still requires a funded Mainnet wallet

- Deploy MAVR on TRON Mainnet.
- Pay for TronScan listing-related steps if any are charged.
- Approve MAVR and create/fund the SunSwap pool.
- Pay TRON network resource/transaction costs.

No pool or market exists until these on-chain steps are actually completed.
