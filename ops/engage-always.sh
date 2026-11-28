#!/usr/bin/env bash
# Private-bot policy: the agent replies to EVERY message in every WhatsApp chat
# (no @mention needed). Idempotent — safe to re-run; bootstrap calls it with
# `|| true` (no-op on a fresh box before any wirings exist, and ncl needs the
# running host). To exempt a chat later, put its wiring id in EXCEPTIONS.
set -euo pipefail
cd "$(dirname "$0")/.."

EXCEPTIONS=""   # space-separated wiring ids to leave untouched, e.g. "mga-123-abc"

wa_mgs=$(pnpm ncl messaging-groups list 2>/dev/null | awk '$2 == "whatsapp" {print $1}')
[ -n "$wa_mgs" ] || { echo "[engage-always] no whatsapp chats (or host down) — nothing to do"; exit 0; }

pnpm ncl wirings list 2>/dev/null | awk '$1 ~ /^mga-/ {print $1, $2, $4}' | while read -r id mg mode; do
  case " $EXCEPTIONS " in *" $id "*) echo "[engage-always] $id excepted — skipping"; continue ;; esac
  if echo "$wa_mgs" | grep -qx "$mg" && [ "$mode" != "pattern" ]; then
    echo "[engage-always] $id -> pattern ."
    pnpm ncl wirings update "$id" --engage-mode pattern --engage-pattern . >/dev/null
  fi
done
echo "[engage-always] done"
