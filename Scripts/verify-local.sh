#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bin="$(swift build -c release --show-bin-path)"
tmp="$(mktemp -d)"
trap 'rm -f "$tmp/check"; rmdir "$tmp"' EXIT
swiftc -I "$bin" Scripts/LocalChecks.swift "$bin/libDukouCore.a" -o "$tmp/check"
"$tmp/check"
