#!/usr/bin/env bash
# Starts the Connect IQ simulator headlessly and runs Run No Evil tests.
# Adapted from DuckSoft/setup-connectiq-actions (MIT): tests/run-simulator-tests.sh
set -euo pipefail

: "${CONNECT_IQ_HOME:?CONNECT_IQ_HOME must be set}"

if (( $# != 2 )); then
    echo "Usage: $0 app.prg device_id" >&2
    exit 2
fi

app="$1"
device="$2"

if [[ ! -f "$app" ]]; then
    echo "Compiled application not found: $app" >&2
    exit 1
fi

for cmd in timeout xvfb-run dbus-run-session tee grep; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Required command not found: $cmd" >&2
        exit 1
    fi
done

exec timeout --signal=TERM --kill-after=10s 180s \
    xvfb-run -a -s "-screen 0 1280x1024x24" dbus-run-session -- \
    bash -euo pipefail -c '
        log_dir="$(mktemp -d)"
        simulator_pid=""
        cleanup() {
            if [[ -n "$simulator_pid" ]]; then
                kill "$simulator_pid" 2>/dev/null || true
                wait "$simulator_pid" 2>/dev/null || true
            fi
            rm -rf "$log_dir"
        }
        trap cleanup EXIT
        trap "exit 143" TERM
        trap "exit 130" INT

        "$CONNECT_IQ_HOME/bin/simulator" >"$log_dir/simulator.log" 2>&1 &
        simulator_pid=$!

        ready=false
        for ((attempt = 0; attempt < 60; attempt++)); do
            if ! kill -0 "$simulator_pid" 2>/dev/null; then
                echo "Simulator exited before becoming ready" >&2
                cat "$log_dir/simulator.log" >&2 || true
                exit 1
            fi
            if (: > /dev/tcp/127.0.0.1/1234) 2>/dev/null; then
                ready=true
                break
            fi
            sleep 0.5
        done
        if [[ "$ready" != true ]]; then
            echo "Simulator did not become ready on 127.0.0.1:1234 within 30 seconds" >&2
            cat "$log_dir/simulator.log" >&2 || true
            exit 1
        fi

        # SDK 9.2.0 can exit nonzero after reporting a passing result.
        set +e
        "$CONNECT_IQ_HOME/bin/monkeydo" "$1" "$2" -t 2>&1 | tee "$log_dir/tests.log"
        pipeline_status=("${PIPESTATUS[@]}")
        set -e
        if (( pipeline_status[1] != 0 )); then
            echo "Failed to capture MonkeyDo output (tee exited ${pipeline_status[1]})" >&2
            exit "${pipeline_status[1]}"
        fi
        if grep -Eq "^PASSED \(passed=[1-9][0-9]*, failed=0, errors=0\)[[:space:]]*$" "$log_dir/tests.log"; then
            echo "Run No Evil tests passed"
        else
            echo "MonkeyDo did not report a passing test summary" >&2
            exit 1
        fi
    ' bash "$app" "$device"
