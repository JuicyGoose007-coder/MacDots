#!/bin/sh
# Save and copy only completed captures, even on cancellation within the same second.
set -eu
kind=${1-}
case "$kind" in
    area)   set -- -i -s ;;
    full)   set -- ;;
    window) set -- -i -w ;;
    *) exit 2 ;;
esac
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
capture_dir=$(mktemp -d "$dir/.capture.XXXXXXXX")
capture="$capture_dir/shot.png"
trap 'rm -f "$capture"; rmdir "$capture_dir"' EXIT
/usr/sbin/screencapture "$@" "$capture"
[ -s "$capture" ] || exit 0
file="$dir/Screenshot-$kind-$(date +%Y%m%d-%H%M%S).png"
if ! ln "$capture" "$file" 2>/dev/null; then
    file="${file%.png}-${capture_dir##*.}.png"
    ln "$capture" "$file"
fi
/usr/bin/osascript -e 'on run argv' -e 'set the clipboard to (read (POSIX file (item 1 of argv)) as «class PNGf»)' -e 'end run' "$file"
