# Cumple Slug

Run & gun 16 bits en Godot 4.7 (GDScript, renderer GL Compatibility). Ver `README.md`.

- Textos y balance en `data/`; no hardcodear nombres ni líneas en scripts.
- `assets/gen/` se regenera con `tools/gen_art.py` y `tools/gen_audio.py`: no editar a mano.
- `assets/characters/`, `assets/backgrounds/`, `assets/audio/` son arte propio: no sobrescribir.
- Fotos originales de personas: nunca al repositorio.
- Antes de commitear cambios de juego: `./tools/test.sh` (debe terminar en OK).
- Fuente pixel propia (`data/font.json`): solo mayúsculas; si se usa un signo nuevo, agregarlo.
- Reglas de diseño: `docs/GAME_RULES.md`.
