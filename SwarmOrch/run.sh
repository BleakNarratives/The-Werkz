#!/bin/bash
# ============================================================================
# run.sh — the one-shot driver: probe -> orchestrate -> dispatch -> stitch.
#
# Run this when you want ONE full predictive cycle with a single command:
#     ./run.sh "your analytical question"
# (omit the question to use the orchestrator's default).
#
# For a REPEATING loop (background reaper), run from cron/timer instead:
#     */10 * * * *  $HOME/The-Werkz/SwarmOrch/run.sh
# The pipelined scripts are idempotent per-cycle, so repeated runs are safe.
# ============================================================================
set -u
SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
cd "$SWARM_ROOT" || exit 1

echo "== [0/4] prune stale runtime =="
bash prune.sh

echo "== [1/4] scout =="
bash scouts/scout_probe.shecho "== [2/4] orchestrate =="
bash orchestrator.sh "${1:-}"

echo "== [3/4] dispatch =="
bash agents/agent_processor.sh

echo "== [4/4] stitch =="
bash stitch_results.sh
echo "== [5/5] post-cycle prune =="
bash prune.sh
