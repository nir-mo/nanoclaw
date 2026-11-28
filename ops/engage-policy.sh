#!/usr/bin/env bash
# WhatsApp GROUP engagement policy, keyed by the group's name:
#   name contains "bot" (any case) or "בוט"  ->  always-reply (engage pattern ".")
#   anything else                            ->  lurk (mention + accumulate context)
# DMs are untouched — mention mode always engages in DMs anyway.
#
# Rename the group on the phone to flip its policy: the host syncs group
# subjects into messaging_groups.name (onMetadata), and the nightly cron
# re-runs this. Idempotent; needs the running host (ncl socket) — bootstrap
# calls it with `|| true`. EXCEPTIONS lists wiring ids to leave alone.
set -euo pipefail
cd "$(dirname "$0")/.."

EXCEPTIONS=""   # space-separated wiring ids, e.g. "mga-123-abc"

ncl() { timeout 60 pnpm ncl "$@" 2>/dev/null; }

ncl wirings list | awk '$1 ~ /^mga-/ {print $1, $2, $4}' | while read -r id mg mode; do
  case " $EXCEPTIONS " in *" $id "*) echo "[engage-policy] $id excepted"; continue ;; esac

  json=$(ncl messaging-groups get "$mg" | sed -n '/^{/,$p')
  [ -n "$json" ] || continue
  line=$(printf '%s' "$json" | python3 -c '
import json, sys
d = json.load(sys.stdin)
print(d.get("channel_type",""), d.get("is_group",0), d.get("name") or "")')
  ctype=${line%% *}; rest=${line#* }; isgroup=${rest%% *}; name=${rest#* }
  [ "$ctype" = "whatsapp" ] && [ "$isgroup" = "1" ] || continue

  want=mention
  lower=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')
  case "$lower" in *bot*) want=pattern ;; esac
  case "$name" in *בוט*) want=pattern ;; esac

  if [ "$want" = "pattern" ] && [ "$mode" != "pattern" ]; then
    echo "[engage-policy] $id ($name) -> always-reply"
    ncl wirings update "$id" --engage-mode pattern --engage-pattern . >/dev/null
  elif [ "$want" = "mention" ] && [ "$mode" != "mention" ]; then
    echo "[engage-policy] $id ($name) -> lurk (mention + accumulate)"
    ncl wirings update "$id" --engage-mode mention --ignored-message-policy accumulate >/dev/null
  fi
done
echo "[engage-policy] done"
