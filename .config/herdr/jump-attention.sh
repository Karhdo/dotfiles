#!/bin/sh
# Focus the Claude that needs you: blocked first, then done, skipping the focused pane.
target=$(herdr agent list | jq -r '
  [.result.agents[] | select(.focused | not)] as $a
  | ([$a[] | select(.agent_status == "blocked")] + [$a[] | select(.agent_status == "done")])
  | first | .pane_id // empty')

[ -n "$target" ] && herdr agent focus "$target" >/dev/null
