#!/usr/bin/env bash
# Exporta un ejecutable autocontenido para Windows sin borrar builds anteriores.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
output_dir=$(mktemp -d "$(pwd)/build/windows.XXXXXX")
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --export-release Windows "$output_dir/HernanSlug.exe"
printf '\nEjecutable listo: %s\n' "$output_dir/HernanSlug.exe"
