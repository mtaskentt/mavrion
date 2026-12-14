-- PostgreSQL schema smoke tests. Runs inside a transaction and rolls back.
BEGIN;

INSERT INTO mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '00000000-0000-4000-8000-000000000001', 1, FALSE, 'tron-usdt-proposed',
  55000, 1000, 2200000000000000000000000000000000000000000,
  220000000000000000000000000000000000000000
);

INSERT INTO mavr_sale_orders (
  order_id, order_number, idempotency_key, campaign_id, campaign_version,
  buyer_wallet_address, payment_asset_id,
  sale_amount_base_units, bonus_amount_base_units, total_amount_base_units,
  payment_micro_usdt, created_at, expires_at
) VALUES (
  '00000000-0000-4000-8000-000000000002', 'MAVR-TEST-0001', 'mavr-test-idempotency-0001',
  '00000000-0000-4000-8000-000000000001', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  100000000000000000000, 10000000000000000000, 110000000000000000000,
  55000000, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

INSERT INTO mavr_sale_order_events (order_id, event_type, event_data)
VALUES (
  '00000000-0000-4000-8000-000000000002',
  'reservation.created',
  '{"payment_status":"not_paid","delivery_status":"not_queued"}'::jsonb
);

DO $$
BEGIN
  BEGIN
    INSERT INTO mavr_sale_orders (
      order_id, order_number, idempotency_key, campaign_id, campaign_version,
      buyer_wallet_address, payment_asset_id,
      sale_amount_base_units, bonus_amount_base_units, total_amount_base_units,
      payment_micro_usdt, created_at, expires_at
    ) VALUES (
      '00000000-0000-4000-8000-000000000003', 'MAVR-TEST-0002', 'mavr-test-idempotency-0001',
      '00000000-0000-4000-8000-000000000001', 1,
      'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
      100000000000000000000, 10000000000000000000, 110000000000000000000,
      55000000, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
    );
    RAISE EXCEPTION 'Expected duplicate idempotency key to be rejected';
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  BEGIN
    UPDATE mavr_sale_orders
      SET total_amount_base_units = 999
      WHERE order_id = '00000000-0000-4000-8000-000000000002';
    RAISE EXCEPTION 'Expected mismatched total amount to be rejected';
  EXCEPTION WHEN check_violation THEN
    NULL;
  END;
END $$;

ROLLBACK;
