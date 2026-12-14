# MAVR reference order calculation engine

Status: **reference implementation only — not connected to a live sale**.

This folder contains deterministic integer-only quote calculations. It does not accept payments, verify blockchain transactions, connect wallets, write to a database, or transfer MAVR.

## Planning inputs represented here

- Token precision: 18 decimals.
- Illustrative price: 0.055 USDT per purchased MAVR.
- Illustrative bonus: 10% of purchased MAVR.
- Combined purchased-token plus bonus distribution ceiling: 12,500,000 MAVR.
- USDT payment precision: 6 decimals.

These are planning assumptions, not a public offer, a guaranteed market price, or authorization to sell.

## Rounding and cap rules

All token calculations use integer base units (BigInt), never JavaScript floating-point arithmetic. Bonus base units are rounded down. Payment is calculated in micro-USDT and rounded up to avoid quoting less than the exact amount.

The maximum sale amount is derived as floor(12,500,000 MAVR × 10,000 / 11,000). The bonus is then calculated as 10% of that purchase amount, rounded down to one token base unit. The resulting combined amount is one base unit below the 12.5M cap; this conservative remainder avoids exceeding the ceiling.

## Run tests

Requires Node.js with built-in test runner support: `node --test`.

## Required before any production use

1. Obtain qualified Turkish legal advice and confirm the permitted distribution/sale route.
2. Approve final price, bonus terms, limits, dates, payment asset, receiving wallets, and refund rules.
3. Review this arithmetic independently and add integration tests against the actual database schema.
4. Implement atomic inventory reservations and idempotent order processing on a trusted server.
5. Verify chain, asset contract, recipient, amount, confirmations/finality, duplicate transactions, and reorg handling.
6. Complete security review and operational controls.

A browser quote is informational only. The server and database must recalculate and reserve inventory atomically; never trust client-submitted totals. No production endpoint or blockchain transfer should be enabled by this reference module.
