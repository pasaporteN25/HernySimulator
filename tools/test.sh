#!/usr/bin/env bash
# Prueba automática: un bot juega el nivel entero (1 y 2 jugadores) sin abrir ventana.
set -u
cd "$(dirname "$0")/.."
status=0
timeout 300 godot --headless --path . --import >/dev/null 2>&1
for players in 1 2; do
	log=$(mktemp)
	timeout 600 godot --headless --path . --fixed-fps 60 -- --bot="$players" --quit-on-end --max-time=1800 >"$log" 2>&1
	code=$?
	errors=$(grep -E "SCRIPT ERROR|^ERROR" "$log" | grep -vc "resources still in use at exit")
	echo "== $players jugador(es): salida=$code errores=$errors"
	grep -E "^\[t=" "$log"
	if [ "$code" -ne 0 ] || [ "$errors" -ne 0 ] || ! grep -q VICTORIA "$log"; then
		grep -E -A3 "SCRIPT ERROR|^ERROR" "$log" | head -30
		status=1
	fi
	rm -f "$log"
done
[ "$status" -eq 0 ] && echo "OK" || echo "FALLÓ"
exit "$status"
