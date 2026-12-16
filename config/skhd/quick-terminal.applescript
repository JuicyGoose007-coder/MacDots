on run argv
    set dismissOnly to (item 1 of argv is "dismiss")
    if not dismissOnly then
        do shell script "/usr/bin/pgrep -x ghostty >/dev/null || /usr/bin/open -ga Ghostty --args --initial-window=false"
    end if

    repeat 30 times
        set ghosttyPID to do shell script "/usr/bin/pgrep -nx ghostty || true"
        if ghosttyPID is not "" then
            set ghosttyPID to ghosttyPID as integer
            tell application "System Events" to tell (first application process whose unix id is ghosttyPID)
                if dismissOnly then
                    if not (exists (first window whose subrole is "AXFloatingWindow")) then exit repeat
                    click menu item "Quick Terminal" of menu "View" of menu bar 1
                    return
                end if
                if exists menu item "Quick Terminal" of menu "View" of menu bar 1 then
                    click menu item "Quick Terminal" of menu "View" of menu bar 1
                    delay 0.25
                    if exists (first window whose subrole is "AXFloatingWindow") then
                        set frontmost to true
                        perform action "AXRaise" of (first window whose subrole is "AXFloatingWindow")
                    end if
                    return
                end if
            end tell
        else if dismissOnly then
            exit repeat
        end if
        delay 0.1
    end repeat
    if not dismissOnly then error "Ghostty Quick Terminal menu is unavailable"
    do shell script "\"$HOME/.local/bin/closeorquit\""
end run
