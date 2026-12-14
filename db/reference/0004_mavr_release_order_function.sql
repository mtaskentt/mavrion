-- Atomic release of an unpaid reservation.
-- Reference-only. The caller must use a dedicated least-privilege DB role.
-- Lock order is campaign then order, matching mavr_reserve_order.

CREATE OR REPLACE FUNCTION mavr_release_order(
  p_order_id UUID,
  p_release_reason TEXT,
  p_now TIMESTAMPTZ DEFAULT clock_timestamp()
) RETURNS mavr_sale_orders
LANGUAGE plpgsql
AS $$
DECLARE
  v_campaign_id UUID;
  v_campaign mavr_sale_campaigns%ROWTYPE;
  v_order mavr_sale_orders%ROWTYPE;
  v_new_status TEXT;
BEGIN
  IF p_order_id IS NULL THEN
    RAISE EXCEPTION 'ORDER_ID_REQUIRED';
  END IF;
  IF p_release_reason IS NULL OR p_release_reason NOT IN ('expired', 'cancelled') THEN
    RAISE EXCEPTION 'INVALID_RELEASE_REASON';
  END IF;
  IF p_now IS NULL THEN
    RAISE EXCEPTION 'RELEASE_TIME_REQUIRED';
  END IF;

  -- Read the campaign key first, then acquire locks in the same order
  -- as the reservation routine to avoid lock-order deadlocks.
  SELECT campaign_id INTO v_campaign_id
    FROM mavr_sale_orders
    WHERE order_id = p_order_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'ORDER_NOT_FOUND';
  END IF;

  SELECT * INTO v_campaign
    FROM mavr_sale_campaigns
    WHERE campaign_id = v_campaign_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'CAMPAIGN_NOT_FOUND';
  END IF;

  SELECT * INTO v_order
    FROM mavr_sale_orders
    WHERE order_id = p_order_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'ORDER_NOT_FOUND';
  END IF;

  -- A retry after a previous release is harmless: never decrement twice.
  IF v_order.reservation_status <> 'reserved' THEN
    RETURN v_order;
  END IF;

  IF p_release_reason = 'expired' AND v_order.expires_at > p_now THEN
    RAISE EXCEPTION 'RESERVATION_NOT_EXPIRED';
  END IF;

  -- Do not release funds that may have arrived or a delivery that has begun.
  IF v_order.payment_status <> 'not_paid' THEN
    RAISE EXCEPTION 'PAYMENT_STATE_NOT_RELEASABLE';
  END IF;
  IF v_order.delivery_status <> 'not_queued' THEN
    RAISE EXCEPTION 'DELIVERY_STATE_NOT_RELEASABLE';
  END IF;

  IF v_campaign.sale_reserved_base_units < v_order.sale_amount_base_units OR
     v_campaign.bonus_reserved_base_units < v_order.bonus_amount_base_units THEN
    RAISE EXCEPTION 'RESERVATION_COUNTER_INCONSISTENCY';
  END IF;

  v_new_status := p_release_reason;

  UPDATE mavr_sale_campaigns
    SET sale_reserved_base_units = sale_reserved_base_units - v_order.sale_amount_base_units,
        bonus_reserved_base_units = bonus_reserved_base_units - v_order.bonus_amount_base_units,
        updated_at = p_now
    WHERE campaign_id = v_campaign_id;

  UPDATE mavr_sale_orders
    SET reservation_status = v_new_status,
        updated_at = p_now
    WHERE order_id = p_order_id
    RETURNING * INTO v_order;

  INSERT INTO mavr_sale_order_events (order_id, event_type, event_data, occurred_at)
  VALUES (
    p_order_id,
    'reservation.' || v_new_status,
    jsonb_build_object(
      'reason', p_release_reason,
      'sale_amount_base_units', v_order.sale_amount_base_units::text,
      'bonus_amount_base_units', v_order.bonus_amount_base_units::text,
      'released_at', p_now
    ),
    p_now
  );

  RETURN v_order;
END;
$$;
