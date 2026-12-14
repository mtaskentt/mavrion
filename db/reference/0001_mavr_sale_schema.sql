-- MAVR sale database reference schema.
-- NOT a production migration. Do not apply to a live database or enable sales
-- until legal, security, payment, custody, and operational reviews are complete.
-- PostgreSQL 16+. All token quantities are integer base units (18 decimals).
-- USDT payment amounts are integer micro-USDT (6 decimals).

CREATE TABLE mavr_sale_campaigns (
  campaign_id UUID PRIMARY KEY,
  campaign_version INTEGER NOT NULL CHECK (campaign_version > 0),
  is_active BOOLEAN NOT NULL DEFAULT FALSE,
  payment_asset_id TEXT NOT NULL CHECK (length(payment_asset_id) BETWEEN 3 AND 80),
  price_micro_usdt_per_mavr BIGINT NOT NULL CHECK (price_micro_usdt_per_mavr > 0),
  bonus_bps INTEGER NOT NULL DEFAULT 0 CHECK (bonus_bps BETWEEN 0 AND 10000),
  sale_allocation_base_units NUMERIC(78, 0) NOT NULL CHECK (sale_allocation_base_units > 0),
  sale_reserved_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (sale_reserved_base_units >= 0),
  sale_sold_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (sale_sold_base_units >= 0),
  bonus_allocation_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (bonus_allocation_base_units >= 0),
  bonus_reserved_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (bonus_reserved_base_units >= 0),
  bonus_distributed_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (bonus_distributed_base_units >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (campaign_id, campaign_version),
  CHECK (sale_reserved_base_units + sale_sold_base_units <= sale_allocation_base_units),
  CHECK (bonus_reserved_base_units + bonus_distributed_base_units <= bonus_allocation_base_units)
);

CREATE TABLE mavr_sale_orders (
  order_id UUID PRIMARY KEY,
  order_number TEXT NOT NULL UNIQUE,
  idempotency_key TEXT NOT NULL UNIQUE CHECK (length(idempotency_key) BETWEEN 8 AND 128),
  campaign_id UUID NOT NULL REFERENCES mavr_sale_campaigns(campaign_id),
  campaign_version INTEGER NOT NULL CHECK (campaign_version > 0),
  buyer_wallet_address TEXT NOT NULL CHECK (length(buyer_wallet_address) BETWEEN 20 AND 128),
  payment_asset_id TEXT NOT NULL CHECK (length(payment_asset_id) BETWEEN 3 AND 80),
  sale_amount_base_units NUMERIC(78, 0) NOT NULL CHECK (sale_amount_base_units > 0),
  bonus_amount_base_units NUMERIC(78, 0) NOT NULL DEFAULT 0 CHECK (bonus_amount_base_units >= 0),
  total_amount_base_units NUMERIC(78, 0) NOT NULL CHECK (total_amount_base_units > 0),
  payment_micro_usdt NUMERIC(78, 0) NOT NULL CHECK (payment_micro_usdt > 0),
  reservation_status TEXT NOT NULL DEFAULT 'reserved'
    CHECK (reservation_status IN ('reserved', 'released', 'consumed', 'expired', 'cancelled')),
  payment_status TEXT NOT NULL DEFAULT 'not_paid'
    CHECK (payment_status IN ('not_paid', 'detected_unconfirmed', 'confirmed', 'rejected', 'refunded')),
  delivery_status TEXT NOT NULL DEFAULT 'not_queued'
    CHECK (delivery_status IN ('not_queued', 'queued', 'sent', 'confirmed', 'failed')),
  created_at TIMESTAMPTZ NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (total_amount_base_units = sale_amount_base_units + bonus_amount_base_units),
  CHECK (expires_at > created_at)
);

CREATE INDEX mavr_sale_orders_campaign_status_idx
  ON mavr_sale_orders (campaign_id, reservation_status, expires_at);
CREATE INDEX mavr_sale_orders_payment_status_idx
  ON mavr_sale_orders (payment_status, created_at);

CREATE TABLE mavr_sale_order_events (
  event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES mavr_sale_orders(order_id),
  event_type TEXT NOT NULL CHECK (length(event_type) BETWEEN 3 AND 80),
  event_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX mavr_sale_order_events_order_idx
  ON mavr_sale_order_events (order_id, occurred_at, event_id);

COMMENT ON TABLE mavr_sale_campaigns IS
  'Reference campaign allocation counters; update under SELECT FOR UPDATE in one transaction.';
COMMENT ON TABLE mavr_sale_orders IS
  'Reference order ledger. Wallet address is user-supplied and not proof of ownership.';
COMMENT ON TABLE mavr_sale_order_events IS
  'Append-only by application policy; production DB role must not UPDATE or DELETE events.';

-- The combined sale + bonus distribution cannot exceed the planned 12.5M MAVR cap.
ALTER TABLE mavr_sale_campaigns
  ADD CONSTRAINT mavr_campaign_combined_distribution_cap
  CHECK (
    sale_allocation_base_units + bonus_allocation_base_units
    <= 12500000000000000000000000
  );
