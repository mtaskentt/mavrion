# MAVR sale database reference

This folder is a design artifact only. It is not connected to a running database,
does not create orders on the public website, and must not be used to accept funds.

## Data model

- `mavr_sale_campaigns`: campaign configuration and allocation counters.
- `mavr_sale_orders`: immutable order quote snapshot plus reservation/payment/delivery states.
- `mavr_sale_order_events`: append-only event history.

Token amounts are integer base units (18 decimals). USDT values are integer
micro-USDT (6 decimals). Never use floating-point values for token or payment
arithmetic.

## Required reservation transaction

A future PostgreSQL adapter must perform all of the following in one database
transaction:

1. Look up `idempotency_key`. If present, compare the complete immutable quote
   including wallet, campaign version, payment asset, amounts, creation time,
   and expiry. Return the existing order only when every field matches.
2. Lock the selected campaign row with `SELECT ... FOR UPDATE`.
3. Confirm the campaign is active and the requested sale and bonus quantities
   fit the remaining allocations.
4. Insert the order row.
5. Increment `sale_reserved_base_units` and `bonus_reserved_base_units`.
6. Append the `reservation.created` event.
7. Commit. Any failure must roll back all six writes/changes.

Expired or cancelled reservations must be released exactly once in a separate
transaction that locks the same campaign row and order row, verifies the
current reservation state, decrements reserved counters, changes the state,
and appends an event.

Payment confirmation and token delivery are deliberately outside this design.
Do not transition an order to paid or queue delivery based on a browser claim,
wallet screenshot, or unconfirmed transaction. Those require a separately
reviewed chain-verification service, confirmation policy, signer custody model,
and explicit activation approval.

## Operational requirements before production

- Use a managed PostgreSQL service with backups, point-in-time recovery, TLS,
  restricted network access, and separate least-privilege database roles.
- The application role must not update/delete audit events.
- Use migrations with review and rollback planning; do not apply this reference
  SQL to a production database.
- Add concurrency integration tests using multiple independent DB connections.
- Add retention, privacy, rate limiting, abuse monitoring, and incident response
  policies.
- Obtain Turkish legal review and independent security review before any public
  offer or payment collection.

## Reservation expiry and cancellation

`mavr_release_order(order_id, reason, now)` is a reference-only PostgreSQL
routine for releasing an unpaid reservation. It locks the campaign first and
the order second, matching the reservation routine's lock order.

- `expired` is accepted only after the stored expiry time.
- `cancelled` can be requested before expiry.
- Both paths require payment status `not_paid` and delivery status
  `not_queued`; an incoming but unconfirmed payment is deliberately protected.
- A repeated call for an already terminal reservation returns the existing
  order without decrementing inventory or appending another release event.
- Counter underflow or mismatched inventory is rejected; all updates and the
  audit event are part of the caller's transaction.

A production expiry worker still needs authenticated scheduling, bounded
batches, retry/backoff, monitoring, and a reviewed policy for chain-detected
payments. This routine does not inspect TRON or prove whether a payment arrived.
