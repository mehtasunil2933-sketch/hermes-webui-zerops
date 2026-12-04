
#!/usr/bin/env bash
set -Eeuo pipefail

export PATH="$HOME/.local/bin:$PATH"

: "${HERMES_HOME:=/mnt/vol/hermes}"
export HERMES_HOME

# Validate gateway authentication
if [ "${#API_SERVER_KEY:-}" -lt 16 ]; then
    echo "ERROR: API_SERVER_KEY must be set and at least 16 characters" >&2
    exit 1
fi

echo "Starting Hermes Gateway and Dashboard..."

# Start the gateway
hermes gateway run &
GATEWAY_PID=$!

# Start the native Hermes dashboard
hermes dashboard \
    --host 0.0.0.0 \
    --port 9119 \
    --no-open &
DASHBOARD_PID=$!

cleanup() {
    echo "Stopping Hermes processes..."

    kill "$GATEWAY_PID" "$DASHBOARD_PID" 2>/dev/null || true

    wait "$GATEWAY_PID" "$DASHBOARD_PID" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

echo "Gateway PID: $GATEWAY_PID"
echo "Dashboard PID: $DASHBOARD_PID"

# If either service exits, stop the other too.
wait -n "$GATEWAY_PID" "$DASHBOARD_PID"
EXIT_CODE=$?

exit "$EXIT_CODE"
