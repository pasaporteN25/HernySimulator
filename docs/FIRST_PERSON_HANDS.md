# Manos en primera persona

En el cuarto de Herny, la izquierda fuma y la derecha sostiene la lata o la taza. Para trabajar otra mano, arrancá por el fotograma en que el objeto llega a la cara. Ahí se ve si el pulgar quedó del lado correcto, qué dedos cargan el peso y cuánto del objeto tapa la palma.

![Tres momentos de cada gesto, con el cigarrillo arriba, la lata en el medio y la taza abajo](hand_reference/gestures.webp)

## Construir el agarre

1. **Medí el objeto en su propio espacio.** En Godot usamos metros. La lata tiene un radio de 46 mm y el papel del cigarrillo, 5,2 mm. Para apoyar el costado de una falange de 8 mm de radio sobre el papel, ubicá su eje a unos 13 mm del eje del cigarrillo. Medí la distancia perpendicular entre ambos ejes cuando se crucen en diagonal.
2. **Definí la mano y el punto de contacto.** En la izquierda de fumar, +Y va de la muñeca a las puntas, +X al pulgar y +Z al dorso. La pinza se arma entre índice y medio y deja libre el filtro. Anular y meñique se doblan a alturas distintas. Para la lata, trazá cuatro arcos por el costado y oponé el pulgar por el otro flanco. En la taza, pasá el índice por el hueco del asa, apoyá el medio debajo y el pulgar arriba. Mirá el objeto desde un costado para detectar penetraciones que la cámara oculta.
3. **Dale espesor a la palma antes de agregar dedos.** En `room_hands.gd`, cada `pad` aporta un volumen elipsoidal. Una palma más ancha en los nudillos, un talón estrecho y una almohadilla en la base del pulgar ya dan una silueta reconocible. Prolongá la piel desde la muñeca hasta dentro del puño de la manga con `_finish_grip`. Así el brazo puede apuntar al codo sin abrir una junta.
4. **Trazá cada dedo desde el nudillo hasta la yema.** `_finger` recibe cuatro centros en ese orden. Dejá algo de aire entre las falanges donde el fondo tiene que verse. Llegá con las yemas a la superficie del objeto, afiná la punta y orientá la uña según el dorso de **esa última falange**. El campo de distancia une estas formas y proyecta las uñas sobre la piel. Si aparece un corte plano, ampliá la caja de `HandVolume` para que la malla quede dentro de la rejilla.
5. **Prepará una pose relajada.** La mano tiene una forma de mezcla llamada `Relax`. En 0 sostiene el objeto, en 1 cada falange se acerca a la prolongación de la primera. La piel y las uñas reciben la misma deformación. Las dos mallas se preparan al construir el cuarto y se animan cambiando el peso. En un agarre nuevo conviene mirar también la posición intermedia, sobre todo entre dedos que se rozan.

## Mover la mano con el objeto

`_reach` acerca la mano mientras el objeto sigue en la mesa. Los dedos terminan de cerrar antes de levantarlo. `_carry` mueve el conjunto por un arco que despeja la mesa. Al fumar, el filtro sube, la brasa se enciende durante la pitada y la muñeca se aparta antes de largar el humo. Al tomar, la abertura de la lata o el borde de la taza se acerca a la boca mientras la base gira. El café usa una inclinación menor y un sorbo más corto. Al volver, primero se apoya el objeto y recién después `_release` abre los dedos y retira la mano.

Para rotar alrededor del borde, guardá su posición local `rim`. Si `contact` es el punto que debe ocupar en el cuarto y `rotation` es la orientación de ese instante, el origen del recipiente es `contact - rotation * rim`. Esto conserva el contacto durante toda la inclinación. Los puntos que dependen de los ojos se transforman desde la cámara activa para que el gesto funcione también mirando de costado.

## Revisar desde la cámara del juego

Con Godot y una sesión gráfica abierta, desde la raíz del proyecto:

```sh
godot --path . --audio-driver Dummy --script res://tools/preview_hand_gestures.gd
```

El resultado queda en `build/hand_gestures.png`. Las filas muestran cigarrillo, lata y taza. Las columnas muestran la subida, la pitada o el sorbo y la retirada. Cada cuadro usa los 384 × 216 píxeles del juego. Si la uña se pierde, revisá primero si se distingue el dedo que la lleva. Si el papel parece un dedo más, girá su eje hasta que la brasa se recorte contra el fondo. Para revisar otra fase, cambiá los tiempos en `TIMES` y repetí la captura.
