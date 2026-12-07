# Revisión de contenido personal

Este documento reúne los textos y personajes para que Lucas los revise antes de entregar el juego. Es una copia de revisión: los cambios definitivos van en `data/game.json` o `data/level_01.json`. Las claves entre llaves se reemplazan por nombres dentro del juego.

## Personajes y referencias

| Clave | Nombre mostrado | Uso |
|---|---|---|
| `hero1` | HERNY | Protagonista |
| `hero2` | EL COMPA | Segundo jugador |
| `friend1` | PAKO | Rescate 1 |
| `friend2` | PAKO | Rescate 2 |
| `friend3` | PAKO | Rescate 3 |
| `friend4` | PAKO | Rescate 4 |
| `friend5` | PAKO | Rescate 5 |
| `npc1` | LA VECINA | Vecina |
| `npc2` | EL KIOSQUERO | Kiosquero |
| `boss_bus` | EL CHOFER | Chofer del 549 |
| `boss_final` | JONY | Jefe final |

Los cinco rehenes representan a PAKO con distintos estilos; JONY es el jefe final. El baile del festejo usa el sprite de HERNY. Revisar si esas elecciones y los nombres están bien.

## Historia

- ERA UN DÍA PERFECTO EN EL BARRIO: SE FESTEJABA EL CUMPLE DE {hero1}.
- PERO {boss_final} Y SU BANDA SE AFANARON LA TORTA Y SECUESTRARON A LOS INVITADOS.
- NADIE TOCA LA TORTA. A RECUPERARLA.

## Cuarto

**Encabezado:** EL CUARTO DE {hero1} · {clock} (reloj del cuarto; comienza a las 03:17)

**Entrada:** SÁBADO A LA NOCHE. ¿QUÉ HACEMOS?

**Acciones:**
- FUMAR UN CIGARRILLO
- TOMAR OTRO SORBO DE CERVEZA
- MIRAR VIDEOS EN LA PC
- JUGAR AL {title}

**Cigarrillo:**
- UNO SOLO Y DEJO.
- EL ÚLTIMO, EN SERIO.
- ESTE NO CUENTA.
- LA PIEZA YA PARECE UN VELATORIO.
- EL PAQUETE ESTÁ POR LA MITAD.

**Cerveza:**
- TIBIA, PERO ES MÍA.
- OTRO SORBITO.
- LA ESPUMA ES LO ÚNICO FRÍO.
- BRINDO POR NADIE.
- YA ES SOLO SALIVA CON GAS.

**PC: frases del personaje:**
- ABRO UNA PESTAÑA DE INCÓGNITO...
- SOLO POR CURIOSIDAD...
- ¡TOMÁ, OTRA VEZ POR TRABAJO!

**PC: carga:**
- BUSCANDO VIDEOS...
- CARGANDO...
- UN MOMENTO...

**PC: ventanas emergentes:**
- ¡HOLA, VECINO!
- SOLO PARA VOS
- ¡GANASTE!
- XXX GRATIS
- NO CIERRES
- ¡OTRA MÁS!
- ES UNA TRAMPA
- ¡SOCORRO!

**PC:** título «PESTAÑA DE INCÓGNITO», dirección «WWW.SOLO-POR-TRABAJO.COM.AR», ventanas «AVISO» y sello «CENSURADO».

**Otras frases del cuarto:**
- `play`: A SALVAR LA TORTA.
- `empty`: NO HAY NADA MÁS PARA FUMAR.
- `win`: GANASTE. LA CERVEZA SIGUE TIBIA.
- `lose`: OTRA PARTIDA Y A DORMIR. (MENTIRA)
- `limit`: YA FUE SUFICIENTE POR HOY.

## Diálogos del nivel

- **LA VECINA**, posición 150: ¡{hero1}! ¡SE LLEVARON TU TORTA PARA ALLÁ! → / DISPARÁ, SALTÁ Y NO TE OLVIDES LAS GRANADAS.
- **EL KIOSQUERO**, posición 1830: TE FÍO LO QUE QUIERAS, PERO RECUPERÁ ESA TORTA. / OJO CON LOS MOTOCHORROS: ¡SALTALOS!
- **LA VECINA**, posición 3720: EL CLUB ESTÁ TOMADO. ¡HAY OLOR A ASADO! / APUNTÁ PARA ARRIBA CONTRA LAS PALOMAS.
- **PAKO** (`friend1`, entrega metralla): ¡GRACIAS! TOMÁ LA METRALLA, USALA CON CARIÑO.
- **PAKO** (`friend2`, entrega escopeta): ME ATARON POR PEDIR FERNET CON MUCHO HIELO.
- **PAKO** (`friend3`, entrega chori): GUARDÉ UN CHORI. SÍ, EN EL BOLSILLO.
- **PAKO** (`friend4`, entrega canita): ESTA CAÑITA SOBRÓ DE NAVIDAD.
- **PAKO** (`friend5`, entrega metralla): ¡DALE QUE LA TORTA ESTÁ ADELANTE!

## Jefes

- **EL 549 DE {boss_bus}**: entrada «¡SIN SUBE NO VIAJA NADIE!»; derrota «FIN DEL RECORRIDO...». Cartel: «549 UNIVERSIDAD».
- **LA PARRILLA BLINDADA**: entrada «¡LA TORTA ES MÍA, PAPÁ!»; derrota «¡MI PARRILLA! ¡TENÍA TRES CUOTAS!».
- **{boss_final}**: entrada «AHORA ES PERSONAL.»; derrota «ESTÁ BIEN... FELIZ CUMPLE.».

## Festejo

**Título:** ¡FELIZ CUMPLE, {hero1}!
- {friend1}: ¡FELIZ CUMPLE, CRACK!
- {friend2}: ¿PARA CUÁNDO EL ASADO?
- {friend3}: UN AÑO MÁS VIEJO, UN AÑO MÁS MAÑOSO.
- {friend4}: TE QUEREMOS, AUNQUE NO SE NOTE.
- {friend5}: LA PRÓXIMA PONÉS VOS.
- {boss_final}: PERDÓN POR LO DE LA TORTA.

## Para revisar

- ¿Están bien los nombres, quién representa a cada personaje y los chistes?
- ¿Hay alguna frase que quieras cambiar, agregar o sacar?
- ¿El humor de la PC y el baile final te representan el regalo como querés?
- ¿Hay alguna referencia o dedicatoria personal que falte?
