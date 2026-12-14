#!/bin/sh
# Run by `omniwmctl watch windows-changed` (see ~/Library/LaunchAgents/com.juicygoose007.omniwm-keep-main-focus.plist).
# When the last window on the main monitor's workspace closes, macOS activates
# some other app and focus jumps to the second monitor. Pull it back to the main
# monitor. Only fires on that transition, so focusing the other monitor by hand
# while Main is empty still works.

CTL=/opt/homebrew/bin/omniwmctl
LAST="${TMPDIR:-/tmp}/omniwm-keep-main-focus.last"

# Let macOS finish moving focus before checking where it ended up.
sleep 0.3

ws=$("$CTL" query displays --main --format json | jq -r '.result.payload.displays[0].activeWorkspace.number // empty')
[ -n "$ws" ] || exit 0
total=$("$CTL" query workspaces --workspace "$ws" --fields window-counts --format tsv | tail -n 1 | sed -n 's/.*total=\([0-9]*\).*/\1/p')
[ -n "$total" ] || exit 0

prev=$(cat "$LAST" 2>/dev/null)
echo "$ws:$total" > "$LAST"

# Main workspace just went from having windows to empty (same workspace, not a switch).
case "$prev" in
  "$ws":0 | "") exit 0 ;;
  "$ws":*) ;;
  *) exit 0 ;;
esac
[ "$total" -eq 0 ] || exit 0

current=$("$CTL" query displays --main --fields is-current --format tsv | tail -n 1 | cut -f4)
[ "$current" = "yes" ] || "$CTL" command switch-workspace "$ws" >/dev/null
exit 0
