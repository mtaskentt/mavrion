-- MAVRION sale database schema draft
-- PostgreSQL reference migration only. NOT deployed; no live payments or token transfers.
-- Review with backend/security counsel before production use.

BEGIN;

CREATE TABLE sale_config (
  id SMALLINT PRIMARY KEY CHECK (id = 1),
  version INTEGER NOT NULL CHECK (version > 0),
  enabled BOOLEAN NOT NULL DEFAULT FALSE,
  chain_id BIGINT NOT NULL,
  payment_asset_address TEXT NOT NULL,
  payment_asset_decimals SMALLINT NOT NULL CHECK (payment_asset_decimals BETWEEN 0 AND 18),
  receiving_wallet TEXT NOT NULL,
  token_contract_address TEXT,
  token_decimals SMALLINT NOT NULL DEFAULT 18 CHECK (token_decimals = 18),
  price_usdt_micros_per_mavr NUMERIC(30,0) NOT NULL CHECK (price_usdt_micros_per_mavr > 0),
  bonus_bps INTEGER NOT NULL DEFAULT 1000 CHECK (bonus_bps BETWEEN 0 AND 10000),
  sale_token_cap NUMERIC(78,0) NOT NULL CHECK (sale_token_cap >= 0),
  bonus_token_cap NUMERIC(78,0) NOT NULL CHECK (bonus_token_cap >= 0),
  quote_ttl_seconds INTEGER NOT NULL DEFAULT 900 CHECK (quote_ttl_seconds BETWEEN 60 AND 86400),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE token_inventory (
  id SMALLINT PRIMARY KEY CHECK (id = 1),
  sale_total_units NUMERIC(78,0) NOT NULL CHECK (sale_total_units >= 0),
  sale_reserved_units NUMERIC(78,0) NOT NULL DEFAULT 0 CHECK (sale_reserved_units >= 0),
  bonus_total_units NUMERIC(78,0) NOT NULL CHECK (bonus_total_units >= 0),
  bonus_reserved_units NUMERIC(78,0) NOT NULL DEFAULT 0 CHECK (bonus_reserved_units >= 0),
  CHECK (sale_reserved_units <= sale_total_units),
  CHECK (bonus_reserved_units <= bonus_total_units)
);

CREATE TABLE orders (
  id UUID PRIMARY KEY,
  order_number TEXT NOT NULL UNIQUE,
  idempotency_key TEXT NOT NULL UNIQUE,
  config_version INTEGER NOT NULL,
  buyer_wallet TEXT NOT NULL,
  chain_id BIGINT NOT NULL,
  payment_asset_address TEXT NOT NULL,
  expected_payment_units NUMERIC(78,0) NOT NULL CHECK (expected_payment_units > 0),
  purchased_token_units NUMERIC(78,0) NOT NULL CHECK (purchased_token_units > 0),
  bonus_token_units NUMERIC(78,0) NOT NULL DEFAULT 0 CHECK (bonus_token_units >= 0),
  status TEXT NOT NULL CHECK (status IN (
    'quoted','awaiting_payment','payment_detected','confirmed',
    'delivery_pending','delivered','expired','underpaid','overpaid',
    'refund_pending','refunded','cancelled','manual_review'
  )),
  expires_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX orders_wallet_created_idx ON orders (buyer_wallet, created_at DESC);
CREATE INDEX orders_status_expiry_idx ON orders (status, expires_at);

CREATE TABLE payments (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id),
  chain_id BIGINT NOT NULL,
  tx_hash TEXT NOT NULL,
  log_index INTEGER NOT NULL DEFAULT 0 CHECK (log_index >= 0),
  sender_wallet TEXT NOT NULL,
  recipient_wallet TEXT NOT NULL,
  asset_address TEXT NOT NULL,
  amount_units NUMERIC(78,0) NOT NULL CHECK (amount_units > 0),
  block_number BIGINT,
  confirmations INTEGER NOT NULL DEFAULT 0 CHECK (confirmations >= 0),
  verification_status TEXT NOT NULL CHECK (verification_status IN (
    'unverified','verified','rejected','reorged','manual_review'
  )),
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (chain_id, tx_hash, log_index)
);

CREATE INDEX payments_order_idx ON payments(order_id);

CREATE TABLE deliveries (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL UNIQUE REFERENCES orders(id),
  recipient_wallet TEXT NOT NULL,
  purchased_units NUMERIC(78,0) NOT NULL CHECK (purchased_units > 0),
  bonus_units NUMERIC(78,0) NOT NULL DEFAULT 0 CHECK (bonus_units >= 0),
  tx_hash TEXT UNIQUE,
  status TEXT NOT NULL CHECK (status IN ('queued','approved','submitted','confirmed','failed','cancelled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  confirmed_at TIMESTAMPTZ
);

CREATE TABLE refunds (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id),
  amount_units NUMERIC(78,0) NOT NULL CHECK (amount_units > 0),
  destination_wallet TEXT NOT NULL,
  tx_hash TEXT UNIQUE,
  status TEXT NOT NULL CHECK (status IN ('requested','approved','submitted','confirmed','rejected')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ
);

CREATE TABLE audit_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  actor_type TEXT NOT NULL CHECK (actor_type IN ('system','operator','indexer','signer')),
  actor_id TEXT NOT NULL,
  event_type TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  request_id TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX audit_entity_idx ON audit_events(entity_type, entity_id, created_at);
CREATE INDEX audit_created_idx ON audit_events(created_at);

-- Production permissions must deny UPDATE/DELETE on audit_events to application roles.
-- Order/payment/delivery state transitions must be performed by trusted server workers only.
-- Reserve changes must occur in one DB transaction with SELECT ... FOR UPDATE on token_inventory.
-- Never trust browser callbacks, screenshots, or user-submitted transaction hashes as payment proof.
-- A chain indexer must independently verify network, token contract, destination, amount, log index,
-- canonical block/finality and configured confirmation threshold before marking a payment verified.
-- Expired orders must release reservations exactly once; implement with transactional worker + row locks.
-- No private keys, seed phrases, signer secrets, or custody credentials belong in this database.

COMMIT;
