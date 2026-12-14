-- Atomic release tests. All fixture records are rolled back.
BEGIN;

INSERT INTO mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '00000000-0000-4000-8000-000000000031', 1, TRUE, 'tron-usdt-proposed',
  55000, 1000, 1000, 100
);

SELECT * FROM mavr_reserve_order(
  '00000000-0000-4000-8000-000000000032',
  'MAVR-REL-EXPIRED', 'mavr-release-expired-key-01',
  '00000000-0000-4000-8000-000000000031', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  100, 10, 5500000, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

SELECT * FROM mavr_reserve_order(
  '00000000-0000-4000-8000-000000000033',
  'MAVR-REL-CANCEL', 'mavr-release-cancel-key-01',
  '00000000-0000-4000-8000-000000000031', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  50, 5, 2750000, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

SELECT * FROM mavr_reserve_order(
  '00000000-0000-4000-8000-000000000034',
  'MAVR-REL-PENDING', 'mavr-release-pending-key-01',
  '00000000-0000-4000-8000-000000000031', 1,
  'TAbcdefghijklmnopqrstuvwxyz123456', 'tron-usdt-proposed',
  25, 2, 1375000, '2026-12-14T12:00:00Z', '2026-12-14T12:15:00Z'
);

UPDATE mavr_sale_orders
  SET payment_status = 'detected_unconfirmed'
  WHERE order_id = '00000000-0000-4000-8000-000000000034';

DO $$
DECLARE
  v_sale NUMERIC;
  v_bonus NUMERIC;
  v_events INTEGER;
  v_status TEXT;
BEGIN
  -- Expiry cannot be forced before its deadline.
  BEGIN
    PERFORM mavr_release_order(
      '00000000-0000-4000-8000-000000000033',
      'expired', '2026-12-14T12:10:00Z'
    );
    RAISE EXCEPTION 'Expected early expiry to be rejected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'RESERVATION_NOT_EXPIRED' THEN RAISE; END IF;
  END;

  -- An unconfirmed incoming payment must not have its inventory released.
  BEGIN
    PERFORM mavr_release_order(
      '00000000-0000-4000-8000-000000000034',
      'cancelled', '2026-12-14T12:20:00Z'
    );
    RAISE EXCEPTION 'Expected payment-pending reservation to be protected';
  EXCEPTION WHEN SQLSTATE 'P0001' THEN
    IF SQLERRM <> 'PAYMENT_STATE_NOT_RELEASABLE' THEN RAISE; END IF;
  END;

  -- Expire order A twice: the second call must be a no-op.
  PERFORM mavr_release_order(
    '00000000-0000-4000-8000-000000000032',
    'expired', '2026-12-14T12:16:00Z'
  );
  PERFORM mavr_release_order(
    '00000000-0000-4000-8000-000000000032',
    'expired', '2026-12-14T12:17:00Z'
  );

  -- Cancel order B twice: counters must only be decremented once.
  PERFORM mavr_release_order(
    '00000000-0000-4000-8000-000000000033',
    'cancelled', '2026-12-14T12:11:00Z'
  );
  PERFORM mavr_release_order(
    '00000000-0000-4000-8000-000000000033',
    'cancelled', '2026-12-14T12:12:00Z'
  );

  SELECT sale_reserved_base_units, bonus_reserved_base_units
    INTO v_sale, v_bonus
    FROM mavr_sale_campaigns
    WHERE campaign_id = '00000000-0000-4000-8000-000000000031';
  IF v_sale <> 25 OR v_bonus <> 2 THEN
    RAISE EXCEPTION 'Release retry decremented counters incorrectly: sale %, bonus %', v_sale, v_bonus;
  END IF;

  SELECT reservation_status INTO v_status
    FROM mavr_sale_orders
    WHERE order_id = '00000000-0000-4000-8000-000000000032';
  IF v_status <> 'expired' THEN RAISE EXCEPTION 'Expired order state mismatch'; END IF;

  SELECT reservation_status INTO v_status
    FROM mavr_sale_orders
    WHERE order_id = '00000000-0000-4000-8000-000000000033';
  IF v_status <> 'cancelled' THEN RAISE EXCEPTION 'Cancelled order state mismatch'; END IF;

  SELECT reservation_status INTO v_status
    FROM mavr_sale_orders
    WHERE order_id = '00000000-0000-4000-8000-000000000034';
  IF v_status <> 'reserved' THEN RAISE EXCEPTION 'Payment-pending order was released'; END IF;

  SELECT count(*) INTO v_events
    FROM mavr_sale_order_events
    WHERE event_type IN ('reservation.expired', 'reservation.cancelled');
  IF v_events <> 2 THEN
    RAISE EXCEPTION 'Expected exactly two release audit events, found %', v_events;
  END IF;
END $$;

ROLLBACK;
