#!/bin/bash
# ============================================================================
# agent_processor.sh — dispatches the orchestrator's inbox prompts to their
# correct provider, authenticating through the CONCIERGE VAULT.
#
# WHY THE VAULT (and NOT raw shell vars / a hardcoded .env):
#   The old habit — `export GEMINI_API_KEY=...` in the terminal or pasting
#   keys into a .env — leaks secrets into transcripts and chat logs. The
#   canonical load path is `~/bin/vault-env`, which sources ~/.concierge/
#   vault.json (or The-Werkz/.env.vault fallback) and exports keys into the
#   CURRENT shell only. Therefore the FIRST thing this router does is source
#   vault-env. Keys live for the life of this process and vaporize when it
#   exits. No key value ever touches a prompt file or a log.
#
# PROVIDER ROUTING:
#   groq   -> Groq REST (fast, tactical)          model: gpt-oss-120b (fast tier)
#   gemini -> Google Gemini REST (strategic)      model: gemini-2.0-flash
#   kimi   -> Kimi K3 via OpenRouter REST (deep)  model: moonshotai/kimi-k3-free
#   Each falls back to a clear error in the outbox if its key is absent — so a
#   missing key is VISIBLE, never silently skipped.
#
# CONTRACT:
#   in:  agents/*/input_<cycle>.txt produced by orchestrator.sh
#   out: outbox/<provider>_result_<cycle>.json  (one per cycle)
# ============================================================================
set -u

SWARM_ROOT="${SWARM_ROOT:-$HOME/The-Werkz/SwarmOrch}"
OUT_DIR="$SWARM_ROOT/outbox"
mkdir -p "$OUT_DIR"

# --- 1. load keys from the vault into THIS shell only -------------------------
if [ -f "$HOME/bin/vault-env" ]; then
  # shellcheck disable=SC1091
  . "$HOME/bin/vault-env" 2>/dev/null
else
  echo "[router] WARN: ~/bin/vault-env not found; relying on ambient env." >&2
fi

# --- 2. dispatch every inbox prompt --------------------------------------------
dispatch() {
  local provider="$1"
  local in_dir="$SWARM_ROOT/agents/$provider"
  local newest input cycle
  newest="$(ls -t "$in_dir"/input_*.txt 2>/dev/null | head -n1)"
  [ -n "$newest" ] || return 0                      # nothing queued
  [ -f "$(cat "$newest")" ] 2>/dev/null             # (no-op safety)
  input="$newest"
  cycle="$(basename "$input" | sed 's/^input_//; s/\.txt$//')"
  local prompt_text
  prompt_text="$(cat "$input")"

  echo "[router] $provider: dispatching cycle $cycle"
  case "$provider" in
    groq)
      if [ -n "${GROQ_API_KEY:-}" ]; then
        _groq_call "$prompt_text" > "$OUT_DIR/groq_result_${cycle}.json" \
          || _err "$provider" "$cycle" "Groq call failed (is the vault unlocked?)"
      else
        _err "$provider" "$cycle" "no GROQ_API_KEY in vault"
      fi
      ;;
    gemini)
      if [ -n "${GEMINI_API_KEY:-}" ]; then
        _gemini_call "$prompt_text" > "$OUT_DIR/gemini_result_${cycle}.json" \
          || _err "$provider" "$cycle" "Gemini call failed (is the vault unlocked?)"
      else
        _err "$provider" "$cycle" "no GEMINI_API_KEY in vault"
      fi
      ;;
    kimi)
      if [ -n "${OPENROUTER_API_KEY:-}" ]; then
        _kimi_call "$prompt_text" > "$OUT_DIR/kimi_result_${cycle}.json" \
          || _err "$provider" "$cycle" "OpenRouter K3 call failed (is the vault unlocked?)"
      else
        _err "$provider" "$cycle" "no OPENROUTER_API_KEY in vault"
      fi
      ;;
  esac

  # mark dispatched by moving prompt to a .sent file (idempotence)
  mv "$input" "${input%.txt}.sent" 2>/dev/null || rm -f "$input"
}

_err() { # provider cycle message —— write a visible failure into the outbox
  local provider="$1" cycle="$2" msg="$3"
  printf '{"provider":"%s","cycle":"%s","error":%s}\n' \
    "$provider" "$cycle" "$(printf '%s' "$msg" | python3 -c 'import sys,json;print(json.dumps(sys.stdin.read().rstrip()))')" \
    > "$OUT_DIR/${provider}_result_${cycle}.json"
  echo "[router] $provider: ERROR — $msg" >&2
}

# --- provider callers (real REST, keys in env) ----------------------------------
_groq_call() { # sends prompt to Groq; prints raw choices[0].message.content
  local prompt="$1"
  curl -sf -m 90 "https://api.groq.com/openai/v1/chat/completions" \
    -H "Authorization: Bearer $GROQ_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$(python3 -c '
import json,sys
sys.stdout.write(json.dumps({  "model":"openai/gpt-oss-120b","temperature":0.3,
 "messages":[{"role":"user","content":sys.stdin.read()}]}))' <<<"$prompt")" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d["choices"][0]["message"]["content"])'
}

_gemini_call() { # sends prompt to Google Gemini; prints candidates[0].content.parts joined
  local prompt="$1"
  curl -sf -m 90 \
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=${GEMINI_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "$(python3 -c '
import json,sys
sys.stdout.write(json.dumps({"contents":[{"parts":[{"text":sys.stdin.read()}]}]}))' <<<"$prompt")" \
  | python3 -c '
import sys,json
d=json.load(sys.stdin)
c=d.get("candidates") or [{}]
print((c[0].get("content") or {}).get("parts") or [""])'
}

_kimi_call() { # sends prompt to Kimi K3 via OpenRouter; prints choices[0].message.content
  local prompt="$1"
  curl -sf -m 90 "https://openrouter.ai/api/v1/chat/completions" \
    -H "Authorization: Bearer $OPENROUTER_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$(python3 -c '
import json,sys
sys.stdout.write(json.dumps({
 "model":"moonshotai/kimi-k3","max_tokens":120,"temperature":0.3,
 "messages":[{"role":"user","content":sys.stdin.read()}]}))' <<<"$prompt")" \
  | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d["choices"][0]["message"]["content"])'
}

# --- 3. run all three ----------------------------------------------------------
dispatch groq
dispatch gemini
dispatch kimi
echo "[router] dispatch complete. outputs in $OUT_DIR"