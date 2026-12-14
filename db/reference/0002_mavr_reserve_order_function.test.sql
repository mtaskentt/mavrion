-- Atomic reservation function tests. Roll back all fixture data.
BEGIN;

INSERT INTO mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '00000000-0000-4000-8000-000000000011', 1, TRUE, 'tron-usdt-proposed',
  55000, 1000, 1000, 100
);

SELECT * FROM mavr_reserve_order(
  '00000000-0000-4000-8000-000000000012',
  'MAVR-FN-TEST-0001', 'mavr-function-idempotency-0001',
  '00000000-0000-4000-8000-000000000011', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  100, 10, 55, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

-- Identical retry returns the existing reservation and does not reserve twice.
SELECT * FROM mavr_reserve_order(
  '00000000-0000-4000-8000-000000000012',
  'MAVR-FN-TEST-0001', 'mavr-function-idempotency-0001',
  '00000000-0000-4000-8000-000000000011', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  100, 10, 55, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

DO $$
DECLARE
  v_sale NUMERIC;
  v_bonus NUMERIC;
  v_events INTEGER;
BEGIN
  SELECT sale_reserved_base_units, bonus_reserved_base_units
    INTO v_sale, v_bonus
    FROM mavr_sale_campaigns
    WHERE campaign_id = '00000000-0000-4000-8000-000000000011';
  IF v_sale <> 100 OR v_bonus <> 10 THEN
    RAISE EXCEPTION 'Idempotent retry changed reserved inventory';
  END IF;

  SELECT count(*) INTO v_events
    FROM mavr_sale_order_events
    WHERE order_id = '00000000-0000-4000-8000-000000000012';
  IF v_events <> 1 THEN
    RAISE EXCEPTION 'Expected exactly one reservation audit event';
  END IF;

  BEGIN
    PERFORM mavr_reserve_order(
      '00000000-0000-4000-8000-000000000013',
      'MAVR-FN-TEST-0002', 'mavr-function-idempotency-0001',
      '00000000-0000-4000-8000-000000000011', 1,
      'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
      100, 10, 55, '2026-12-14T12:00:00Z', '2026-12-14T12:30:00Z'
    );
    RAISE EXCEPTION 'Expected changed expiry with same key to be rejected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_ORDER' THEN
      RAISE;
    END IF;
  END;

  BEGIN
    PERFORM mavr_reserve_order(
      '00000000-0000-4000-8000-000000000014',
      'MAVR-FN-TEST-0003', 'mavr-function-idempotency-0002',
      '00000000-0000-4000-8000-000000000011', 1,
      'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
      901, 0, 496, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
    );
    RAISE EXCEPTION 'Expected oversell attempt to be rejected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'SALE_INVENTORY_EXCEEDED' THEN
      RAISE;
    END IF;
  END;
END $$;

ROLLBACK;
