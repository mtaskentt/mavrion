# MAVR sale database schema — verification checklist

This folder contains a reference PostgreSQL schema only. It is not connected to a database and does not accept payments.

## Required invariants

1. Inventory reservations never exceed the sale or bonus pool.
2. Purchased and bonus token amounts are stored separately in integer base units (18 decimals); never use floating-point arithmetic.
3. Each client quote request uses an idempotency key. Repeating it returns the same order and cannot reserve inventory twice.
4. Each on-chain payment event is unique by (chain_id, tx_hash, log_index).
5. A payment is not verified from a browser response, screenshot, or submitted hash alone.
6. A verified payment must match the configured chain, payment token contract, receiving wallet, expected amount, order expiry and finality policy.
7. A delivery is unique per order. A retry must not create a second delivery.
8. The bonus is calculated from the immutable quote configuration and reserved atomically with the purchased amount.
9. Expiring/cancelling an order releases its sale and bonus reservations exactly once.
10. Audit events are append-only for application roles; corrections are new events, not edits to history.

## Minimum test matrix

| Scenario | Expected result |
|---|---|
| Two simultaneous orders compete for the final inventory | Only the transaction that can reserve within the locked inventory row succeeds |
| Same quote request retried with same idempotency key | Same order returned; no second reservation |
| Same key reused with different request body | Reject as idempotency conflict |
| Payment on wrong chain or wrong token contract | Reject; order remains unpaid/manual review |
| Payment sent to a different receiving wallet | Reject |
| Payment amount below quote | Mark underpaid; no delivery |
| Payment amount above quote | Manual review; no automatic extra tokens |
| Same transaction/log submitted twice | Unique constraint prevents duplicate payment |
| Block reorganizes before finality | Mark reorged/unverified; no delivery |
| Bonus inventory exhausted | Quote rejected; never silently reduce or over-allocate bonus |
| Order expires | Release both reservations once; late payment goes to manual review |
| Delivery worker retries after timeout | One delivery record and one approved on-chain transfer only |
| Audit record update/delete attempted by app role | Database permission denied |

## Next implementation gates

- Decide and document the exact payment asset and chain.
- Review token-unit and payment-unit conversion with independent tests.
- Implement reservation as a database transaction using row locks.
- Implement a trusted chain indexer and finality/reorg handling.
- Add role separation, append-only audit permissions, backups and monitoring.
- Conduct code review and security testing before any production deployment.

No payment endpoint, wallet connection, signer, live token transfer, or production database is included here.
