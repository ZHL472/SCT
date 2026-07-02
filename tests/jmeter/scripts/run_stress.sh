#!/usr/bin/env bash
set -euo pipefail
# stress test runner — wraps JMeter CLI with parameterised config
PLAN_DIR="$(cd "$(dirname "$0")/../plans" && pwd)"
RESULT_DIR="$(cd "$(dirname "$0")/../results" && pwd)"
THREADS=${1:-500}
DURATION=${2:-300}
RAMP=${3:-60}
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUT="$RESULT_DIR/stress_${THREADS}u_${TIMESTAMP}"

echo "[stress] threads=$THREADS duration=${DURATION}s ramp=${RAMP}s"
jmeter -n \
  -t "$PLAN_DIR/order_stress.jmx" \
  -Jthreads="$THREADS" \
  -Jduration="$DURATION" \
  -Jramp_period="$RAMP" \
  -l "${OUT}.jtl" \
  -e -o "${OUT}_report/"

echo "[stress] report -> ${OUT}_report/index.html"
