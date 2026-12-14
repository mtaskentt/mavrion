#!/usr/bin/env bash
set -euo pipefail

psql -h localhost -U postgres -d mavr_test -v ON_ERROR_STOP=1 -f db/reference/0003_mavr_concurrency_fixture.sql

set +e
psql -h localhost -U postgres -d mavr_test -v ON_ERROR_STOP=1 -f db/reference/0003_mavr_concurrency_a.sql >/tmp/mavr-concurrency-a.log 2>&1 &
pid_a=$!
psql -h localhost -U postgres -d mavr_test -v ON_ERROR_STOP=1 -f db/reference/0003_mavr_concurrency_b.sql >/tmp/mavr-concurrency-b.log 2>&1 &
pid_b=$!
wait "$pid_a"
status_a=$?
wait "$pid_b"
status_b=$?
set -e

if ! { { [ "$status_a" -eq 0 ] && [ "$status_b" -ne 0 ]; } || { [ "$status_a" -ne 0 ] && [ "$status_b" -eq 0 ]; }; }; then
  echo "Expected exactly one of two concurrent reservations to succeed."
  cat /tmp/mavr-concurrency-a.log
  cat /tmp/mavr-concurrency-b.log
  exit 1
fi

reserved=$(psql -h localhost -U postgres -d mavr_test -At -v ON_ERROR_STOP=1 -c "SELECT sale_reserved_base_units FROM mavr_sale_campaigns WHERE campaign_id = '00000000-0000-4000-8000-000000000021'")
orders=$(psql -h localhost -U postgres -d mavr_test -At -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM mavr_sale_orders WHERE campaign_id = '00000000-0000-4000-8000-000000000021'")
events=$(psql -h localhost -U postgres -d mavr_test -At -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM mavr_sale_order_events e JOIN mavr_sale_orders o USING (order_id) WHERE o.campaign_id = '00000000-0000-4000-8000-000000000021'")

[ "$reserved" = "70" ]
[ "$orders" = "1" ]
[ "$events" = "1" ]
echo "PASS: exactly one reservation won; reserved=70, orders=1, audit_events=1."
