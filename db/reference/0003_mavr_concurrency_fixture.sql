-- Concurrency fixture; run after schema and reservation function have been installed.
INSERT INTO mavr_sale_campaigns (
  campaign_id, campaign_version, is_active, payment_asset_id,
  price_micro_usdt_per_mavr, bonus_bps,
  sale_allocation_base_units, bonus_allocation_base_units
) VALUES (
  '00000000-0000-4000-8000-000000000021', 1, TRUE, 'tron-usdt-proposed',
  55000, 0, 100, 0
);
