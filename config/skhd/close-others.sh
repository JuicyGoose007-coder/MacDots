#!/bin/sh
# Snapshot only the focused workspace. Never guess which window to keep.
set -eu
ctl=/opt/homebrew/bin/omniwmctl
others=$("$ctl" query windows --fields id,workspace,is-focused,is-scratchpad --json |
    /usr/bin/jq -r '
        .result.payload.windows as $windows |
        [$windows[] | select(.isFocused and .isScratchpad == false)] |
        select(length == 1) | .[0] as $keep |
        select($keep.id and $keep.workspace.id) |
        $windows[] | select(.workspace.id == $keep.workspace.id and
            .id != $keep.id and .isScratchpad == false) | .id')
for id in $others; do
    "$ctl" window close "$id"
done
