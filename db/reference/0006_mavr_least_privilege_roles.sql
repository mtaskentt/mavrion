-- Reference-only least-privilege role setup for the MAVR sale schema.
-- Apply only in an isolated test database after migrations 0001, 0002, 0004, 0005.
-- Never place passwords or production credentials in this file.
-- The runtime group is NOLOGIN; a separately provisioned login may be granted
-- membership by an operator after reviewing the production hosting environment.

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'mavr_schema_owner') THEN
    CREATE ROLE mavr_schema_owner NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'mavr_app_runtime') THEN
    CREATE ROLE mavr_app_runtime NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
  END IF;
END
$$;

-- SECURITY DEFINER is safe only when untrusted users cannot create objects in
-- the function search_path. This reference schema currently uses public.
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT CREATE ON SCHEMA public TO mavr_schema_owner;
GRANT USAGE ON SCHEMA public TO mavr_app_runtime;

-- Remove ambient/default access before granting the narrow runtime interface.
REVOKE ALL ON TABLE
  public.mavr_sale_campaigns,
  public.mavr_sale_orders,
  public.mavr_sale_order_events
FROM PUBLIC, mavr_app_runtime;
REVOKE ALL ON SEQUENCE public.mavr_sale_order_events_event_id_seq
FROM PUBLIC, mavr_app_runtime;

-- Dedicated non-login owner; never use a superuser as SECURITY DEFINER owner.
ALTER TABLE public.mavr_sale_campaigns OWNER TO mavr_schema_owner;
ALTER TABLE public.mavr_sale_orders OWNER TO mavr_schema_owner;
ALTER TABLE public.mavr_sale_order_events OWNER TO mavr_schema_owner;
ALTER SEQUENCE public.mavr_sale_order_events_event_id_seq OWNER TO mavr_schema_owner;

ALTER FUNCTION public.mavr_reserve_order(
  uuid, text, text, uuid, integer, text, text, numeric, numeric, numeric, timestamptz, timestamptz
) OWNER TO mavr_schema_owner;
ALTER FUNCTION public.mavr_release_order(uuid, text, timestamptz) OWNER TO mavr_schema_owner;
ALTER FUNCTION public.mavr_reject_order_event_mutation() OWNER TO mavr_schema_owner;

-- Ownership transfers require temporary CREATE on the containing schema.
REVOKE CREATE ON SCHEMA public FROM mavr_schema_owner;

-- Fixed search_path plus no CREATE on public prevents object-shadowing attacks.
ALTER FUNCTION public.mavr_reserve_order(
  uuid, text, text, uuid, integer, text, text, numeric, numeric, numeric, timestamptz, timestamptz
) SECURITY DEFINER
  SET search_path = pg_catalog, public, pg_temp;
ALTER FUNCTION public.mavr_release_order(uuid, text, timestamptz) SECURITY DEFINER
  SET search_path = pg_catalog, public, pg_temp;

-- PostgreSQL grants EXECUTE to PUBLIC by default: explicitly remove it.
REVOKE ALL ON FUNCTION public.mavr_reserve_order(
  uuid, text, text, uuid, integer, text, text, numeric, numeric, numeric, timestamptz, timestamptz
) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.mavr_release_order(uuid, text, timestamptz) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.mavr_reject_order_event_mutation() FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.mavr_reserve_order(
  uuid, text, text, uuid, integer, text, text, numeric, numeric, numeric, timestamptz, timestamptz
) TO mavr_app_runtime;
GRANT EXECUTE ON FUNCTION public.mavr_release_order(uuid, text, timestamptz)
  TO mavr_app_runtime;

COMMENT ON ROLE mavr_schema_owner IS
  'Non-login owner of MAVR reference sale objects and SECURITY DEFINER routines.';
COMMENT ON ROLE mavr_app_runtime IS
  'Non-login runtime group; may execute reservation/release routines but cannot directly mutate sale tables or audit events.';
