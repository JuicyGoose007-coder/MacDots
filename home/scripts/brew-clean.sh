#!/usr/bin/env bash
#################
# JuicyGoose007 #
#################

set -euo pipefail

brew cleanup --prune=all

brew missing || true

brew doctor || true

tree -L 1 /opt/homebrew/Caskroom

echo "✓ System deep cleaned"

say "System deep cleaned"

#################
# End of Script #
#################
