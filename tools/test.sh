#!/usr/bin/env bash
# Prueba automática: un bot juega el nivel entero sin abrir ventana, con 1 jugador,
# con 2, y con un segundo jugador que se suma y no toca nada.
set -u
cd "$(dirname "$0")/.."
status=0
timeout 300 godot --headless --path . --import >/dev/null 2>&1
for scenario in "--bot=1" "--bot=2" "--bot=2 --afk"; do
	log=$(mktemp)
	# shellcheck disable=SC2086
	timeout 600 godot --headless --path . --fixed-fps 60 -- $scenario --quit-on-end --max-time=3600 >"$log" 2>&1
	code=$?
	errors=$(grep -E "SCRIPT ERROR|^ERROR" "$log" | grep -vc "resources still in use at exit")
	echo "== $scenario: salida=$code errores=$errors"
	grep -E "^\[t=" "$log"
	if [ "$code" -ne 0 ] || [ "$errors" -ne 0 ] || ! grep -q VICTORIA "$log"; then
		grep -E -A3 "SCRIPT ERROR|^ERROR" "$log" | head -30
		status=1
	fi
	rm -f "$log"
done
[ "$status" -eq 0 ] && echo "OK" || echo "FALLÓ"
exit "$status"
