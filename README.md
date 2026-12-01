# Cumple Slug — Operación Torta

Run & gun estilo 16 bits (inspirado en Metal Slug) para regalar en un cumpleaños.
1 o 2 jugadores en la misma pantalla, un nivel de unos 10 a 15 minutos. Godot 4.7.

## Jugar

```bash
godot --path .                 # desde el código
./tools/build.sh               # genera build/cumpleslug-web.zip y build/cumpleslug-windows.zip
./tools/serve.py               # versión web en http://localhost:8060 (después del build)
```

**Link para compartir:** subir `build/cumpleslug-web.zip` a [itch.io](https://itch.io) como
proyecto de tipo *HTML*, marcar "This file will be played in the browser", tamaño 1152×648
y activar el botón de pantalla completa. Se puede dejar como borrador con link secreto.

## Controles

| | Mover / apuntar | Disparo | Salto | Granada |
|---|---|---|---|---|
| Teclado 1 | W A S D | J (o F) | K (o espacio) | L (o H) |
| Teclado 2 | Flechas | Z (o `,`) | X (o `.`) | C (o `-`) |
| Joystick | Palanca / cruceta | X | A | B, Y o RB |

- Se suma como jugador el primero que aprieta disparo; el segundo puede entrar en cualquier momento.
- Arriba apunta arriba; abajo en el aire apunta abajo; abajo en el piso te agachás.
- Abajo + salto baja de una plataforma. Disparar pegado a un enemigo es un ojotazo.
- Pausa: Esc, P o Start. M silencia. F11 pantalla completa.
- Sin vidas en co-op: disparo para pedirle una vida al compañero.
- Si un jugador no toca nada por 5 segundos, la cámara deja de esperarlo y lo arrastra.
  Si además el otro se queda sin vidas, a los 15 segundos aparece la pantalla de continuar.
- La dificultad de a dos (más enemigos, jefes más duros) rige solo si ambos tienen vidas y
  tocaron algo en los últimos 15 segundos.

## El cuarto (menú)

Al abrir el juego aparece el cuarto de {hero1} de noche, en 3D y en primera persona. Las acciones son
pocas a propósito: fumar, tomar un sorbo, mirar videos en la PC y jugar. Arriba/abajo elige y disparo
confirma; quien elige jugar es el jugador 1. Textos en `data/game.json` (`room`); la geometría en
`scripts/room/room_scene.gd`; los menús y animaciones en `scripts/room/room.gd`.
Para saltearlo: `?noroom=1` en la URL o `--noroom`. Los bots de `tools/test.sh` lo saltean solos.

## Personalizar

| Qué | Dónde |
|---|---|
| Nombres, diálogos de historia, jefes y festejo | `data/game.json` |
| Dificultad y vida de jefes | `data/game.json` → `difficulty` |
| Oleadas, rehenes, NPCs, plataformas, checkpoints | `data/level_01.json` |
| Caras y sprites | [docs/ASSETS.md](docs/ASSETS.md) |

## Probar

```bash
./tools/test.sh                                   # un bot juega todo el nivel, 1 y 2 jugadores
godot --path . -- --warp=4                        # arrancar en un checkpoint (0 a 4)
godot --path . -- --warp=2 --god                  # invencible
godot --path . -- --bot=2                         # mirar cómo juega el bot
```
En la web los mismos parámetros van en la URL: `?warp=4&god=1`.

Las reglas de diseño para el próximo juego están en [docs/GAME_RULES.md](docs/GAME_RULES.md).

## Licencia

Código y arte generado: MIT (`LICENSE`). Las caras y modelos de personas reales **no** están
incluidos en esa licencia: todos los derechos reservados (`LICENSE-CHARACTERS.md`).
