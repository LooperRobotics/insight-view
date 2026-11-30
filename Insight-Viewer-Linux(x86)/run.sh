#!/usr/bin/env bash
# Insight Viewer launcher.
# Usage: ./run.sh [config.json] [extra args...]
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# A relative config path is relative to where the user ran this script,
# so resolve it before changing directory.
if [ $# -gt 0 ] && [ -f "$1" ]; then
    CONFIG="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
    shift
    set -- "$CONFIG" "$@"
fi

# The viewer reads configs/default.json and writes settings.json, imgui.ini
# and saved_images/ relative to the working directory.
cd "$SCRIPT_DIR" || exit 1

export LD_LIBRARY_PATH="$SCRIPT_DIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# Report shared libraries the system is missing, instead of a bare loader error.
MISSING="$(ldd "$SCRIPT_DIR/bin/InsightViewer" 2>/dev/null | awk '/not found/ {print $1}')"
if [ -n "$MISSING" ]; then
    echo "========================================="
    echo "Missing system libraries:"
    for lib in $MISSING; do echo "  $lib"; done
    echo ""
    echo "Install them with:"
    echo "  ./install_deps.sh"
    echo "========================================="
    exit 1
fi

exec "$SCRIPT_DIR/bin/InsightViewer" "$@"
