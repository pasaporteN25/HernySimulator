#!/usr/bin/env bash
# Exporta la versión web (zip para itch.io) y el .exe de Windows en build/.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf build/web build/windows build/*.zip
mkdir -p build/web build/windows
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --export-release Web build/web/index.html
godot --headless --path . --export-release Windows build/windows/CumpleSlug.exe
(cd build/web && python3 -m zipfile -c ../cumpleslug-web.zip ./*)
(cd build/windows && python3 -m zipfile -c ../cumpleslug-windows.zip ./*)
ls -lh build/*.zip
