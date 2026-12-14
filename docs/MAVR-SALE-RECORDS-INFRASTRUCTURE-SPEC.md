# MAVR Sale Records Infrastructure — Specification

**Status:** Design specification only. Not deployed. No payments, wallet connections, token transfers, or personal data collection are active.

## 1. Purpose and activation boundary

Define an auditable record model for a future MAVR sale. This document does not authorize a sale and must not be treated as a live offer. The current candidate terms (0.055 USDT per purchased MAVR, 10% conditional bonus, 12,500,000 MAVR combined distribution ceiling) are planning assumptions only. They must be approved through legal, technical, governance, and owner review before being configured.

No endpoint described here may accept funds or initiate token transfers until all activation gates in the infrastructure foundation document are satisfied and the owner gives explicit approval.

## 2. Core entities

### Sale configuration (versioned, immutable after activation)
- `sale_id`: internal unique identifier.
- `config_version`: monotonically increasing version.
- `status`: draft | approved | active | paused | closed.
- `chain_id`: exact approved chain identifier; never infer from a wallet UI.
- `payment_asset`: symbol, canonical contract address, decimals.
- `payment_recipient`: approved receiving wallet address.
- `token_contract`: approved MAVR contract address.
- `unit_price`: exact decimal/rational representation; never floating-point.
- `bonus_rate`: exact rational representation and eligibility rules.
- `purchased_token_cap`, `bonus_token_cap`, `combined_token_cap`.
- `starts_at`, `ends_at`, `order_expiry_seconds`.
- `terms_hash`: hash of the approved terms version.
- `approved_by`, `approved_at`, `created_at`.

A configuration change creates a new version. Never silently alter the terms attached to an existing order.

### Order
- `order_id`: server-generated, unguessable public identifier.
- `idempotency_key_hash`: hashed client request key; unique per buyer/session scope.
- `sale_id`, `config_version`, `terms_hash`.
- `buyer_wallet`: normalized public wallet address; no private keys or seed phrases.
- `chain_id`, `payment_asset_contract`, `payment_decimals`.
- `requested_mavr_amount`, `bonus_mavr_amount`, `total_mavr_amount`: integer base units.
- `unit_price`, `expected_payment_amount`: exact decimal/base-unit values.
- `status`, `created_at`, `expires_at`, `updated_at`.
- `quote_snapshot`: immutable copy of the approved pricing and bonus rules used for this order.

### Payment
- `payment_id`, `order_id`.
- `chain_id`, `transaction_hash`, `log_index` (where applicable).
- `from_wallet`, `to_wallet`, `asset_contract`.
- `amount_base_units`, `asset_decimals`.
- `block_number`, `block_hash`, `confirmations`.
- `verification_status`: detected | confirming | confirmed | rejected | reversed_or_reorged.
- `verified_at`, `verifier_version`, `failure_reason_code`.
- Unique constraint on (chain_id, transaction_hash, log_index) to prevent replay/double credit.

### Delivery
- `delivery_id`, `order_id`, `payment_id`.
- `recipient_wallet`, `token_contract`, `chain_id`.
- `purchased_amount_base_units`, `bonus_amount_base_units`, `total_amount_base_units`.
- `transaction_hash`, `status`: queued | prepared | submitted | confirmed | failed.
- `signing_policy_reference`, `created_at`, `confirmed_at`.
- Delivery records are append-only; corrections are represented by compensating events, never by erasing history.

### Refund
- `refund_id`, `order_id`, `payment_id`, `reason_code`.
- `amount_base_units`, `asset_contract`, `recipient_wallet`.
- `status`: requested | reviewed | approved | submitted | confirmed | rejected.
- `transaction_hash`, `reviewed_by`, timestamps.

### Audit event
- `event_id`, `occurred_at`, `actor_type`, `actor_id`.
- `entity_type`, `entity_id`, `event_type`.
- `previous_event_hash`, `event_hash`, `metadata_redacted`.
- Append-only, access-controlled, backed up independently. Never store secrets or unnecessary personal data in metadata.

## 3. Order lifecycle

Allowed normal progression:

`quoted → awaiting_payment → payment_detected → payment_confirmed → delivery_pending → delivered`

Exception states:

`expired`, `underpaid`, `overpaid_review`, `payment_rejected`, `delivery_failed`, `refund_pending`, `refunded`, `cancelled`.

Only the server-side verifier may move an order into a payment-confirmed state. Browser redirects, screenshots, wallet success popups, user-submitted transaction hashes, and client-side callbacks are not proof of payment. A chain indexer/verifier must independently inspect the canonical chain data.

## 4. Verification rules

Before crediting payment, verify all of the following server-side:
1. Exact approved chain ID and canonical token/payment asset contract.
2. Transaction is successful and sufficiently confirmed under the approved finality policy.
3. Correct receiving wallet and correct asset.
4. Exact amount in base units, decimals, and order currency.
5. Payment timestamp is within the order's validity window, subject to an approved late-payment policy.
6. Transaction/log has not been credited to another order.
7. Payment sender and buyer-wallet relationship satisfies the approved policy.
8. Sale and all relevant caps remain valid; no overselling across concurrent orders.

Underpayment, overpayment, duplicate payment, late payment, chain reorganization, wrong asset, or wrong recipient must enter manual review or a documented refund path. Never automatically treat these as successful orders.

## 5. Bonus calculation

- Calculate only on the server using the immutable order configuration snapshot.
- Use integer base units and deterministic rounding rules.
- Enforce both the per-order bonus rule and global bonus reserve cap inside a transaction/atomic reservation.
- The order must record the purchased amount, bonus amount, and total separately.
- Bonus is conditional and must not be described as yield, interest, guaranteed profit, or guaranteed token-price support.
- Do not issue a bonus if it would exceed the approved reserve or if the order is not eligible.

## 6. Future API contract (not implemented)

- `POST /api/sale/orders/quote`: validate inputs and return a time-limited quote only.
- `POST /api/sale/orders`: create an order from an approved quote; idempotent.
- `GET /api/sale/orders/{order_id}`: return only the minimum buyer-visible order status.
- Internal chain-indexer worker: detect and independently verify transfers; not publicly callable.
- Internal delivery worker: prepare a delivery job only after confirmed payment and all policy checks.
- Admin-only refund review endpoints: require role-based access and dual approval.

No public endpoint may accept a user assertion that payment succeeded. Do not expose admin or signing operations to browser JavaScript.

## 7. Security and privacy requirements

- Never request, receive, store, log, or transmit seed phrases or private keys.
- Wallet connection, if later enabled, is address/signature-only and must use a clear domain-bound message; signatures must never authorize token spending unless separately and explicitly designed and reviewed.
- Separate payment verification from token signing.
- Use least-privilege service identities, role-based access, multi-person approval for treasury actions, rate limits, replay protection, CSRF protection where applicable, secure secrets management, monitoring, and tested backups.
- Do not store identity documents or sensitive personal information unless counsel confirms a lawful necessity and a compliant process exists.
- Retention, deletion, disclosure, and data-subject request procedures must be reviewed for applicable privacy law.
- All amounts use integer base units or exact decimal arithmetic, never binary floating point.
- Reconcile orders, payments, deliveries, and refunds daily; publish only privacy-safe aggregate transparency data.

## 8. Required tests before any activation

- Correct payment / wrong chain / wrong token / wrong recipient.
- Underpayment, overpayment, late payment, expired quote.
- Duplicate transaction and duplicate webhook/indexer event.
- Concurrent orders near purchased-token and bonus caps.
- Chain reorganization and insufficient confirmations.
- Failed delivery, retry, and idempotency.
- Refund approval and duplicate-refund prevention.
- Unauthorized admin access and signer isolation.
- Backup restore and full reconciliation.
- End-to-end test on testnet using non-production wallets and valueless test assets.

## 9. Explicitly out of scope

This specification does not implement a database, backend, payment processor, blockchain indexer, wallet connector, private-key signer, smart contract, refund executor, sale activation, or token transfer. It does not establish legal approval, audit completion, or a guaranteed sale date.

## 10. Release gates

A production implementation may begin only after:
- Written legal assessment of the proposed distribution and payment flow.
- Approved sale terms, disclosures, eligibility, refund and complaints process.
- Verified Mainnet token contract and independent security review.
- Verified receiving, treasury, liquidity, and delivery wallet controls.
- Backend threat model, privacy review, penetration/security testing, and operational runbook.
- End-to-end reconciliation and failure-path tests.
- Explicit owner approval for each activation step.
