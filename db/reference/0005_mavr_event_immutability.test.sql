-- Verify that the order event ledger rejects mutation.
BEGIN;

INSERT INTO mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '00000000-0000-4000-8000-000000000041', 1, FALSE, 'tron-usdt-proposed',
  55000, 0, 1000, 0
);

INSERT INTO mavr_sale_orders (
  order_id, order_number, idempotency_key, campaign_id, campaign_version,
  buyer_wallet_address, payment_asset_id,
  sale_amount_base_units, bonus_amount_base_units, total_amount_base_units,
  payment_micro_usdt, reservation_status, payment_status, delivery_status,
  created_at, expires_at
) VALUES (
  '00000000-0000-4000-8000-000000000042',
  'MAVR-EVENT-IMMUTABLE', 'mavr-event-immutable-key-01',
  '00000000-0000-4000-8000-000000000041', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  10, 0, 10, 550000, 'reserved', 'not_paid', 'not_queued',
  '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

INSERT INTO mavr_sale_order_events (order_id, event_type, event_data)
VALUES (
  '00000000-0000-4000-8000-000000000042',
  'reservation.created', '{"source":"immutability-test"}'::jsonb
);

DO $$
DECLARE
  v_count INTEGER;
BEGIN
  BEGIN
    UPDATE mavr_sale_order_events
      SET event_data = '{"tampered":true}'::jsonb
      WHERE order_id = '00000000-0000-4000-8000-000000000042';
    RAISE EXCEPTION 'Expected event update to be rejected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'ORDER_EVENT_LOG_IS_APPEND_ONLY' THEN RAISE; END IF;
  END;

  BEGIN
    DELETE FROM mavr_sale_order_events
      WHERE order_id = '00000000-0000-4000-8000-000000000042';
    RAISE EXCEPTION 'Expected event delete to be rejected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'ORDER_EVENT_LOG_IS_APPEND_ONLY' THEN RAISE; END IF;
  END;

  SELECT count(*) INTO v_count
    FROM mavr_sale_order_events
    WHERE order_id = '00000000-0000-4000-8000-000000000042';
  IF v_count <> 1 THEN
    RAISE EXCEPTION 'Append-only event record was not preserved';
  END IF;
END $$;

ROLLBACK;
