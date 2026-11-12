#!/usr/bin/env bash
#################
# JuicyGoose007 #
#################

set -euo pipefail

brew update

outdated=$(brew outdated --greedy --cask --quiet)

brew upgrade --greedy

brew autoremove

if grep -qx omniwm <<<"$outdated"; then
  echo "→ OmniWM upgraded: restart it (skhd protocol_mismatch otherwise)"
  say "Restart OmniWM"
fi

echo "✓ System updated"

say "System updated"

#################
# End of Script #
#################
