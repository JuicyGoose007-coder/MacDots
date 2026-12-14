#!/bin/bash

# AeroSpace counterpart of workspaces.sh. Runs on aerospace_update, which
# aerospace.toml triggers on workspace and focus changes.
#
# Named workspaces (1=Main, 2=Media, 9=Discord, as in omniwm/settings.toml)
# are pinned and always drawn; the rest only show while they hold windows or
# are visible. Each pill is drawn on the bar of the monitor it lives on.

source "$CONFIG_DIR/colors.sh"

AEROSPACE=/opt/homebrew/bin/aerospace

workspace_name() {
  case "$1" in
    1) echo Main ;;
    2) echo Media ;;
    9) echo Discord ;;
  esac
}

# AeroSpace reports monitors by NSScreen index (1-based); sketchybar wants its
# arrangement id. Map them via the CGDirectDisplayID, cached until displays change.
MAP="${TMPDIR:-/tmp}/sketchybar-aerospace-displays.json"
if [ "$SENDER" = display_change ] || [ "$SENDER" = forced ] || [ ! -s "$MAP" ]; then
  ids="$(osascript -l JavaScript -e 'ObjC.import("AppKit");
    JSON.stringify($.NSScreen.screens.js.map(s =>
      s.deviceDescription.objectForKey("NSScreenNumber").js))')"
  sketchybar --query displays | jq -c --argjson ids "$ids" '
    . as $d | $ids | to_entries
    | map({key: (.key + 1 | tostring),
           value: (.value as $id | $d[] | select(.DirectDisplayID == $id) | ."arrangement-id")})
    | from_entries' > "$MAP"
fi

WORKSPACES="$("$AEROSPACE" list-workspaces --all --format \
  '%{workspace}%{tab}%{monitor-appkit-nsscreen-screens-id}%{tab}%{workspace-is-focused}%{tab}%{workspace-is-visible}' \
  2>/dev/null)" || exit 0
COUNTS="$("$AEROSPACE" list-windows --all --format '%{workspace}' 2>/dev/null | sort | uniq -c)"

args=()
while IFS=$'\t' read -r sid screen focused visible; do
  [ -n "$sid" ] || continue
  if [ "$focused" = "true" ]; then
    bg=$BORDER fg=$BASE
  elif [ "$visible" = "true" ]; then
    bg=$SELECTION fg=$FG
  else
    bg=$SURFACE fg=$SUBTEXT1
  fi

  total="$(awk -v ws="$sid" '$2 == ws {print $1}' <<<"$COUNTS")"
  name="$(workspace_name "$sid")"

  if [ -n "$name" ] || [ "${total:-0}" -gt 0 ] || [ "$visible" = "true" ]; then
    drawing=on
  else
    drawing=off
  fi

  if [ -n "$name" ]; then
    label=(label="$name" label.drawing=on icon.padding_right=4)
  else
    label=(label.drawing=off icon.padding_right=10)
  fi

  display="$(jq -r --arg s "$screen" '.[$s] // empty' "$MAP")"
  args+=(--set "ws.$sid" drawing="$drawing" display="${display:-active}"
         background.color="$bg" icon.color="$fg" label.color="$fg" "${label[@]}")
done <<<"$WORKSPACES"

[ ${#args[@]} -gt 0 ] && sketchybar "${args[@]}"
