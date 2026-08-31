#!/bin/bash
# ============================================================================
# prune.sh — keep SwarmOrch's runtime output from piling up.
#
# WHY PRUNE AT ALL:
#   The timer fires every 15 min -> ~96 cycles/day -> ~480 runtime files/day
#   (scout snapshots, result JSONs, .sent prompts, FINAL_REPORTs). They're tiny
#   (a few KB) but accumulate into thousands of files in a couple weeks, which
#   (a) bloats the disk, (b) hardens `ls`/`find` in the dir, and (c) risks a
#   giant accidental `git add` someday. The runtime output is VOLATILE — git
#   ignores it by design — so pruning it loses nothing that's versioned.
#
# RETENTION POLICY (tunable):
#   RAW_DAYS   = keep raw per-cycle artifacts (scout data, provider result
#                JSONs, dispatched .sent prompts) this many days. These are
#                throwaway — each is regenerated next cycle.
#   REPORT_DAYS= keep FINAL_REPORT_*.txt summaries this many days. These are
#                the assembled deliverable, worth keeping a little longer; a
#                rolling 30-day history is the default (tunable).
#   Anything older than its window is deleted. Files newer are left untouched.
#
# SAFETY:
#   - Only operates inside $SWARM_ROOT's known runtime dirs (never touches
#     source scripts, .gitignore, or systemd/).
#   - Idempotent + re-entrant: safe to run every cycle and from cron.
#   - Prints a one-line summary so the caller (run.sh) can log it.
# ============================================================================
set -u

SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
RAW_DAYS="${RAW_DAYS:-3}"
REPORT_DAYS="${REPORT_DAYS:-30}"

# --- cutoffs in seconds for find -mtime ------------------------------
# find -mtime uses full days (rounds down); +N-1 gives "at least N days old".
RAW_CUT=$((RAW_DAYS - 1))
REP_CUT=$((REPORT_DAYS - 1))
[ "$RAW_CUT" -lt 0 ] && RAW_CUT=0
[ "$REP_CUT" -lt 0 ] && REP_CUT=0

count=0
prune() { # dir  find-args…
  local dir="$1"; shift
  [ -d "$dir" ] || return 0
  while IFS= read -r -d '' f; do
    rm -f -- "$f" && count=$((count + 1))
  done < <(find "$dir" -maxdepth 1 -type f -mtime "+$1" -name "$2" -print0)
  return 0
}

# raw per-cycle artifacts (3 days)
prune "$SWARM_ROOT/scouts"  "$RAW_CUT"  'raw_data_*.json'
prune "$SWARM_ROOT/outbox"  "$RAW_CUT"  'groq_result_*.json'
prune "$SWARM_ROOT/outbox"  "$RAW_CUT"  'gemini_result_*.json'
prune "$SWARM_ROOT/outbox"  "$RAW_CUT"  'kimi_result_*.json'
prune "$SWARM_ROOT/agents/groq"  "$RAW_CUT"  'input_*.sent'
prune "$SWARM_ROOT/agents/gemini" "$RAW_CUT" 'input_*.sent'
prune "$SWARM_ROOT/agents/kimi"  "$RAW_CUT"  'input_*.sent'

# assembled reports (longer window)
prune "$SWARM_ROOT/outbox"  "$REP_CUT"  'FINAL_REPORT_*.txt'

[ "$count" -gt 0 ] && echo "[prune] removed $count stale runtime file(s) (raw>${RAW_DAYS}d, reports>${REPORT_DAYS}d)"
exit 0