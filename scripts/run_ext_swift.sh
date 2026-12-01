#!/bin/bash
# Runs the Swift scripts of the extension chapters (language mode 5, then language mode 6) and logs the real output.
# Usage: scripts/run_ext_swift.sh [pattern]
set -u
ROOT="$HOME/Documents/shelf-swiftui-book"
PATTERN="${1:-*}"   # e.g. scripts/run_ext_swift.sh '*solutions'
LOG="$ROOT/logs/ext_swift_$(echo "$PATTERN" | tr -dc "a-z0-9_").txt"
{
  echo "== date: $(date)"
  swift --version 2>&1 | head -1
  for f in "$ROOT"/ext/swift/$PATTERN.swift; do
    n=$(basename "$f")
    echo
    echo "==== $n (default language mode)"
    swift "$f" 2>&1
    echo "exit code: $?"
    echo "==== $n (-swift-version 6)"
    swift -swift-version 6 "$f" 2>&1 | head -40
    echo "exit code: ${PIPESTATUS[0]}"
  done
  echo "== done"
} 2>&1 | tee "$LOG"
