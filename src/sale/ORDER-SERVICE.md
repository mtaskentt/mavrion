# MAVR Order Service Foundation

Status: **reference-only domain layer; not connected to a live backend**.

This module composes the deterministic quote engine with the transactional inventory reservation contract. It creates an order reservation record containing the buyer-submitted wallet address, campaign version, payment asset identifier, payment amount and token amounts.

## What it does

- Validates required order fields and canonical ISO-8601 timestamps.
- Calculates purchased MAVR, proposed bonus and illustrative USDT amount with integer arithmetic.
- Reserves purchased and bonus inventory together through the transactional store adapter.
- Binds idempotency to the order ID, order number, wallet address, payment amount, campaign version and payment asset.
- Returns explicit `paymentStatus: not_paid` and `deliveryStatus: not_queued` states.

## What it does not do

- It does not create a production API or database connection.
- It does not verify TRON wallet addresses or prove wallet ownership.
- It does not generate secure order IDs or authenticate users.
- It does not create payment instructions or accept funds.
- It does not monitor the blockchain, verify USDT, issue refunds, sign transactions or transfer MAVR.

## Production adapter requirements

The adapter must use a real PostgreSQL transaction and lock the campaign inventory row. It must implement the methods documented in `inventory-reservations.js`. The adapter must also enforce unique constraints for order ID, order number and idempotency key, persist every reservation and audit event in the same transaction, and reject campaign-version/configuration mismatches.

A process-local map or in-memory test adapter is not safe for production or multiple server instances.

## Tests

Run with Node.js built-in test runner:

```sh
node --test src/sale/order-service.test.js src/sale/inventory-reservations.test.js
```

Tests are authored but have not yet been executed in a Node.js environment.

## Safety gate

No live sale is active. The illustrative price, bonus, cap and proposed payment asset are not approved public terms. Legal, technical and security approval plus explicit owner authorization are required before production use. Never send funds based on this reference module.
