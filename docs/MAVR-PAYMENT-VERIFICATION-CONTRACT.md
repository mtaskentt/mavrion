# MAVR Purchase Flow — Payment Verification Contract

Status: **design specification only**. No payment endpoint, blockchain indexer, database connection, wallet signer, or token transfer is implemented.

## Purpose

Define the server-side checks required between a buyer reviewing an order and any future MAVR delivery. A browser, wallet popup, screenshot, or user-submitted transaction hash is never proof of payment by itself.

## Current planning assumptions (not approved terms)

- Intended token: MAVR on TRON.
- Proposed payment asset: USDT on TRON (TRC-20).
- Illustrative price: 0.055 USDT per purchased MAVR.
- Illustrative bonus: 10% of purchased MAVR.
- Combined purchased + bonus distribution ceiling: 12,500,000 MAVR.
- These values must be explicitly approved and versioned before any campaign can be activated.
- No active sale or payment collection is authorized by this specification.

## Required order lifecycle

`draft -> quoted -> reserved -> awaiting_payment -> payment_detected -> payment_confirmed -> delivery_queued -> delivered`

Exception states: `quote_expired`, `reservation_expired`, `underpaid`, `overpaid_review`, `wrong_asset_review`, `wrong_network_review`, `late_payment_review`, `reorged`, `refund_pending`, `refunded`, `delivery_failed`, `cancelled`.

Only trusted server processes may advance payment and delivery states. A client may create a draft request and view status; it cannot mark an order paid, confirmed, refunded, or delivered.

## Proposed API contract

All endpoints are future server routes. They are not present or callable today.

### 1. Create quote

`POST /api/v1/sale/quotes`

Request fields:
- `purchase_amount_mavr`: decimal string, never a JavaScript float.
- `idempotency_key`: unpredictable client-generated request key.
- `campaign_id`: server-issued campaign identifier.

Server responsibilities:
- Load the active, approved campaign configuration.
- Calculate price, payment amount, bonus and combined token amount using integer base units.
- Enforce sale and bonus inventory ceilings.
- Return an expiring quote and immutable configuration version.
- Do not reserve inventory merely because a quote was created.

Response fields:
- `quote_id`
- `campaign_version`
- `purchase_amount_base_units`
- `bonus_amount_base_units`
- `total_token_amount_base_units`
- `payment_asset_id`
- `payment_amount_base_units`
- `expires_at`

### 2. Reserve and create order

`POST /api/v1/sale/orders`

Request fields:
- `quote_id`
- `idempotency_key`
- `buyer_wallet_address`

Server responsibilities:
- Validate address syntax for the configured chain.
- Recalculate the quote against the same immutable campaign version.
- Atomically reserve purchased and bonus inventory in the database.
- Create a unique order ID and payment instructions only after reservation succeeds.
- Apply a short, explicit expiry policy.
- Never ask for or store a seed phrase or private key.

The receiving wallet address must come from protected server configuration, not the browser request. It must be reviewed and verified before any live use.

### 3. Submit transaction reference

`POST /api/v1/sale/orders/{order_id}/payment-reference`

Request fields:
- `transaction_hash`

This endpoint only records a claim for investigation. It must not mark payment as verified and must not trigger token delivery.

### 4. Read order status

`GET /api/v1/sale/orders/{order_id}`

Return only the buyer-safe order status, quoted amounts, payment instructions while valid, and support/refund guidance. Do not expose internal risk rules, private configuration, or other buyers' data.

## Trusted chain verification requirements

A backend indexer/verifier must independently locate and validate the on-chain transfer. Before accepting payment, verify all of the following:

1. Correct TRON network (Mainnet only after explicit production approval).
2. Exact approved USDT TRC-20 contract address from versioned server configuration.
3. Successful transaction execution and a real token Transfer event.
4. Event sender matches the buyer wallet recorded for the order, where the approved policy requires it.
5. Event recipient exactly matches the protected receiving wallet.
6. Transfer amount exactly matches the order amount in USDT base units.
7. Transaction/event identifier has not already been consumed by another order.
8. Order is still valid under the campaign's expiry and late-payment rules.
9. Required confirmation/finality policy has been met.
10. No reorganization or contradictory chain status invalidates the event.

A transaction hash alone is insufficient. A transfer to the wrong address, wrong asset, wrong network, or wrong amount must never cause automatic MAVR delivery.

## Duplicate, late and exceptional payments

- Enforce a unique database key on (chain_id, transaction_hash, event_index).
- Repeated indexer events must be idempotent.
- Underpayment: no delivery; route to support/manual policy.
- Overpayment: no automatic extra MAVR; route to manual review.
- Late payment after reservation expiry: do not recreate the order or deliver automatically; route to a documented refund/manual-review process.
- Reorganized or invalidated event: reverse the unfinalized payment state and block delivery.
- Refunds require their own approval, immutable audit record and verified transaction reference.

## Delivery gate

A separate delivery worker may enqueue a MAVR transfer only after:
- legal and campaign activation approvals are recorded;
- payment is independently verified and final;
- the reserved purchased and bonus inventory is still valid;
- the recipient address has passed validation;
- the order has not already been delivered;
- a secure signing/custody design has passed independent review.

The signing key must never be placed in browser code, GitHub, the order database, logs, or ChatGPT. Prefer an appropriately secured custody/signing service with least privilege and operational approval. Never request a user's seed phrase.

A delivery retry must be idempotent. Record the outgoing transaction, independently verify the transfer, and only then mark the order delivered.

## Audit and operations

Record append-only events for quote creation, reservation, payment detection, each verification check, manual review, refund approval, delivery queueing, transfer confirmation and every state transition. Store timestamps, actor/service identity, campaign version, transaction identifiers and reason codes. Do not store secrets.

Alert on:
- mismatched token contract, network, recipient or amount;
- duplicate transaction/event;
- reorganization;
- unexpected payment to the receiving wallet;
- inventory reservation failures;
- stuck payment or delivery states;
- repeated verifier failures.

## Security and test gates before production

- Independent review of payment asset and recipient configuration.
- Integration tests against a TRON node/indexer and the actual database.
- Simulated wrong-network, wrong-contract, wrong-recipient, underpayment, overpayment, duplicate-event, late-payment and reorg cases.
- Concurrency and idempotency tests across multiple server instances.
- Access-control review, rate limits, abuse protection, monitoring, backup and incident-response runbook.
- Independent security review and legal approval for the proposed distribution route.
- Explicit owner approval before enabling any Mainnet payment or token delivery.

## Not included

This document does not create a live sale, payment address, payment request, wallet connection, blockchain listener, refund service, signing integration, or token transfer. The purchase page remains a non-transactional preview. Do not send funds based on it.
