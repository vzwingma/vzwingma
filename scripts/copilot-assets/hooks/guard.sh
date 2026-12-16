#!/usr/bin/env bash
# Garde-fou preToolUse (macOS / Linux) : refuse les commandes shell destructives listées dans guard-patterns.txt.
# Reçoit l'événement JSON sur stdin ; répond {"permissionDecision": "deny"|"ask", ...} ou rien (appel autorisé).
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
patterns="$dir/guard-patterns.txt"
raw="$(cat)"

cmd=""
if command -v jq >/dev/null 2>&1; then
  cmd="$(printf '%s' "$raw" | jq -r '.toolArgs | (if type == "string" then (try fromjson catch {}) else . end) | (.command? // empty)' 2>/dev/null)"
elif command -v python3 >/dev/null 2>&1; then
  cmd="$(printf '%s' "$raw" | python3 -c '
import json, sys
a = json.load(sys.stdin).get("toolArgs")
if isinstance(a, str):
    try: a = json.loads(a)
    except ValueError: a = {}
print(a.get("command", "") if isinstance(a, dict) else "")
' 2>/dev/null)"
fi
if [ -z "$cmd" ]; then # ni jq ni python3 (ou payload illisible) : analyse du texte brut, échappements JSON neutralisés
  cmd="${raw//\\n/ }"
  cmd="${cmd//\\r/ }"
  cmd="${cmd//\\t/ }"
fi
cmd="${cmd//[$'\r\n\t']/ }" # une seule ligne : un DELETE … suivi de WHERE à la ligne n'est pas refusé

json_reply() {
  local reason="${2//\\/\\\\}"
  reason="${reason//\"/\\\"}"
  printf '{"permissionDecision":"%s","permissionDecisionReason":"%s"}\n' "$1" "$reason"
}

if [ ! -r "$patterns" ]; then
  json_reply ask "Garde-fou indisponible (guard-patterns.txt introuvable) : confirmer la commande."
  exit 0
fi

count=0
while IFS= read -r pattern || [ -n "$pattern" ]; do
  pattern="${pattern%$'\r'}"
  case "$pattern" in '' | '#'*) continue ;; esac
  count=$((count + 1))
  if printf '%s\n' "$cmd" | grep -Eiq -- "$pattern"; then
    json_reply deny "Commande destructive refusee par le garde-fou (.github/hooks/guard-patterns.txt, motif : $pattern). Regle absolue : le developpeur l'execute lui-meme si elle est voulue."
    exit 0
  fi
done < "$patterns"
if [ "$count" -eq 0 ]; then
  json_reply ask "Garde-fou indisponible (guard-patterns.txt ne contient aucun motif) : confirmer la commande."
fi
exit 0
