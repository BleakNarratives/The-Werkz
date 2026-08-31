#!/bin/bash
# ============================================================================
# orchestrator.sh — the QB. Turns "one analytical question" into three
# provider-specific prompts and drops them into per-agent inboxes.
#
# WHY PROMPT-SPLIT:
#   Different providers are strong at different registers:
#     - Groq  -> fast latency-sensitive reasoning (tactical / "what now?")
#     - Gemini-> strategic + broad-context synthesis (the long view / risk framework)
#     - Kimi  -> deep reasoning / code-family analysis (via OpenRouter K3)
#   Splitting means each agent works ONE angle with a tight, focused prompt
#   instead of one monster prompt that any single model half-answers.
#
# WHY FILE-BASED, NOT SOCKETS:
#   Zero network coupling, zero shared-memory races. Orchestrator writes a
#   prompt file -> router sends it onward. Works across machines by syncing
#   the SwarmOrch dir (rsync / shared drive). A file handoff is a durable
#   message: if the router dies, the prompt is still in the inbox when it
#   comes back. Sockets lose their state on crash.
#
# CONTRACT:
#   in:  $1 = free-text analytical question (or reads default)
#        latest scouts/raw_data_*.json snapshot
#   out: agents/{groq,gemini,kimi}/input_<cycle>.txt  + master_state.env bump
# ============================================================================
set -u

SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
STATE_DIR="$SWARM_ROOT/state"
mkdir -p "$SWARM_ROOT/agents/groq" "$SWARM_ROOT/agents/gemini" "$SWARM_ROOT/agents/kimi" "$STATE_DIR"

# --- the question -------------------------------------------------------------
QUESTION="${1:-Predict the most likely near-term instability on this device based on current load, and give concrete preventive steps.}"
# sanitize to a filename-safe slug for the cycle id
SLUG="$(echo "$QUESTION" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9 ]//g' | tr ' ' '_' | cut -c1-30)"
SLUG="${SLUG:-gen}"
CYCLE="$(date +%Y%m%d_%H%M%S)_${SLUG}"

# --- latest scout snapshot (if any) -------------------------------------------
LATEST_SCOUT="$(ls -t "$SWARM_ROOT"/scouts/raw_data_*.json 2>/dev/null | head -n1)"
CONTEXT="No scout data yet — run scouts/scout_probe.sh first. Analyze from general principles."
if [ -n "$LATEST_SCOUT" ]; then
  CPU="$(grep -o '"cpu_load_1min": [0-9.]*' "$LATEST_SCOUT" | awk '{print $2}')"
  MEM="$(grep -o '"mem_avail_mb": [0-9]*' "$LATEST_SCOUT" | awk '{print $2}')"
  SWAP="$(grep -o '"swap_used_kb": [0-9]*' "$LATEST_SCOUT" | awk '{print $2}')"
  PROCS="$(grep -o '"process_count": [0-9]*' "$LATEST_SCOUT" | awk '{print $2}')"
  CONTEXT="Live telemetry — cpu_load=${CPU}, mem_avail=${MEM}MB, swap_used=${SWAP}KB, procs=${PROCS}."
fi

# --- three specialized prompts -------------------------------------------------
# Groq / tactic: short answer, decide NOW.
cat > "$SWARM_ROOT/agents/groq/input_${CYCLE}.txt" <<EOF
[ROLE] On-device tactical analyst (fast path).
[CONTEXT] $CONTEXT
[QUESTION] $QUESTION
[DELIVER] In under 180 words: the single most damaging risk right now and the ONE preventive action with the highest payoff. Be concrete, give an actionable command or setting.
EOF

# Gemini / strategy: deny-risk matrix, broad synthesis.
cat > "$SWARM_ROOT/agents/gemini/input_${CYCLE}.txt" <<EOF
[ROLE] Strategic systems analyst (broad-context synthesis).
[CONTEXT] $CONTEXT
[QUESTION] $QUESTION
[DELIVER] In under 250 words: enumerate 3 distinct failure modes with likelihood (Lo/Med/Hi), then order them by combined impact*likelihood. End with a 1-sentence mitigation for the top item.
EOF

# Kimi (OpenRouter K3) / deep reasoning: mechanism-level trace.
cat > "$SWARM_ROOT/agents/kimi/input_${CYCLE}.txt" <<EOF
[ROLE] Deep-reasoning mechanism auditor.
[CONTEXT] $CONTEXT
[QUESTION] $QUESTION
[DELIVER] In under 200 words: give the underlying causal mechanism (chain from root cause to symptom), identify the critical threshold/trigger, and state what a monitoring harness should watch to catch it 10 minutes before impact.
EOF

# --- bump cycle state, announce --------------------------------------------------
echo "LAST_CYCLE=$CYCLE" > "$STATE_DIR/master_state.env"
echo "LAST_QUESTION=$QUESTION" >> "$STATE_DIR/master_state.env"

echo "[orchestrator] cycle=$CYCLE"
echo "  agents/groq   -> $SWARM_ROOT/agents/groq/input_${CYCLE}.txt"
echo "  agents/gemini -> $SWARM_ROOT/agents/gemini/input_${CYCLE}.txt"
echo "  agents/kimi   -> $SWARM_ROOT/agents/kimi/input_${CYCLE}.txt"
echo "  context: $CONTEXT"
echo "run ./agents/agent_processor.sh to dispatch them."