# Backlog y traspaso entre agentes

Documento para continuar el trabajo desde otra máquina o con otro agente. Leelo entero antes de tocar nada.

## Reparto de roles

| Quién | Se encarga de |
|---|---|
| **Codex** (visual) | Todo lo que se ve: el cuarto 3D (`scripts/room/room_scene.gd`, `screen_draw.gd`), luces, materiales, modelos, animaciones, el bondi, los retoques de cabezas y sprites. |
| **Claude** (lógica) | Entrada, interacción, menús, datos en `data/`, tests y herramientas en `tools/`. |
| **Lucas** (orquesta) | Decide prioridades, pasa fotos y referencias, prueba el juego. |

Si una tarea mezcla ambos, la lógica la hace Claude y deja ganchos claros (nombres de nodos, señales); la parte visual la hace Codex sobre esos ganchos.

## Lecturas obligatorias

1. `AGENTS.md` (reglas del repo; `CLAUDE.md` solo lo importa).
2. `README.md`, `docs/GAME_RULES.md`, `docs/ASSETS.md`, `docs/PIXEL_3D.md`.
3. `LICENSE-CHARACTERS.md`: las caras de personas son material con consentimiento, solo para este proyecto.

## Reglas que no se rompen

- **Fotos originales de personas: nunca al repositorio.** Viven en `originals/` (ignorada por git) solo en la máquina de Lucas. El repo es **público**. Solo se suben los derivados (`assets/characters/<id>/head.png`, `dance.png`, cuerpos generados).
- Textos y balance en `data/`; no hardcodear nombres ni líneas en scripts.
- `assets/gen/` se regenera con `tools/gen_art.py` y `tools/gen_audio.py`; no editar a mano.
- Antes de commitear cambios de juego: `./tools/test.sh` debe terminar en `OK`.
- Fuente pixel propia (`data/font.json`): solo mayúsculas y los signos que existan; si hace falta uno nuevo, agregarlo.

## Notas de entorno (Windows)

- Godot 4.7.2 está en `C:\Tools\Godot`. `tools/test.sh` necesita un comando `godot` en el PATH (un shim que ejecute `Godot_v4.7.2-stable_win64_console.exe` alcanza).
- `git` falla con el certificado SSL de esta máquina; funciona con `git -c http.sslBackend=schannel ...`.
- Python 3.14 en `C:\Users\Lucas\AppData\Local\Programs\Python\Python314\python.exe` (el `python` del PATH es un alias roto). Usar `PYTHONUTF8=1` con `tools/gen_art.py`.
- `tools/gen_art.py` regenerado cambia PNG de personajes que no tocaste (versión de Pillow): restaurá con `git checkout -- assets/gen` y quedate solo con los archivos nuevos.
- Herramientas instaladas con pip: pillow, numpy, scipy, opencv-python-headless, imageio-ffmpeg, rembg (modelo `u2netp` en `~/.u2net/`).
- Escribir JSON a mano: cuidado con los reemplazos con regex; ya se coló una vez un carácter de control.

## Estado actual (hecho)

- Cabezas pixel art de HERNY (`hero1` y estilos `hero1_*`), PAKO (`pako_*`; los cinco rehenes `friend1`-`friend5` son Pako) y JONY (`jony_*`; `boss_final` es Jony, jefe final y villano).
- Outfits por foto en `tools/gen_art.py` (`hero_*`, `pako_*`, `jony_*`, `boss_jony`).
- Baile de la victoria de HERNY: `assets/characters/hero1/dance.png` (12 cuadros 40×48) usado en el festejo (`CharSkin.dance`). Herramienta: `tools/video_to_dance.py`.
- Menú de pausa en HERNANSLUG: seguir, música sí/no (se recuerda en `user://settings.cfg`) y **volver a HERNAN SIMULATOR** (el cuarto 3D). Textos en `data/game.json` → `pause`. Prueba: `godot --headless --path . --fixed-fps 60 -- --bot=1 --pausetest --max-time=150` debe imprimir `PAUSETEST OK`.
- Guardar partida: **no hace falta por ahora**. El top 5 de HERNANSLUG guarda puntajes locales al ganar o al terminar frente al jefe final; se consulta desde su pantalla de título.
- El cuarto tiene cámara en primera persona con giro lateral por bordes, cursor libre, acciones por clic, música en los parlantes y PC ampliada con opciones legibles. Las manos, la lata, el paquete y el ventilador se rediseñaron; el ventilador oscila y gira. Queda la revisión completa de Lucas en Windows.
- La moto de los motochorros tiene tanque, motor, escape y suspensión; usan caras de Jony que ya estaban en el juego. Las paradas dicen 549 y la fachada del club dice Club Social y Deportivo Llavallol.
- `hero1/head_recut.png` elimina el halo lateral de la cara sin reemplazar `head.png`. Para rehacer fielmente el recorte a partir de la foto original todavía hace falta que Lucas la copie en `originals/` (carpeta ignorada por Git).
- Avances visuales de A y D: cuarto con escritorio, parlantes, ventana y objetos más detallados; monitor con paisaje nocturno y reflejo sutil; 549 redibujado con puertas animadas, franjas, ventanillas y frente. Las teclas y luces del cuarto usan MultiMesh para reducir llamadas. El cuarto suma repisa, taza, cuaderno y aspas de ventilador orientadas sobre su eje; las franjas del 549 son más legibles y el festejo tiene luces, guirnaldas, torta detallada, sombras y movimiento adicional. El baile original sigue cortado a las rodillas. La entrega prevista es el ejecutable de Windows; falta probarlo y pulir según devolución de Lucas.

## Backlog

### A. Pulir el cuarto 3D (Codex) — hecho para V1.0.0
La cámara gira hasta 180° sin trasladar al jugador; el cursor permite apuntar a la PC, parlantes, cigarrillo y cerveza. La PC amplía su pantalla para mostrar opciones legibles. Se suavizaron los materiales, se agregó luz direccional con sombras y se rediseñó el ventilador para oscilar. Falta la revisión de Lucas en Windows.

### B. Menú compacto del cuarto — reemplazado

Lucas pidió reemplazar las opciones movibles por cámara limitada y objetos clickeables. La PC concentra sonido, salir, jugar y ver videos; el resto se activa apuntando a cada objeto.

### C. Opciones de solo diálogo en el cuarto — opcional

Solo agregar frases o detalles si aportan un chiste personal; no son necesarios para cerrar el regalo.

### D. El bondi: línea 549 de Lomas de Zamora (hecho en versión simple; Codex puede pulirlo)
El primer jefe es el colectivo (`boss_bus`, "EL 549 DE {boss_bus}"; dibujo en `scripts/actors/boss_bus.gd`).
- **Hecho:** pintura azul marino con franjas diagonales blanca-roja-blanca y cartel de destino naranja "549 UNIVERSIDAD" (texto en `data/game.json` → `boss_lines.bus.sign`). Referencia: la foto de un 543 de la misma empresa que pasó Lucas (el 549 comparte pintura; la foto es de Diego Portebus y no está en el repo).
- **Para Codex:** el dibujo es procedural y simple. Se puede mejorar: parabrisas, rejilla y paragolpes con más detalle, franjas del costado como en la foto, número en el frente, reflejos.
- Datos verificados de la línea: une la estación Temperley con la Universidad Nacional de Lomas de Zamora y el Cruce de Lomas. Operadora: Micro Ómnibus Temperley S.R.L. según Xcolectivo; Wikipedia menciona traspaso a Yitos S.A. y se contradice, así que no darlo por cierto.
- Fuentes: https://es.wikipedia.org/wiki/L%C3%ADnea_549_(Lomas_de_Zamora) y https://www.xcolectivo.com.ar/colectivo/recorridos.php?linea=549&ciudad=Lomas+de+Zamora&provincia=Gran+Buenos+Aires

### E. Mejorar el recorte de las caras (Codex)
Las caras están bastante bien, pero el recorte se puede mejorar: máscara de la cabeza sin fondo (rembg), mejor encuadre y retoque a mano de ojos, boca, pelo y barba a 22–24 px (ver `docs/ASSETS.md`).
Lucas pidió priorizar `hero1`: `assets/characters/hero1/head_recut.png` quita el halo celeste lateral a partir del arte existente; `head.png` se conserva. Para un recorte fiel nuevo todavía falta la foto original, que no se subirá al repositorio.

Las más flojas: `pako_fiesta` (foto movida y con luz rosada), `jony_cama`, `jony_espejo`, `hero1_joven`. Herramienta: `tools/photo_to_head.py`; las fotos originales solo están en la máquina de Lucas (`originals/`): pedirlas si hacen falta.

### F. Reemplazar personajes por nuevos amigos (más adelante)
Algunos personajes se pueden reemplazar por nuevos amigos. **Por ahora se dejan como están.**

### G. Baile de la victoria (Codex, opcional)
El baile sale del video de HERNY (cortado a la altura de las rodillas y con la cara chica). Se puede limpiar a mano cuadro por cuadro o rehacer el cuerpo completo para que baile entero.

## Cierre del regalo

- Entregar un ejecutable de Windows; web queda fuera de esta entrega.
- Lucas hará una partida completa. Revisar duración, dificultad, claridad y cualquier traba según su devolución.
- Probar el ejecutable exportado en Windows, incluidos sonido y controles elegidos para la entrega.
- Revisar nombres y chistes en `docs/CONTENT_REVIEW.md`; cerrar las decisiones personales con Lucas.
- Conservar el know-how en la documentación existente, sin ampliar el alcance a un juego profesional.

## Para el agente que continúa

1. Leé este archivo y las lecturas obligatorias.
2. Corré `./tools/test.sh` para confirmar que el punto de partida está en `OK`.
3. Tomá una tarea de la sección que corresponda a tu rol, trabajá en una rama o directo en `master` si Lucas lo indica, y no subas fotos originales.
4. Al terminar, volvé a correr los tests, actualizá la sección "Estado actual" de este archivo y avisale a Lucas.
