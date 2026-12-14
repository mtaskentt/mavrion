-- Atomic reservation routine for PostgreSQL.
-- Reference-only. Review and test before any production use.
-- Caller must use a dedicated DB role and invoke this function inside a transaction.

CREATE OR REPLACE FUNCTION mavr_reserve_order(
  p_order_id UUID,
  p_order_number TEXT,
  p_idempotency_key TEXT,
  p_campaign_id UUID,
  p_campaign_version INTEGER,
  p_buyer_wallet_address TEXT,
  p_payment_asset_id TEXT,
  p_sale_amount_base_units NUMERIC,
  p_bonus_amount_base_units NUMERIC,
  p_payment_micro_usdt NUMERIC,
  p_created_at TIMESTAMPTZ,
  p_expires_at TIMESTAMPTZ
) RETURNS mavr_sale_orders
LANGUAGE plpgsql
AS $$
DECLARE
  v_campaign mavr_sale_campaigns%ROWTYPE;
  v_existing mavr_sale_orders%ROWTYPE;
  v_order mavr_sale_orders%ROWTYPE;
  v_total NUMERIC(78, 0);
BEGIN
  IF p_order_id IS NULL OR p_campaign_id IS NULL THEN
    RAISE EXCEPTION 'ORDER_OR_CAMPAIGN_ID_REQUIRED';
  END IF;
  IF p_order_number IS NULL OR length(p_order_number) NOT BETWEEN 6 AND 64 OR
     p_buyer_wallet_address IS NULL OR length(p_buyer_wallet_address) NOT BETWEEN 20 AND 128 OR
     p_payment_asset_id IS NULL OR length(p_payment_asset_id) NOT BETWEEN 3 AND 80 THEN
    RAISE EXCEPTION 'INVALID_ORDER_IDENTITY_FIELDS';
  END IF;
  IF p_idempotency_key IS NULL OR length(p_idempotency_key) NOT BETWEEN 8 AND 128 THEN
    RAISE EXCEPTION 'INVALID_IDEMPOTENCY_KEY';
  END IF;
  IF p_sale_amount_base_units IS NULL OR p_sale_amount_base_units <= 0 OR
     p_sale_amount_base_units <> trunc(p_sale_amount_base_units) OR
     p_bonus_amount_base_units IS NULL OR p_bonus_amount_base_units < 0 OR
     p_bonus_amount_base_units <> trunc(p_bonus_amount_base_units) OR
     p_payment_micro_usdt IS NULL OR p_payment_micro_usdt <= 0 OR
     p_payment_micro_usdt <> trunc(p_payment_micro_usdt) THEN
    RAISE EXCEPTION 'INVALID_ORDER_AMOUNTS';
  END IF;
  IF p_expires_at IS NULL OR p_created_at IS NULL OR p_expires_at <= p_created_at THEN
    RAISE EXCEPTION 'INVALID_ORDER_EXPIRY';
  END IF;

  v_total := p_sale_amount_base_units + p_bonus_amount_base_units;

  -- Fast idempotency lookup. It is checked again after locking the campaign,
  -- so concurrent identical requests serialize before attempting an insert.
  SELECT * INTO v_existing
    FROM mavr_sale_orders
    WHERE idempotency_key = p_idempotency_key;
  IF FOUND THEN
    IF v_existing.order_id = p_order_id
       AND v_existing.order_number = p_order_number
       AND v_existing.campaign_id = p_campaign_id
       AND v_existing.campaign_version = p_campaign_version
       AND v_existing.buyer_wallet_address = p_buyer_wallet_address
       AND v_existing.payment_asset_id = p_payment_asset_id
       AND v_existing.sale_amount_base_units = p_sale_amount_base_units
       AND v_existing.bonus_amount_base_units = p_bonus_amount_base_units
       AND v_existing.total_amount_base_units = v_total
       AND v_existing.payment_micro_usdt = p_payment_micro_usdt
       AND v_existing.created_at = p_created_at
       AND v_existing.expires_at = p_expires_at THEN
      RETURN v_existing;
    END IF;
    RAISE EXCEPTION 'IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_ORDER';
  END IF;

  SELECT * INTO v_campaign
    FROM mavr_sale_campaigns
    WHERE campaign_id = p_campaign_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'CAMPAIGN_NOT_FOUND';
  END IF;

  -- Recheck after acquiring the campaign lock to handle concurrent requests
  -- for the same campaign and idempotency key.
  SELECT * INTO v_existing
    FROM mavr_sale_orders
    WHERE idempotency_key = p_idempotency_key;
  IF FOUND THEN
    IF v_existing.order_id = p_order_id
       AND v_existing.order_number = p_order_number
       AND v_existing.campaign_id = p_campaign_id
       AND v_existing.campaign_version = p_campaign_version
       AND v_existing.buyer_wallet_address = p_buyer_wallet_address
       AND v_existing.payment_asset_id = p_payment_asset_id
       AND v_existing.sale_amount_base_units = p_sale_amount_base_units
       AND v_existing.bonus_amount_base_units = p_bonus_amount_base_units
       AND v_existing.total_amount_base_units = v_total
       AND v_existing.payment_micro_usdt = p_payment_micro_usdt
       AND v_existing.created_at = p_created_at
       AND v_existing.expires_at = p_expires_at THEN
      RETURN v_existing;
    END IF;
    RAISE EXCEPTION 'IDEMPOTENCY_KEY_REUSED_WITH_DIFFERENT_ORDER';
  END IF;

  IF v_campaign.is_active IS NOT TRUE THEN
    RAISE EXCEPTION 'CAMPAIGN_NOT_ACTIVE';
  END IF;
  IF v_campaign.campaign_version <> p_campaign_version THEN
    RAISE EXCEPTION 'CAMPAIGN_VERSION_MISMATCH';
  END IF;
  IF v_campaign.payment_asset_id <> p_payment_asset_id THEN
    RAISE EXCEPTION 'PAYMENT_ASSET_MISMATCH';
  END IF;
  IF p_sale_amount_base_units >
       v_campaign.sale_allocation_base_units -
       v_campaign.sale_reserved_base_units -
       v_campaign.sale_sold_base_units THEN
    RAISE EXCEPTION 'SALE_INVENTORY_EXCEEDED';
  END IF;
  IF p_bonus_amount_base_units >
       v_campaign.bonus_allocation_base_units -
       v_campaign.bonus_reserved_base_units -
       v_campaign.bonus_distributed_base_units THEN
    RAISE EXCEPTION 'BONUS_INVENTORY_EXCEEDED';
  END IF;

  INSERT INTO mavr_sale_orders (
    order_id, order_number, idempotency_key, campaign_id, campaign_version,
    buyer_wallet_address, payment_asset_id,
    sale_amount_base_units, bonus_amount_base_units, total_amount_base_units,
    payment_micro_usdt, reservation_status, payment_status, delivery_status,
    created_at, expires_at
  ) VALUES (
    p_order_id, p_order_number, p_idempotency_key, p_campaign_id, p_campaign_version,
    p_buyer_wallet_address, p_payment_asset_id,
    p_sale_amount_base_units, p_bonus_amount_base_units, v_total,
    p_payment_micro_usdt, 'reserved', 'not_paid', 'not_queued',
    p_created_at, p_expires_at
  ) RETURNING * INTO v_order;

  UPDATE mavr_sale_campaigns
    SET sale_reserved_base_units = sale_reserved_base_units + p_sale_amount_base_units,
        bonus_reserved_base_units = bonus_reserved_base_units + p_bonus_amount_base_units,
        updated_at = now()
    WHERE campaign_id = p_campaign_id;

  INSERT INTO mavr_sale_order_events (order_id, event_type, event_data)
  VALUES (
    p_order_id,
    'reservation.created',
    jsonb_build_object(
      'idempotency_key', p_idempotency_key,
      'campaign_version', p_campaign_version,
      'sale_amount_base_units', p_sale_amount_base_units::text,
      'bonus_amount_base_units', p_bonus_amount_base_units::text,
      'total_amount_base_units', v_total::text,
      'payment_status', 'not_paid'
    )
  );

  RETURN v_order;
END;
$$;
