#!/bin/sh
# Follow the original window, even if moving it changes the focused workspace.
set -eu
ctl=/opt/homebrew/bin/omniwmctl
id=$("$ctl" query windows --focused --fields id --json |
    /usr/bin/jq -er '.result.payload.windows | select(length == 1) | .[0].id | strings | select(length > 0)')
"$ctl" command "$1" "$2"
exec "$ctl" window navigate "$id"
