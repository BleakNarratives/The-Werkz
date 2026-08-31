#!/bin/bash
# ============================================================================
# scout_probe.sh — the "sensor" half of the swarm.
#
# WHY THIS EXISTS:
#   Predictive analytical assessments need BASELINE telemetry to spot anomalies.
#   Non-anomalous load looks identical to a pre-crash moment unless you have
#   history. This scout grabs a point-in-time snapshot of the box and drops it
#   as JSON into the swarm's scout inbox. The orchestrator later reads the
#   newest snapshot and builds provider prompts around it.
#
# DESIGN NOTES (so future-you doesn't curse past-you):
#   - Crostini-safe: reads /proc + /sys + builtins. No jq required (keeps the
#     dependency surface to zero; pure bash + awk).
#   - Every scout run is a NEW file with a timestamp in the name. Never append
#     to one file — the orchestrator picks the newest via `ls -t`. Appending
#     would let a stale reader race a writer.
#   - Rattles a signal file only AFTER the JSON is fully written (write the
#     data, THEN flip the flag) so a reader can never observe a half-written
#     snapshot.
# ============================================================================
set -u

SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
SCOUT_DIR="$SWARM_ROOT/scouts"
STATE_DIR="$SWARM_ROOT/state"
mkdir -p "$SCOUT_DIR" "$STATE_DIR"

TS="$(date +%Y%m%d_%H%M%S)"
OUTFILE="$SCOUT_DIR/raw_data_${TS}.json"

# --- gather metrics ----------------------------------------------------------
# /proc/loadavg: col1 = 1-minute load average.
CPU_LOAD="$(awk '{print $1}' /proc/loadavg 2>/dev/null || echo 0)"
# free -m Mem: col4 = available memory in MB.
MEM_AVAIL="$(free -m 2>/dev/null | awk '/Mem:/ {print $7}')"
MEM_AVAIL="${MEM_AVAIL:-0}"
# Uptime in seconds.
UPTIME="$(awk '{print int($1)}' /proc/uptime 2>/dev/null || echo 0)"
# Swap currently used (KB) — pressure signal.
SWAP_USED_KB="$(awk '/SwapTotal:/{t=$2}/SwapFree:/{f=$2}END{print int(t-f)*1024}' /proc/meminfo 2>/dev/null || echo 0)"
# Process count.
PROCS="$(ps -e --no-headers 2>/dev/null | wc -l)"
PROCS="${PROCS:-0}"

# --- write snapshot -----------------------------------------------------------
# Manual JSON (no jq): every metric is an integer or simple decimal.
cat > "$OUTFILE" <<EOF
{
  "timestamp": "$TS",
  "device": "chromebook_crostini",
  "cpu_load_1min": $CPU_LOAD,
  "mem_avail_mb": $MEM_AVAIL,
  "uptime_s": $UPTIME,
  "swap_used_kb": $SWAP_USED_KB,
  "process_count": $PROCS,
  "scout_version": "2.0"
}
EOF

# Write the data FIRST, then signal — atomicity discipline.
echo "SCOUT_DONE" > "$STATE_DIR/scout_signal.txt"

echo "[scout] probe written to $OUTFILE"
echo "        cpu=$CPU_LOAD swing  mem=${MEM_AVAIL}MB free  swap=${SWAP_USED_KB}KB used  procs=$PROCS"