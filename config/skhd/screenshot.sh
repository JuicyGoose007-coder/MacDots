#!/bin/sh
# Save to ~/Pictures/Screenshots and copy the image to the clipboard.
# With no arguments, capture the WM's (OmniWM or AeroSpace) focused monitor. --focused-window
# captures its focused window; other arguments go directly to screencapture.
set -eu

omniwmctl=/opt/homebrew/bin/omniwmctl
aerospace=/opt/homebrew/bin/aerospace
case "${1-}" in
  "")
    if pgrep -xq AeroSpace; then
      # AeroSpace gives the NSScreen index; turn it into a CGDirectDisplayID.
      screen=$("$aerospace" list-monitors --focused --format '%{monitor-appkit-nsscreen-screens-id}')
      display_id=$(/usr/bin/osascript -l JavaScript -e "
        ObjC.import('AppKit');
        \$.NSScreen.screens.js[$screen - 1].deviceDescription.objectForKey('NSScreenNumber').js;
      ")
    else
      display_id=$("$omniwmctl" query focused-monitor --format json |
        /usr/bin/jq -er '.result.payload.display.id | capture("^display:(?<id>[0-9]+)$").id')
    fi
    # CoreGraphics gives screencapture coordinates, including negative origins.
    # OmniWM's display IDs are CGDirectDisplayIDs, not screencapture -D indices.
    rect=$(/usr/bin/osascript -l JavaScript -e "
      ObjC.import('CoreGraphics');
      var r = \$.CGDisplayBounds($display_id);
      if (r.size.width <= 0 || r.size.height <= 0) throw Error('Display unavailable');
      [r.origin.x, r.origin.y, r.size.width, r.size.height].join(',');
    ")
    set -- -R "$rect"
    ;;
  --focused-window)
    if pgrep -xq AeroSpace; then
      window_id=$("$aerospace" list-windows --focused --format '%{window-id}')
    else
      window_id=$("$omniwmctl" query windows --focused --fields window-id --format json |
        /usr/bin/jq -er '.result.payload.windows[0].windowId | select(type == "number" and . > 0)')
    fi
    shift
    set -- -l "$window_id" "$@"
    ;;
esac

dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
# A unique name prevents a cancelled capture from copying an earlier screenshot.
file=$(mktemp "$dir/shot-$(date +%Y%m%d-%H%M%S).XXXXXX")
trap 'rm -f "$file"' EXIT
screencapture "$@" "$file"
[ -s "$file" ] || exit 0
saved_file="$file.png"
mv "$file" "$saved_file"
/usr/bin/osascript -e "set the clipboard to (read (POSIX file \"$saved_file\") as «class PNGf»)"
