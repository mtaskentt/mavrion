-- Runtime role security test. Run after 0001, 0002, 0004, 0005, and 0006.
-- Uses a transaction and rolls back all fixtures.
BEGIN;

INSERT INTO public.mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '60000000-0000-0000-0000-000000000001', 1, TRUE, 'USDT_TRC20',
  55000, 1000, 1000000000000000000000, 100000000000000000000
);

SET ROLE mavr_app_runtime;

DO $$
BEGIN
  BEGIN
    UPDATE public.mavr_sale_campaigns
      SET is_active = FALSE
      WHERE campaign_id = '60000000-0000-0000-0000-000000000001';
    RAISE EXCEPTION 'RUNTIME_DIRECT_CAMPAIGN_UPDATE_WAS_ALLOWED';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    INSERT INTO public.mavr_sale_order_events (order_id, event_type)
    VALUES ('60000000-0000-0000-0000-000000000002', 'forbidden.write');
    RAISE EXCEPTION 'RUNTIME_DIRECT_EVENT_INSERT_WAS_ALLOWED';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

  BEGIN
    DELETE FROM public.mavr_sale_order_events;
    RAISE EXCEPTION 'RUNTIME_EVENT_DELETE_WAS_ALLOWED';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;
END
$$;

SELECT (public.mavr_reserve_order(
  '60000000-0000-0000-0000-000000000002',
  'MAVR-ROLE-TEST-01',
  'mavr-role-test-key-0001',
  '60000000-0000-0000-0000-000000000001',
  1,
  'TTestWalletAddress123456789',
  'USDT_TRC20',
  1000000000000000000,
  100000000000000000,
  60500,
  '2026-12-14 12:00:00+00',
  '2026-12-14 12:15:00+00'
)).order_number;

RESET ROLE;

DO $$
DECLARE
  v_reserved NUMERIC(78,0);
  v_events INTEGER;
BEGIN
  SELECT sale_reserved_base_units INTO v_reserved
    FROM public.mavr_sale_campaigns
    WHERE campaign_id = '60000000-0000-0000-0000-000000000001';
  SELECT count(*) INTO v_events
    FROM public.mavr_sale_order_events
    WHERE order_id = '60000000-0000-0000-0000-000000000002';
  IF v_reserved <> 1000000000000000000 OR v_events <> 1 THEN
    RAISE EXCEPTION 'RUNTIME_FUNCTION_DID_NOT_RESERVE_ATOMICALLY';
  END IF;
END
$$;

ROLLBACK;
