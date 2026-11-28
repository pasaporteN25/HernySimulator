# Reglas de diseño (base para el juego "en serio")

Lo que se decidió en el prototipo y conviene mantener o revisar en el siguiente.

## Pantalla y estilo
1. Resolución lógica 384×216 con escalado entero y filtro *nearest*. Nada de tamaños intermedios.
2. Personajes de 40×48 con cabeza grande (≈22 px): la cara es lo que identifica.
3. Todo sprite lleva contorno oscuro de 1 px; los fondos van con menos contraste que los actores.
4. Cara, cuerpo y arma son capas separadas: cambiar una no obliga a redibujar las otras.

## Estructura
5. El contenido vive en datos (`data/*.json`); el código no nombra personajes ni textos de nivel.
6. Arte propio y generado en carpetas distintas; el propio siempre gana y ningún script lo pisa.
7. Colisiones propias (rectángulos y plataformas de un solo sentido): simples y deterministas.
8. La entrada es abstracta ("fuentes"): teclado, joystick o bot usan el mismo camino.
9. Nada se da por jugable sin que el bot termine el nivel con 1 y con 2 jugadores (`tools/test.sh`).

## Combate (legibilidad primero)
10. Todo ataque enemigo se anuncia: "!" parpadeante, bocina, marca en el piso. Mínimo 0,3 s.
11. Balas enemigas lentas (≈105 px/s contra 330 de las propias), grandes y de color único.
12. Dos alturas de tiro: al pecho se esquiva agachado, a los pies saltando.
13. Ningún enemigo queda inalcanzable: los de las plataformas bajan a los 12 s.
14. Cada enemigo pide una respuesta distinta: tirador (agacharse), lanzador (moverse),
    corredor (frenarlo), patovica (granadas), paloma (apuntar arriba), moto (saltar).
15. Los jefes no repiten dos veces seguidas el mismo ataque y se aceleran bajo el 50 % de vida.
16. Siempre hay un lugar seguro frente a cada ataque.

## Ritmo y dificultad (modo "intermedio")
17. 3 corazones × 3 vidas; continues ilimitados desde el último checkpoint.
18. Checkpoint antes y después de cada jefe; una fase de jefe superada no se repite.
19. Alternar: caminata corta → rescate o diálogo → arena trabada con 4-5 oleadas → "DALE →".
20. Arma nueva justo antes de la situación donde se luce.
21. Co-op: más enemigos por oleada (+2) y más vida de jefes (×1,8); entrar y salir sin fricción.
    La dificultad sigue a quienes están jugando, no a quienes se sumaron.
22. Referencia de duración: el bot termina en ≈6-7 min; una persona debería tardar 1,5 a 2 veces más.
    Falta medirlo con jugadores reales.

- En co-op, un jugador ausente nunca bloquea el avance (cámara ignora a quien está quieto 5 s).

## Pendiente para una versión profesional
- Escenas y recursos de Godot editables desde el editor en vez de nodos creados por código.
- Sprites hechos a mano (Aseprite) con animaciones de ataque, daño y festejo.
- Remapeo de controles, opciones de volumen y selector de dificultad.
- Música y efectos propios, vehículo usable (el "slug"), más niveles, pruebas con gente.
