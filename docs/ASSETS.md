# Cargar el arte final

Todo lo que se ve de los personajes hoy es placeholder generado. El arte propio va en
`assets/characters/<id>/` y **pisa** al placeholder sin tocar código. `tools/gen_art.py`
nunca escribe en esa carpeta.

## Personajes (ids de `data/game.json`)

| id | Quién es | Dónde aparece |
|---|---|---|
| `hero1` | El cumpleañero | Jugador 1 |
| `hero2` | Compañero | Jugador 2 |
| `friend1` … `friend5` | Amigos secuestrados | Rehenes que dan armas, festejo |
| `npc1`, `npc2` | Vecina y kiosquero | Diálogos, festejo |
| `enemy1` … `enemy4`, `bouncer` | Secuaces | Enemigos (caras sorteadas por tipo) |
| `boss_bus` | Chofer | Primer jefe |
| `boss_final` | El Asador | Jefe final, festejo |

Cambiar el `name` en `game.json` actualiza carteles y diálogos (`{friend1}` se reemplaza solo).

## Opción rápida: solo la cara

Una foto por persona, de frente o tres cuartos **mirando a la derecha**, con buena luz.

```bash
python3 tools/photo_to_head.py ~/fotos/herny.jpg hero1 --box 420,180,300,360
# --box = x,y,ancho,alto de la cabeza en la foto · --flip si mira a la izquierda
godot --headless --path . --import
```

- Resultado: `assets/characters/<id>/head.png` (22 px de alto) y una vista ampliada en `build/`.
- Queda mucho mejor si antes se le borra el fondo (PNG transparente). Sin eso, se recorta en óvalo.
- A 22 px conviene retocar a mano ojos, boca, pelo, anteojos o barba: eso es lo que hace reconocible a alguien.
- También se puede dibujar `head.png` directamente: hasta 24×24, fondo transparente, contorno oscuro `#160E1E`.

## Probar otro recorte de HERNY sin perder el actual

La foto original debe quedarse en `originals/` de tu máquina, carpeta ignorada por git.
Preferentemente usá un PNG con el fondo ya transparente: la máscara ovalada de una foto
con fondo puede dejar el halo que se quiere sacar. En Windows, desde la raíz del proyecto:

```bash
python tools/photo_to_head.py originals/herny-sin-fondo.png hero1 --output assets/characters/hero1/head_recut.png
godot --headless --path . --import
```

Si hace falta, agregá `--box x,y,ancho,alto` o `--flip`. El comando no sobrescribe ningún
archivo existente. La vista ampliada queda en `build/`. El juego usa `head_recut.png` si
existe y, si no, vuelve a `head.png`. Revisá el parecido y el contorno en el juego antes
de compartir únicamente el PNG derivado; la foto original nunca va al repositorio. Para
probar otra variante, guardala primero con otro nombre y conservá ambas versiones.

## Opción completa: cuerpo entero

`assets/characters/<id>/sheet.png`, 240×288 px, cuadros de **40×48**, pies en el borde inferior,
mirando a la derecha. Usar como plantilla cualquiera de `assets/gen/bodies/`.

| Fila | Animación | Cuadros |
|---|---|---|
| 0 | quieto | 2 |
| 1 | correr | 6 |
| 2 | salto (subida, caída) | 2 |
| 3 | agachado | 2 |
| 4 | muerte | 4 |
| 5 | atado | 2 |

- El brazo con el arma **no** se dibuja en la hoja: lo pone el juego para poder apuntar.
- Con `sheet.png` solo, la hoja debe incluir la cabeza. Si además hay `head.png`, la hoja va sin
  cabeza y la cara se pega en las posiciones de `assets/gen/bodies/anchors.json`.

## Fondos y audio

- Fondos: `assets/backgrounds/{sky,skyline,zone1,zone2,zone3}.png` pisa a `assets/gen/`.
  Alto 216; cielo 384 de ancho; siluetas 768 (se repiten); zonas 1760, 1880 y 2120. Piso en y=184.
  El título y el festejo usan siempre los generados.
- Audio: `assets/audio/<nombre>.ogg|wav` pisa a `assets/gen/audio/` (mismos nombres).

## Baile y outfits de HERNY

- **Baile de la victoria:** `assets/characters/hero1/dance.png`, tira de 12 cuadros de 40x48 (6,5 cuadros/s).
  El festejo la usa para `hero1` y, si no existe, vuelve a la animación normal. Se genera con
  `python3 tools/video_to_dance.py <carpeta de cuadros recortados> hero1` (recorte con rembg).
- **Estilos de cabeza** (de las fotos): `hero1_perfil`, `hero1_playa`, `hero1_joven`, `hero1_bigote`,
  cada uno con el outfit de su foto (`hero_negro`, `hero_palmeras`, `hero_gris`, `hero_blanco`,
  definidos en `tools/gen_art.py`). El baile usa la camisa roja floreada del video.

## Privacidad

Las fotos originales no van al repositorio: solo los `head.png` ya convertidos. Si el repo se
hace público, esas caras quedan publicadas; conviene que sea privado.
