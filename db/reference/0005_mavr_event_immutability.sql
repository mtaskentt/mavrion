-- Enforce append-only behavior for the MAVR order event ledger.
-- Reference-only; production roles must also be granted least privilege.

CREATE OR REPLACE FUNCTION mavr_reject_order_event_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'ORDER_EVENT_LOG_IS_APPEND_ONLY';
END;
$$;

DROP TRIGGER IF EXISTS mavr_order_events_no_update ON mavr_sale_order_events;
CREATE TRIGGER mavr_order_events_no_update
  BEFORE UPDATE ON mavr_sale_order_events
  FOR EACH ROW EXECUTE FUNCTION mavr_reject_order_event_mutation();

DROP TRIGGER IF EXISTS mavr_order_events_no_delete ON mavr_sale_order_events;
CREATE TRIGGER mavr_order_events_no_delete
  BEFORE DELETE ON mavr_sale_order_events
  FOR EACH ROW EXECUTE FUNCTION mavr_reject_order_event_mutation();
