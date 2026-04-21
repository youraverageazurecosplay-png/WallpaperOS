#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Triggerbot Animated Wallpaper ==="
echo ""

if ! command -v java &> /dev/null; then
    echo "Java is required but not found. Please install Java 21 or higher."
    exit 1
fi

echo "Building app..."
./gradlew clean build --no-daemon

echo ""
echo "Launching app..."
./gradlew run --no-daemon
