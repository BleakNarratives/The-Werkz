#!/bin/bash
# ============================================================================
# stitch_results.sh — merges the three providers' per-cycle results into one
# FINAL predictive assessment.
#
# WHY A DEDICATED STITCHER:
#   Aggregation is a SEPARATE responsibility from dispatch. Centralizing the
#   report build keeps the router lean and makes the final artifact
#   deterministic (same inputs -> same report shape). Each provider's output
#   is a raw JSON line; this reads the cycle id, pulls each providers' result,
#   and renders a flat plaintext report you can actually cat and read.
#
# DESIGN:
#   - Reads LAST_CYCLE from master_state.env (set by orchestrator.sh).
#   - Tolerates missing results: a provider that errored shows a visible
#     [MISSING] row rather than silently disappearing.
# ============================================================================
set -u

SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
OUT_DIR="$SWARM_ROOT/outbox"
STATE_DIR="$SWARM_ROOT/state"

CYCLE="$(grep '^LAST_CYCLE=' "$STATE_DIR/master_state.env" 2>/dev/null | cut -d= -f2- || true)"
[ -n "$CYCLE" ] || { echo "No cycle found — run orchestrator.sh first."; exit 1; }

REPORT="$OUT_DIR/FINAL_REPORT_${CYCLE}.txt"
{
  echo "=========================================================="
  echo " PREDICTIVE ANALYTICAL ASSESSMENT — cycle $CYCLE"
  echo "=========================================================="

  for provider in groq gemini kimi; do
    f="$OUT_DIR/${provider}_result_${CYCLE}.json"
    echo ""
    echo "--- [${provider}] -------------------------------------------------"
    if [ -f "$f" ]; then
      # Valid JSON that carries an "error" -> report it, else print content.
      if python3 -c "import json,sys;d=json.load(open('$f'));sys.exit(1 if d.get('error') is None else 0)" 2>/dev/null; then
        python3 -c "import json;d=json.load(open('$f'));print('ERROR:',d.get('error','unknown'))" 2>/dev/null \
          || echo "ERROR: unreadable result"
      else
        # Not an error record: print raw content (result body may be text or JSON).
        python3 -c "import json;print(json.load(open('$f')).get('content',''))" 2>/dev/null \
          || cat "$f"
      fi
    else
      echo "[MISSING] — provider produced no result for this cycle."
    fi
  done

  echo ""
  echo "=========================================================="
  echo " assessment complete. run:  cat $REPORT"
  echo "=========================================================="
} > "$REPORT"

echo "wrote $REPORT"
cat "$REPORT"