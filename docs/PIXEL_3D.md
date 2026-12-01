# Pixel art 3D: técnicas y qué conviene

Investigación del 2026-12-01 (hecha con Opus, con búsquedas web). Sirve para el reflejo en el monitor del
cuarto y como base para un juego más profesional.

## Cómo se llama
"Pixel art 3D" no es una sola técnica:

| Nombre | Qué es | Ejemplos |
|---|---|---|
| 3D pixel art / low-res 3D | Escena 3D a muy baja resolución, cámara ajustada a la grilla de texels, toon por bandas, contorno de 1 px, paleta corta | prototipos de t3ssel8r, A Short Hike |
| Pre-render 3D → sprites | Se modela y anima en 3D y se exportan sprites 2D | Dead Cells, Donkey Kong Country |
| HD-2D | Sprites 2D como carteles (billboards) en escenarios 3D con luz moderna | Octopath Traveler |
| 2.5D / billboards | Sprites que miran siempre a la cámara en un mundo 3D | Doom, Paper Mario |
| Voxel art | Volumen hecho de cubos | 3D Dot Game Heroes, Teardown |
| PS1 / PSX | Vértices que tiemblan, texturas afines, baja resolución, dither | Signalis, Dusk |
| Dither 1-bit | Render en grises y post-proceso a 1 bit | Return of the Obra Dinn |

## Viabilidad en Godot 4 (GL Compatibility + Web)
- Compatibility no tiene buffer de normales: los contornos "t3ssel8r" que lo usan no andan en Web. Sí hay
  contorno por profundidad (Sobel) o por casco invertido.
- Low-res 3D: viable (ya usamos viewport chico con nearest). Esfuerzo medio. PSX y billboards: bajo.
- HD-2D: posible, pero bloom, profundidad de campo y sombras son flojos o caros en Web. Esfuerzo alto.
- Dither 1-bit: viable, pero en 1 bit cuesta reconocer caras.
- Si un juego futuro no sale en Web, Forward+ habilita el pipeline completo.

## Recomendación
**Reflejo en el monitor:** sprite procesado de la cara (48-64 px, 12-16 colores, fondo transparente) mezclado
al 15-30 % sobre la textura de la pantalla, con líneas de barrido y un Bayer 4x4; opcional, un parallax mínimo
con un mapa de profundidad. Solo se commitea el sprite procesado.

**Juego profesional, en orden:** viewport bajo con escalado entero → toon de 2-3 bandas con paleta por LUT →
contorno por profundidad compatible con Web → cámara ajustada a la grilla → personajes pre-render o
billboards → probar en Web en cada paso.

## Foto → cara
1. Recorte y alineación (a mano o con detección de caras); sacar el fondo.
2. Subir contraste y simplificar antes de reducir.
3. Reducir a 48-64 px con BOX o LANCZOS (nunca nearest).
4. Paleta de 12 colores o una fija del juego (piel en 4-5 tonos).
5. Poco o nada de dither en caras. Bayer ordenado con numpy si se quiere.
6. Contorno desde el alfa (ya lo hace `tools/photo_to_head.py`).
7. Retoque a mano de ojos y boca (10 minutos).
8. Opcional: mapa de profundidad (Depth Anything V2 Small, Apache 2.0) cuantizado a 4-8 niveles; voxel = una
   columna de cubos por píxel.

## Fuentes
Leídas: documentación de renderers de Godot 4.7, el artículo de David Holland sobre 3D pixel art, el shader
Sobel CC0 para Compatibility (godotshaders.com/?p=14248), el de Peltola (usa normal_roughness) y la
referencia de `Image.quantize` de Pillow.
Solo vistas en resultados de búsqueda, sin leer: Wikipedia sobre HD-2D, entrevista de Unreal sobre Octopath,
pipeline de Dead Cells (80.lv), blog de PlayStation sobre Obra Dinn, godot-psx-style-demo, Pixel Renderer
(BUKKBEEK), Godot-Post-Process-Outlines. El repo `godot-3d-pixel-art` de DevPoodle dio 404.
