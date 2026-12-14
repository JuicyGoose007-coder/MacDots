#!/bin/bash
# Hyprland-style dwindle tiling for AeroSpace.
#
# Started by after-startup-command in aerospace.toml; exits when AeroSpace quits.
# Whenever a tiled window gains focus it is pre-split along its longer side
# (wider than tall -> side by side, taller than wide -> stacked), so the next
# window that opens takes the right/bottom half of the focused window.
#
# Requires enable-normalization-flatten-containers = false (`split` is a no-op
# otherwise). Closing windows can leave single-window containers behind; they
# are harmless, and alt-shift-; then r flattens the workspace.

AEROSPACE=/opt/homebrew/bin/aerospace
PIDFILE="${TMPDIR:-/tmp}/aerospace-dwindle.pid"

# One instance only: config reloads re-run after-startup-command.
if [[ -f $PIDFILE ]] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  pkill -P "$(cat "$PIDFILE")" 2>/dev/null
  kill "$(cat "$PIDFILE")" 2>/dev/null
fi
echo $$ > "$PIDFILE"

window_size() { # <window-id> -> "width height"
  osascript -l JavaScript -e "ObjC.import('CoreGraphics');
    const info = ObjC.castRefToObject(
      \$.CGWindowListCopyWindowInfo(\$.kCGWindowListOptionIncludingWindow, $1)).js;
    const b = info[0].js.kCGWindowBounds.js; b.Width.js + ' ' + b.Height.js" 2>/dev/null
}

"$AEROSPACE" subscribe focus-changed | while read -r event; do
  id=$(sed -n 's/.*"windowId":\([0-9]*\).*/\1/p' <<<"$event")
  [[ -n $id ]] || continue
  # Only tiles: leave floating windows and accordion containers alone.
  layout=$("$AEROSPACE" list-windows --focused --format '%{window-id} %{window-layout}' 2>/dev/null)
  [[ $layout == "$id "*_tiles ]] || continue
  read -r w h < <(window_size "$id")
  [[ -n $w && -n $h ]] || continue
  if (( w >= h )); then dir=horizontal; else dir=vertical; fi
  "$AEROSPACE" split --window-id "$id" "$dir" >/dev/null 2>&1
done
