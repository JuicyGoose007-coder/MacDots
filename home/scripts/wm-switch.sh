#!/bin/bash
# Switch the window manager between OmniWM (+ skhd) and AeroSpace.
# Nothing is deleted: the other WM's LaunchAgents are disabled (they stay in
# ~/Library/LaunchAgents) and its login item is swapped out.
#
#   wm-switch.sh aerospace
#   wm-switch.sh omniwm
#   wm-switch.sh            # show which one is active

set -uo pipefail

uid=$(id -u)
OMNIWM_AGENTS=(
  "com.$USER.omniwm-login"
  "com.$USER.omniwm-reapply-rules"
  "com.$USER.omniwm-keep-main-focus"
  "com.koekeishiya.skhd"
)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

agents() { # enable|disable
  local label plist
  for label in "${OMNIWM_AGENTS[@]}"; do
    plist="$HOME/Library/LaunchAgents/$label.plist"
    [[ -f $plist ]] || continue
    if [[ $1 == disable ]]; then
      launchctl bootout "gui/$uid/$label" 2>/dev/null
      launchctl disable "gui/$uid/$label"
    else
      launchctl enable "gui/$uid/$label"
      launchctl bootstrap "gui/$uid" "$plist" 2>/dev/null
    fi
    info "$1d $label"
  done
}

login_item() { # add|remove <App name>
  if [[ $1 == add ]]; then
    osascript -e "tell application \"System Events\" to if not (exists login item \"$2\") then \
      make login item at end with properties {path:\"/Applications/$2.app\", hidden:false}" >/dev/null
  else
    osascript -e "tell application \"System Events\" to if exists login item \"$2\" then \
      delete login item \"$2\"" >/dev/null
  fi
  info "login item: $1 $2"
}

quit_app() {
  osascript -e "quit app \"$1\"" 2>/dev/null
  for _ in $(seq 20); do pgrep -xq "$1" || return 0; sleep 0.25; done
}

case "${1:-}" in
  aerospace)
    quit_app OmniWM
    agents disable
    login_item remove OmniWM
    login_item add AeroSpace
    open -a AeroSpace   # its after-startup-command reloads sketchybar
    info "AeroSpace active. Back with: wm-switch.sh omniwm"
    ;;
  omniwm)
    quit_app AeroSpace
    pkill -x borders
    login_item remove AeroSpace
    login_item add OmniWM
    open -a OmniWM
    agents enable
    sleep 2
    sketchybar --reload
    info "OmniWM active."
    ;;
  "")
    pgrep -xq AeroSpace && echo aerospace
    pgrep -xq OmniWM && echo omniwm
    ;;
  *)
    echo "usage: $0 [aerospace|omniwm]"; exit 1 ;;
esac
