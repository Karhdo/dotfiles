#!/bin/sh
# Claude Code hook (Notification, Stop): notify through herdr when a Claude in another pane needs you.
[ "${HERDR_ENV:-}" = "1" ] && [ -n "${HERDR_PANE_ID:-}" ] || exit 0

input=$(cat)
event=$(printf '%s' "$input" | jq -r '.hook_event_name // empty')
kind=$(printf '%s' "$input" | jq -r '.notification_type // empty')
message=$(printf '%s' "$input" | jq -r '.message // empty')

agent=$(herdr agent get "$HERDR_PANE_ID" 2>/dev/null) || exit 0
[ "$(printf '%s' "$agent" | jq -r '.result.agent.focused')" = "true" ] && exit 0

repo=$(basename "$(printf '%s' "$agent" | jq -r '.result.agent.cwd')")

case "$event:$kind" in
  Notification:permission_prompt) title="🔐 $repo"; sound=request ;;
  Notification:elicitation_dialog) title="❓ $repo"; sound=request ;;
  Notification:idle_prompt) exit 0 ;;
  Notification:*) title="🔔 $repo"; sound=request ;;
  Stop:*) title="✅ $repo"; message="Done"; sound=done ;;
  *) exit 0 ;;
esac

herdr notification show "$title" --body "$message" --sound "$sound" >/dev/null 2>&1
exit 0
