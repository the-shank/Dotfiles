#!/usr/bin/env bash
set -euo pipefail

# Move the focused window to a new workspace inserted directly below the current
# workspace. Moves with --focus false first so niri does not animate a jump down
# to the trailing empty workspace and back up.

win_json="$(niri msg --json focused-window)"
if [[ -z "$win_json" || "$win_json" == "null" ]]; then
  exit 0
fi

read -r win_id orig_ws_id < <(jq -r '[.id, .workspace_id] | @tsv' <<<"$win_json")

orig_win_count="$(niri msg --json windows | jq --argjson wid "$orig_ws_id" '[.[] | select(.workspace_id == $wid)] | length')"
if (( orig_win_count <= 1 )); then
  exit 0
fi

orig_idx="$(niri msg --json workspaces | jq -r --argjson wid "$orig_ws_id" '.[] | select(.id == $wid) | .idx')"
target_idx="$((orig_idx + 1))"

# 255 is the maximum u8 index niri accepts; out-of-range indices clamp to the
# trailing empty workspace.
niri msg action move-window-to-workspace --focus false 255

new_ws_id="$(niri msg --json windows | jq -r --argjson id "$win_id" '.[] | select(.id == $id) | .workspace_id')"
new_idx="$(niri msg --json workspaces | jq -r --argjson wid "$new_ws_id" '.[] | select(.id == $wid) | .idx')"

if (( new_idx != target_idx )); then
  niri msg action move-workspace-to-index --reference "$new_idx" "$target_idx"
fi
niri msg action focus-workspace "$target_idx"
