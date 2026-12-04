#!/bin/bash
# Copy user.js into the Zen profile that Zen starts with. Safe to rerun.
# Restart Zen afterwards.
set -euo pipefail
cd "$(dirname "$0")"

ZEN="$HOME/.config/zen"
INI="$ZEN/installs.ini"
[[ -f $INI ]] || INI="$ZEN/profiles.ini"
[[ -f $INI ]] || { echo "No Zen profile found. Start Zen once, then rerun."; exit 1; }

# The profile Zen actually opens is the install's Default= (first one listed).
profile=$(grep -m1 '^Default=' "$INI" | cut -d= -f2-)
dir="$ZEN/$profile"
[[ -n $profile && -d $dir ]] || { echo "Zen profile '$profile' not found in $ZEN"; exit 1; }

if [[ -f $dir/user.js ]] && ! cmp -s user.js "$dir/user.js"; then
  cp "$dir/user.js" "$dir/user.js.bak.$(date +%s)"
fi
cp user.js "$dir/user.js"
echo "Installed user.js into $dir. Restart Zen."
