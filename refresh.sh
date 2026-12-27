#!/bin/sh
# Pull the latest code, regenerate the Xcode project, then open it.
# Run this instead of a bare git pull whenever new source files have landed.
set -e
cd "$(dirname "$0")"
echo "Pulling..."
git pull
echo "Regenerating the Xcode project..."
xcodegen generate
echo ""
echo "Done. Press Cmd+R in Xcode."
