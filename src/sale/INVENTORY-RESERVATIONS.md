# MAVR Sale Inventory Reservation — Reference Design

Status: planning/reference implementation only. This is not a live sale system.

## Purpose

Reserve the combined purchased-token amount and bonus amount before a payment request is issued. The reservation must prevent concurrent orders from exceeding either the sale inventory or the bonus inventory.

## Required invariants

1. Purchased MAVR and bonus MAVR are counted in integer base units (18 decimals); never use floating-point arithmetic.
2. A reservation consumes both sale inventory and bonus inventory in one database transaction.
3. The combined distribution may never exceed 12,500,000 MAVR, and the bonus reserve may never be negative.
4. A repeated request with the same idempotency key and identical quote returns the existing reservation. Reuse with different amounts is rejected.
5. Only a verified, sufficiently final payment can move a reservation to paid/ready-for-delivery.
6. Expired unpaid reservations release both inventories exactly once.
7. A payment that arrives after expiry is not silently accepted; it enters a manual review/refund path.
8. Every state transition writes an append-only audit event in the same transaction.
9. Client input cannot set payment status, delivery status, inventory balances, or token transfer status.
10. No private keys, seed phrases, or signing secrets are stored in the order database.

## Reservation lifecycle

`quoted -> reserved -> payment_pending -> paid -> delivery_pending -> delivered`

Alternative terminal/recovery states: `expired`, `cancelled`, `payment_review`, `refund_pending`, `refunded`, `delivery_failed`.

A quote alone does not reserve inventory. Reservation begins only on the server after validating the quote and current campaign configuration.

## Atomic transaction contract

The production database adapter must implement the following operation as one serializable transaction (or equivalent row-locking transaction):

- Lock the active campaign configuration and inventory rows.
- Check the idempotency key.
- If an identical reservation exists, return it without changing inventory.
- Reject if the campaign is inactive or the quote no longer matches the approved configuration.
- Check remaining sale and bonus inventory independently.
- Increment both reserved counters.
- Insert the reservation and audit event.
- Commit all changes together.

A process-local JavaScript mutex or in-memory counter is not sufficient for production because multiple server instances can process orders concurrently.

## Expiry worker

An expiry worker should select due unpaid reservations with row locking (for example, `FOR UPDATE SKIP LOCKED`), release both reserved amounts, mark each reservation expired, and append an audit event atomically. Re-running the worker must not release inventory twice.

## Payment and delivery gates

- Verify chain, asset contract, recipient, exact amount, transaction success, and finality on the server.
- Enforce unique chain transaction/event identifiers.
- Handle chain reorganizations and late payments explicitly.
- Deliver only after payment verification and finality checks.
- Use an idempotent delivery job and verify the resulting on-chain transfer before marking delivered.
- Keep payment proceeds, token inventory, bonus inventory, and treasury accounting separately reconcilable.

## Current illustrative campaign values

The order-engine branch contains illustrative values only: 0.055 USDT per MAVR, 10% bonus, and a combined distribution cap of 12.5 million MAVR. These are not approved public terms. Final values, inventory wallets, legal approvals, payment recipient, network, and campaign dates must be configured and reviewed before any live use.

## Not implemented

No database adapter, API endpoint, wallet connection, checkout, payment verification, expiry worker, token transfer, production secrets, or mainnet action is included. This document is an engineering contract for the next implementation stage.
