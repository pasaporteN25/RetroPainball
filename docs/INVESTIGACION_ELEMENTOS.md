# Investigación: elementos de pinball que el proyecto todavía no considera

*Escrito el 1 de diciembre de 2026 sobre la rama `feature/nueva-mesa`. Es un documento de investigación y
propuesta: no cambia código ni reglas. Sirve para decidir qué piezas construir antes de la quinta mesa
(Baker Street, S-08) y qué estrenar en ella.*

Reglas del repo que atraviesan todo el documento (ver [AGENTS.md](../AGENTS.md) y
[DISENO_MESAS.md](DISENO_MESAS.md)):

- **Sin niveles de dificultad.** La complejidad crece mesa a mesa; cada mesa suma **un modo más o un eslabón más**
  que la anterior, y no se logra achicando el hueco central, los outlanes ni el salvabolas.
- **La bola tiene que durar 45–90 s** en todas las mesas (hoy el bot medio hace 11–14 s: el centro se lleva el
  95–99 % de las bolas). Toda pieza nueva se evalúa también por su efecto sobre esa meta.
- Los números van en Resources (`.tres`); cada pieza nueva lleva su test (`tests/headless/`) y entra en
  `table_random` (Q-04).

## 0. Resumen ejecutivo

1. El proyecto tiene muy bien cubierto lo **básico y lo "de agujeros"**: flippers, bumpers, slingshots, standups,
   rollovers, spinner, saucers con lock, órbitas con compuertas, skill shot, kickback, salvabolas, tilt, bola
   extra, multibola. En las cuatro mesas el campo de juego es **un solo nivel, con dos flippers abajo**.
2. Lo que **no existe en ninguna mesa** y es muy típico del pinball real: **flippers/mini-flippers superiores**,
   **mini-playfield**, **imanes** (magna-save y captura), **desviadores (diverters)**, **poste que sube y baja
   (up-post)**, **bola cautiva**, **drop targets abatibles** (hoy los "bancos" son standups que se encienden),
   **vari-target**, **rampas de verdad** (con cambio de nivel), **teleports/portales**, **bumpers o blancos
   móviles propios** (solo existe el gato que aparece y desaparece) y **modos con reloj / hurry-up / wizard mode**.
3. Lo más barato de agregar y con más impacto: **mini-flippers ligados al mismo botón** (el script `flipper.gd`
   ya lo soporta casi todo), **poste central ganado** (ataca justo el problema del centro, como premio y no como
   regalo), **banco de drop targets** y **desviador controlado por reglas**.
4. Lo que **cuesta más y tiene más riesgo**: mini-playfield propio con popper, rampas con capas de colisión
   (G-11) e imán con botón propio (un tercer botón no cabe en los dos pulgares).
5. Recomendación para Baker Street: estrenar **mini-flippers superiores + banco de drop targets (sospechosos) +
   imán "lupa"**, con **un solo eslabón nuevo** en la cadena (resolver el caso), y dejar el poste central y el
   desviador como segunda tanda (también aplicables a las cuatro mesas viejas, midiendo con el runner).

## 1. Inventario de lo que ya existe

Fuente: `scripts/table/*.gd`, `scenes/*.tscn`, `resources/rules/*.tres`, `docs/mesas/*.md` y `GameState`/`main.gd`.

### 1.1 Piezas comunes (`scenes/table_base.tscn`, heredadas por las cuatro mesas)

| Pieza | Script / nodo | Notas |
|---|---|---|
| Flippers (2) | `flipper.gd` (`AnimatableBody2D`, girado a mano en cada paso de física) | `side`, `length` (110), `rest_angle_deg`/`up_angle_deg`, `up_speed`/`down_speed` exportados; acción `flipper_left` / `flipper_right`. Buje en (214,1250) y (458,1250) |
| Bumpers (3) | `bumper.gd` (`BumperLeft/Right/Bottom`) | Mismo trío en todas las mesas (cambia la posición y el dibujo: daemons, hongos, etc.) |
| Slingshots (2) | `slingshot.gd` | Patada fija desde `table_physics.tres` |
| Guías de inlane / outlane y deflectores | `LeftInlane`, `RightInlane`, `LeftDeflector`, `RightDeflector` | Simétricos |
| Carriles de retorno e insertos | `lower_lane.gd` (`LeftReturn`, `RightReturn`, `LeftOutlane`, `RightOutlane`) | Suman al volver por el inlane |
| Lanzador con resorte | `plunger.gd` + `ShooterWall` | Mantener = cargar, soltar = disparar |
| Compuerta de una vía del carril de saque | `shooter_gate.gd` (G-02) | |
| Skill shot por potencia | `skill_shot.gd` (G-09) | Ventana `skill_min..skill_max` 0,70–0,90 |
| Kickback | `kickback.gd` (G-12) | **Solo outlane izquierdo**, 1 carga por bola |
| Salvabolas (ball save) | `main.gd` (`BALL_SAVE_TIME` = 8 s, una salvada por bola) | |
| Tilt y nudge | `tilt.gd` (G-04) + gesto de deslizar hacia arriba en `touch_controls.gd` | |
| Bola extra | `GameState.award_extra_ball()` | |
| Multiplicador de bonus y cuenta de bonus | `GameState.raise_multiplier()`, `bonus_lamps.gd` (G-07) | |
| Detector de bola trabada | `main.gd` (G-03) | Rescate automático |
| Controles táctiles | `touch_controls.gd` | Mitad izquierda = flipper izquierdo; mitad derecha = flipper derecho (o lanzador si hay bola en el carril). **Solo dos botones** |

### 1.2 Piezas propias de cada mesa

| Mesa | Piezas y mecánicas propias | Escena / reglas |
|---|---|---|
| **Kernel Panic** | Banco de 2 standups (`kernel_bank.gd` + `kernel_standup.gd`), 3 rollovers superiores que los flippers rotan (`kernel_rollovers.gd`, G-05), saucer `Fork` (`saucer.gd`, G-10), spinner `Sudo` (`spinner.gd`, G-10), guías "Boot" y "Bus". Reglas: procesos cargados → multibola `fork()` → jackpot `sudo` | `kernel_layout.tscn`, `kernel_rules.gd`, `kernel_panic.tres` |
| **20.000 Leguas** | 3 sonares (rollovers de misión, `sonar_target.gd`), Kraken (rotor/blanco, `kraken_spinner.gd`), corriente (órbita con 2 compuertas y límite de tiempo, `nautilus_current.gd`), cámara de presión (saucer con retención, `nautilus_pressure_chamber.gd`), misión de profundidad con **progreso que se guarda entre bolas** (`depth_mission.gd`) | `nautilus.tscn`, `nautilus.tres` |
| **Drácula** | Banco de 3 murciélagos (standups con estado, `dracula_bat.gd`), órbita Carfax por etapas (`dracula_carfax.gd`), ataúd (saucer + **lock**, `dracula_coffin.gd`), retrato (blanco grande que paga el jackpot), multibola "Medianoche" | `dracula.tscn`, `dracula_rules.gd`, `dracula.tres` |
| **Alicia** | Banco de 4 naipes (`alice_playing_card.gd`), **estado de tamaño** (BEBÉ-ME / CÓMEME, cambia las reglas), **gato de Cheshire que aparece y desaparece** (blanco temporizado), madriguera (saucer + lock condicionado a CHICA), tetera (jackpot), multibola "Té Loco" | `alicia.tscn`, `alice_rules.gd`, `alicia.tres` |

### 1.3 Matriz de tipos de pieza por mesa

Referencia: `X` = existe, `·` = no existe. "Base" = viene de `table_base.tscn`.

| Tipo de pieza / mecánica | Kernel Panic | 20.000 Leguas | Drácula | Alicia |
|---|:---:|:---:|:---:|:---:|
| Flippers inferiores (2) | X | X | X | X |
| **Flippers superiores / mini-flippers** | · | · | · | · |
| Pop bumpers (3, base) | X | X | X | X |
| Slingshots | X | X | X | X |
| Standup targets (fijos) | X (2) | X (sonares son rollovers; kraken es blanco) | X (3 murciélagos) | X (4 naipes + 2 de tamaño) |
| **Drop targets abatibles (que bajan)** | · | · | · | · |
| Rollovers / carriles superiores | X (3, con rotación) | X (sonares) | · | · |
| Carriles de retorno, inlane/outlane | X (base) | X | X | X |
| Spinner | X (`Sudo`) | X (el Kraken gira, pero es un rotor/blanco) | · | · |
| Saucer / kicker (retiene y devuelve) | X (`Fork`) | X (cámara) | X (ataúd) | X (madriguera) |
| Lock (bolas retenidas hasta multibola) | · (el saucer lanza `fork()`) | · | X (virtual, 2 bolas) | X (virtual, 2 bolas) |
| Multibola | X | X | X | X |
| Órbita / loop con compuertas y reloj | · | X (corriente) | X (Carfax) | · |
| Rampa con cambio de nivel real | · | · | · | · |
| Skill shot | X (base) | X | X | X |
| Kickback (solo izquierdo) | X | X | X | X |
| Salvabolas (8 s, una vez) | X | X | X | X |
| Multiplicador de bonus / bola extra | X | X | X | X |
| Tilt / nudge | X | X | X | X |
| Blanco temporizado (aparece/desaparece) | · | · | · | X (gato) |
| **Estado que cambia las reglas** | procesos | profundidad | encierros | tamaño |
| Progreso entre bolas | · | X | parcial | parcial |
| **Imanes** (magna-save / captura) | · | · | · | · |
| **Desviadores (diverters)** | · | · | · | · |
| **Poste que sube y baja (up-post)** | · | · | · | · |
| **Bola cautiva** | · | · | · | · |
| **Vari-target** | · | · | · | · |
| **Mini-playfield / popper** | · | · | · | · |
| **Teleport / portal** | · | · | · | · |
| **Bumpers o blancos móviles / "toy" con movimiento propio** | · | parcial (corriente) | · | parcial (gato) |
| **Modo con reloj / hurry-up / combos / wizard mode** | · | · | · | · |
| Autolanzador / segundo lanzador | · | · | · | · |

> Nota sobre drop targets: el backlog (G-06) los menciona, pero en `scripts/table/` no hay un script de drop target
> que baje bajo el campo; los "bancos" (`kernel_bank.gd`, murciélagos, naipes) son standups que quedan
> **encendidos** y se reinician. Es una diferencia real con el pinball físico (el drop target se hunde y el banco se
> "levanta" de golpe al completarse).

## 2. Catálogo de elementos de pinball real y digital

### 2.1 Cómo se evaluó

- **Viabilidad** en este proyecto: 2D top-down con `RigidBody2D` para la bola (radio 16 px), campo ~640×1300,
  física a 240 ticks, flippers `AnimatableBody2D` girados a mano, y **controles de dos pulgares** (dos zonas
  táctiles: izquierda y derecha; la derecha se vuelve lanzador con la bola en el carril). Un elemento que pida un
  tercer botón se marca **Botón**; la solución por defecto es **ligarlo a un botón existente** (como hacen los
  flippers superiores de las máquinas reales, que comparten botón con el de abajo del mismo lado) o hacerlo
  **automático** (se activa por reglas).
- **Esfuerzo:** S (≤ 1 día: una escena/script chico + test), M (2–4 días: pieza nueva + reglas + tests + arte),
  L (≥ 1 semana: toca física o capas, o más de una pieza coordinada).
- **Riesgos** típicos: bola trabada (rincón sin salida), física inestable (túnel a 240 ticks con piezas que se
  mueven), legibilidad en pantalla de teléfono (la bola mide 32 px sobre ~640: un objeto de menos de ~40 px de
  ancho se pierde).
- Los ejemplos de máquinas marcados con **(web)** se verificaron en las fuentes de la sección 7; los marcados con
  **(memoria)** son conocimiento general del autor y conviene confirmarlos en IPDB/Pinside antes de citarlos.

### 2.2 Elementos de flippers y control de la bola

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa que mejor encaja |
|---|---|---|---|---|:---:|---|---|
| **Flipper superior / secundario** | Un tercer (o cuarto) flipper en el campo alto, a menudo en una zona separada, que dispara a blancos o rampas que el flipper de abajo no alcanza | Godzilla (Stern) tiene un flipper superior izquierdo "flotante" **(web)**; Haunted House (Gottlieb) con mini campo superior y sus propios flippers **(web)**; Black Knight / Black Knight 2000 **(memoria)** | Segunda zona de juego: la bola deja de ser "bajar y volver a subir"; más tiempo de bola; tiros de precisión a objetivos altos | **Alta.** `flipper.gd` ya exporta `side`, `length`, ángulos y velocidades; se instancia otra vez con otra posición y la misma acción (`flipper_left` o `flipper_right`). **Ligado al botón del mismo lado** (no hace falta botón nuevo). Largo recomendado 70–85 px (más corto que los 110 de abajo) para que se lea y deje pasar la bola | M | Bola que queda en un cuenco entre el flipper superior y la pared (hace falta salida/kickout); hueco entre el flipper alto y las paredes (bola 32 px); si pisan los dos flippers a la vez, la bola puede ir "ping-pong" arriba; legibilidad de un flipper pequeño | **Baker Street** (ver §5) |
| **Mini-flipper (flipper chico)** | Flipper de 50–70 px dentro de una zona cerrada o de un "carril de tiro" | Pinball FX: mini-mesas con flippers propios **(web, parcial)** | Pieza con identidad (una "trampa" o puzle) | **Media-alta.** Igual que el superior pero la zona cerrada necesita un cierre (compuerta de una vía) | M | Idem; bola trabada si la zona no tiene salida garantizada | Baker (cámara de pruebas), Alicia (si se retoma) |
| **Flippers invertidos o cruzados** | Flippers que giran al revés o se cruzan (campo en espejo) | Digitales (Zen/Pinball FX) y algunas mesas modernas **(memoria)** | Sorpresa; modo puntual | **Media.** Es cambiar el signo del ángulo en `flipper.gd`, pero confunde al jugador y a los dos pulgares | S | Confusión de controles ("¿por qué se mueve al revés?"); no sirve como pieza permanente | Alicia (modo "espejo", no una mesa) |
| **Cuna / trampa (trap) y cradle** | Capturar la bola contra el flipper levantado | Técnica general **(web: Lysator)** | Habilidad | **Ya existe** (la fricción del flipper `flipper_friction` 0,8 lo permite) | – | – | – |
| **Lane change (cambio de carril)** | Cambiar cuál de los carriles está encendido con el flipper | **(web: Lysator)** | Táctica en bola abajo | **Ya existe** en Kernel Panic (`kernel_rollovers.gd`: los flippers rotan los encendidos) | – | – | Se puede extender a las otras mesas (S) |
| **Magna-save** | Imán sobre el inlane/outlane que el jugador activa con un botón para "agarrar" una bola que iba al outlane | **(web: Lysator, Wikipedia)**; Stern lo usa de forma moderna **(memoria)** | Protección con habilidad; contrapesa el outlane que el kickback izquierdo no cubre | **Media.** Física: `Area2D` + fuerza hacia un punto. Control: **Botón** (no hay tercer botón). Alternativa viable: **automático**, premio encendido por reglas (lo vuelve un "kickback derecho ganado") | M | Pegarse la bola en el imán; sostener demasiado tiempo = bola quieta (hay detector G-03, pero hay que apagar el imán por tiempo); legibilidad: marcar con una lámpara y un halo | **Todas** (como kickback derecho ganado), y estreno natural en Baker |

### 2.3 Imanes y control activo de la bola

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa que mejor encaja |
|---|---|---|---|---|:---:|---|---|
| **Imán de captura (hold / throw)** | Imán que retiene la bola un momento (y la suelta con efecto: dramático, anticipa el tiro) | Patentes de imanes que "arrastran" o "suspenden" la bola **(web: Google Patents)**; Theatre of Magic, Pinbot **(memoria)** | Pausa dramática; "examinar" la bola; sirve de **cerradura** sin lock | **Alta.** Es un saucer con fuerza: ya tenemos `saucer.gd` (retiene y devuelve con impulso). Se puede reutilizar casi todo; solo cambia el modo de retención (tracción en vez de agujero) | S/M | Bola que "se queda" tocando el imán (apagar por tiempo); bola que rebota alrededor sin entrar | **Baker Street** ("la lupa examina la bola"), Kernel (`Fork`) |
| **Imán de empuje / ball-walker / carrier** | Imán que mueve la bola por el campo (ball-walker, carrier) | Patentes **(web)** | Movimiento autónomo; no exige tiro | **Baja.** Rompe la física (la bola "se va sola"), es complejo y poco legible | L | Física inestable, bola trabada | No recomendado |
| **Bola magnética / "ball-on-magnet" visual** | Una bola sujeta a un imán en un toy y se lanza | Funhouse/Addams **(memoria)** | Espectáculo | **Baja.** | L | – | – |

### 2.4 Desvío, bloqueo y rutas

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa |
|---|---|---|---|---|:---:|---|---|
| **Desviador (diverter)** | Compuerta que **cambia** a dónde va la bola (puerta bi-estable) | **(web: Lysator, patentes)**; casi todas las mesas con rampas **(memoria)** | **Complejidad sin sumar piezas**: la misma entrada da dos rutas y el estado de reglas elige cuál. Permite "dirigir" la bola a un objetivo encendido | **Alta.** Un `AnimatableBody2D`/`StaticBody2D` que alterna colisión o ángulo por señal de las reglas; con tiempos largos (≥ 0,2 s) no hay problema de túnel a 240 ticks | M | Bola que queda "sobre" la compuerta en el momento en que cambia (poner la compuerta en un tramo donde la bola no se frena); legibilidad: luz que marca la ruta activa | Baker (callejón/niebla), Drácula (Carfax) |
| **Compuerta de una vía (one-way / rollunder)** | Deja pasar en un solo sentido | **(web: Wikipedia, "rollunder")** | Mantiene la bola en un nivel | **Ya existe** (`shooter_gate.gd`, y las compuertas de las órbitas) | – | – | – |
| **Poste que sube y baja (up-post / magic post)** | Poste que sube entre los flippers y tapa el hueco central (o entre outlane e inlane) | **(web: Wikipedia, "up-post / magic post")** | **Protección ganada**: reduce el 95–99 % de pérdidas por el centro **sin** achicar el hueco permanentemente. Encaja con "salvabolas que se recarga con un objetivo" (§3.7 de DISENO_MESAS) | **Alta.** Un `StaticBody2D` con la colisión que se activa 5–10 s (animado con tween); sin pieza móvil real en el paso de física | S | Bola que se apoya **sobre** el poste (forma redondeada para que ruede); medirlo con el runner para no volver la bola demasiado larga (>90 s); legibilidad: tiene que verse levantado y con lámpara | **Todas** (premio de misión); estreno en Baker |
| **Bumpers móviles** | Bumper que se mueve (rieles, giro) | Pinballs digitales **(memoria)** | Habilidad: el blanco se mueve | **Media.** Un `AnimatableBody2D` en movimiento lento | M | Atrapar la bola contra pared (necesita separación); el bot de playtest no lo lee | Alicia (más) / Baker |
| **Blancos móviles (moving targets) / toy que se mueve** | Blanco que desliza, gira o sube | Medieval Madness (catapulta/castillo) **(memoria)**; Attack from Mars (Martianos) **(memoria)** | Identidad temática; espectáculo | **Media.** Como el gato de Cheshire, pero con movimiento; cuidar tweens y colisión | M | Aprisionar la bola; el tiempo de colisión debe ser claro | Baker (el "Moriarty" que cruza) |

### 2.5 Retención, locks y agujeros

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa |
|---|---|---|---|---|:---:|---|---|
| **Saucer / kickout hole** | Agujero que retiene y devuelve | **(web: Wikipedia, "kickout hole")** | – | **Ya existe** (`saucer.gd`, ataúd, madriguera, cámara) | – | – | – |
| **Gobble hole** | Agujero que **termina la bola** (o el juego) si cae; a veces se enciende como premio/especial | **(web: Wikipedia)** | Riesgo-recompensa: "si lo prendés, apuntá a ese agujero; si no, cuidado" | **Alta.** Un `Area2D` que dispara `lose_ball` o paga un premio grande según el estado | S | El jugador puede sentirlo injusto; hay que dejarlo siempre **muy** claro | Baker (la "Trampa del Támesis") o Drácula |
| **Popper (VUK)** | Dispara la bola hacia arriba y la deja en otro nivel o zona | **(web: Wikipedia, "Popper (VUK)")** | Sirve para entrar al **mini-playfield** | **Media.** En 2D: teleport interno con velocidad y cambio de capa de colisión (el mismo mecanismo que G-11) | M/L | Pérdida de la bola en la transición; estado de capas | Baker (mini-playfield) |
| **Lock físico (con lift)** | Bolas trabadas visibles, que luego se liberan; a veces elevador | **(web: Wikipedia, "lock")** | Lectura visual de "cuántas bolas hay" | **Ya existe** como lock virtual (Drácula, Alicia). Subir de nivel: un **lock visible** con dibujo (cada bola guardada se dibuja) | S/M | – | Baker |
| **Auto-plunger / segundo lanzador** | Lanzador automático (para multibola o skill shot) | **(web: Lysator)** | Multibola más fluida; segundo carril | **Media.** Hoy la multibola reentra por el carril; un auto-plunger sería una pieza de reglas | S | – | Cualquiera |

### 2.6 Blancos y bancos

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa |
|---|---|---|---|---|:---:|---|---|
| **Banco de drop targets** | Blancos que **bajan** al golpearlos; al bajar todos, el banco se **levanta** (premio) | **(web: Lysator, "se hunde bajo el campo")**; casi todos los bancos Williams **(memoria)** | Lectura visual clara ("quedan 2 de pie"), premio y reinicio; **sirve para "sospechosos" o "pistas"** | **Alta.** Hoy hay standups que se encienden; un drop target es un `StaticBody2D` que alterna colisión + dibujo. La física es trivial | S/M | **La bola puede quedar "encima" del drop target** si no se apaga la colisión al bajar (se baja con la colisión desactivada); también hay que decidir qué pasa con la bola sobre el blanco que sube | **Baker** (sospechosos), Drácula (retratos) |
| **Vari-target** | Blanco que **cede** más o menos según la fuerza del golpe y paga distinto | **(web: Wikipedia: "variable amount ... puntos")** | Habilidad "de fuerza"; premio por golpe duro | **Media.** En 2D es un blanco con retroceso y puntos por velocidad de la bola (`ball.linear_velocity`) | S/M | Que se lea que "pegaste más fuerte"; el bot no lo aprovecha | Kernel / Baker |
| **Stand-up con tapa (shield / cubierto)** | Blanco que solo está **accesible** cuando una tapa se abre | **(memoria)** | Objetivos condicionales (encaja con "estado que cambia las reglas") | **Alta.** Es un standup con una compuerta animada | S | – | Baker (la "pista" detrás de la niebla) |
| **Standup/targets fijos** | Blanco de contacto | – | – | **Ya existe** | – | – | – |
| **Bola cautiva (captive ball)** | Bola que no sale de una zona; la bola libre la golpea y ella pega a un blanco | **(web: Lysator, Wikipedia; patente)** | Tiro de precisión; "mini-pinball" dentro del pinball; carga una misión | **Alta.** Un `RigidBody2D` en un cuenco/carril cerrado con un interruptor (`Area2D`) al final; hay que cuidar que no escape | S/M | Bola cautiva que sale del carril (usar colisión doble o `Area2D` que la devuelve); legibilidad (tiene que parecer otra bola) | Baker (Watson / Moriarty), Alicia |
| **Ruleta / rueda de premios** | Un disco que gira y marca un premio al azar | EM y pinballs digitales **(memoria)** | Variedad (premio misterioso); encaja con "premio sorpresa" | **Alta** como regla (no hace falta pieza física: se dibuja en el HUD). Si es un toy físico: **media** | S/M | Azar demasiado grande (el diseño pide habilidad) | Alicia, Baker |

### 2.7 Rampas, órbitas y niveles

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Riesgos | Mesa |
|---|---|---|---|---|:---:|---|---|
| **Rampa** | Plano inclinado que sube a otro nivel o conecta con un habitrail | **(web: Wikipedia, "ramp / habitrail")** | Tiro de premio claro, combos | **Media-baja.** Hay que cambiar capas de colisión de la bola (G-11 del backlog) y dibujar por encima del resto | L | Bola que "cae" al nivel equivocado; rendering con z-index; bola sin salida | Baker (puente / escalera) |
| **Habitrail / wireform** | Riel de alambre por el que rueda la bola | **(web)** | Espectáculo | **Media.** En 2D es un carril con compuertas (como Carfax y la corriente) | M | – | Ya hay órbitas; un habitrail es lo mismo con otro dibujo |
| **Loop / órbita** | Camino por el borde que devuelve la bola por otro carril | **(web: Wikipedia, "loop (orbit)")** | Combos, tiros repetibles | **Ya existe** (Carfax, corriente) con compuertas y reloj | – | – | – |
| **Mini-playfield** | Segundo campo (superior o lateral) con su propio juego, a veces con flippers o sin ellos (pachinko) | **(web: Haunted House; System Shock en Pinball FX con una terminal "Cyberspace"; mini-mesa en Pinball FX2)** | Variedad máxima: "otro juego" dentro de la mesa; modo especial | **Media-baja.** En 2D: una región cerrada del mismo campo con su propia geometría. Alternativa **barata**: un sub-nivel (otro `TileMap`/zona) accesible por un popper que cambia el campo visible | L | Cámara y escala (hoy el campo es de una sola pieza); bola atrapada en la zona; coste de arte | Baker (la "Sala de Pruebas") |
| **Spinning disc / turntable** | Disco que gira y lleva la bola | **(memoria)** | Física caótica y fácil de leer | **Media.** `AnimatableBody2D` con giro a velocidad constante; el rozamiento mueve la bola | M | Física inestable (la bola "sale volando" con velocidad tangencial); el disco debe quedar lejos de los flippers | Kernel Panic (disco duro), Baker |
| **Teleport / portal** | La bola entra por un lado y sale por otro (digital) | Pinball FX, Zen **(memoria)** | Rompe la geometría ("atajos" y puzles); fácil de entender | **Alta.** `Area2D` + reposicionar la bola con velocidad conservada; antibucle por unos segundos | S | Bucles infinitos (poner "recarga" de 1 s) | Alicia (madriguera → otro lado), Baker (Underground) |
| **Bash toy / toy temático móvil** | Un objeto (a veces golpeable) que se mueve al jugar | **(web: Wikipedia, "toy")**; Medieval Madness, Attack from Mars **(memoria)** | Identidad y "jugo" | **Media.** Piezas animadas que se golpean (`StaticBody2D` + tween) | M | Colisión mientras se mueve; arte | Baker |

### 2.8 Reglas y mecánicas "invisibles" (no son piezas, pero faltan)

| Elemento | Qué es | Ejemplos | Qué aporta | Viabilidad aquí | Esf. | Mesa |
|---|---|---|---|---|:---:|---|
| **Modo con reloj / hurry-up** | Un valor que baja mientras corre el tiempo; cobrar antes de que llegue a cero | Casi todas las mesas modernas **(memoria)** | Un **modo más** sin multibola; encaja con §2.2 y §3.1 de DISENO_MESAS | **Alta** (reglas puras) | S | Baker (cada pista tiene su cuenta regresiva) |
| **Combos (tiros encadenados)** | Pagar más al encadenar dos tiros rápido | Digitales y modernas **(memoria)** | Habilidad | **Media** (hay que medir el tiempo entre compuertas, como Carfax) | S | Todas |
| **Wizard mode** | Modo final que se desbloquea completando todo | **(web: Wikipedia "Wizard mode")** | Meta a largo plazo | **Alta** (reglas) | M | Baker (el caso resuelto) |
| **Mystery / premio sorpresa** | Un premio aleatorio con lista (bola extra, bonus, kickback) | **(memoria)** | "Jugo"; mitiga la dificultad sin niveles | **Alta** | S | Alicia / Baker |
| **Progreso entre bolas / bola de misión** | Guardar el avance de misión | Ya existe en 20.000 Leguas | – | – | – | – |
| **EM clásicas: bonus 1–10 000, lámparas de insertos, reels** | Puntajes que se acumulan y se cuentan al perder la bola | **(memoria, EM)** | Estética retro | **Ya existe** (bonus_lamps, multiplicador) | – | – |

## 3. Qué de todo esto choca con los controles de dos pulgares

| Problema | Elementos afectados | Solución recomendada |
|---|---|---|
| No hay un tercer botón | Magna-save, "flipper cautivo", "tirar de un imán", "soltar la bola" | **Ligar al botón del mismo lado** (flippers superiores) o **automatizar** por reglas (imán de captura, magna-save "ganado") |
| Pulgar derecho ocupado con el lanzador en el saque | Segundo lanzador / auto-plunger | Solo lanzar con el botón existente; usar auto-plunger por reglas |
| Dos pulgares a la vez ya son los flippers | Cualquier pieza que pida "mantener" | Evitar mantener; usar pulsos cortos o automático |
| Nudge ya usa el gesto de deslizar hacia arriba | Imanes que dependan de un gesto | No sumar gestos nuevos (hay que cuidar la confusión con el nudge) |

## 4. Gaps priorizados

Criterio: impacto en la partida (duración de bola, complejidad creciente, identidad de mesa), costo, riesgo y
encaje con las reglas del repo.

| Prioridad | Elemento | Por qué | Esf. | Riesgo | ¿Estreno en la mesa nueva? |
|---|---|---|:---:|---|---|
| **Alta** | **Mini-flippers / flippers superiores (ligados al botón del lado)** | Es lo que Lucas recordó: segunda zona de juego, más tiempo de bola, nueva clase de tiros. `flipper.gd` ya lo soporta casi todo | M | Medio (bola atrapada, hueco entre piezas) | **Sí** |
| **Alta** | **Poste central (up-post) ganado** | Ataca el problema número uno del documento de diseño (95–99 % de pérdidas por el centro) como **premio**, no como regalo; no toca la geometría base | S | Bajo-medio (bola sobre el poste) | **Sí** (y probar en las cuatro mesas viejas) |
| **Alta** | **Banco de drop targets (bajan y se levantan)** | Cierra el hueco entre el backlog (G-06) y lo que hay; sirve para "sospechosos/pistas" | S/M | Bajo | **Sí** |
| **Alta** | **Desviador controlado por reglas** | Complejidad sin piezas extra: una entrada, dos rutas | M | Medio | Segunda tanda |
| **Media** | **Imán de captura ("lupa")** y **magna-save automático** | Pausa dramática y protección derecha; empareja el outlane derecho (hoy el kickback es solo izquierdo) | M | Medio (física, bola pegada) | **Sí** (lupa) |
| **Media** | **Bola cautiva** | Pieza con carácter; carga misiones | S/M | Bajo-medio | Segunda tanda |
| **Media** | **Modo con reloj / hurry-up / combos** (reglas) | Es "un modo más" sin sumar multibola | S | Bajo | **Sí** |
| **Media** | **Teleport / portal** | Barato y legible; abre puzles | S | Bajo (bucles) | Opcional |
| **Baja** | Gobble hole con premio | Riesgo-recompensa, puede percibirse injusto | S | Medio | No |
| **Baja** | Vari-target, stand-up con tapa | Detalle de habilidad | S | Bajo | No |
| **Baja** | Rampas con capas (G-11), mini-playfield con popper, spinning disc | Mucho costo; riesgo de física/capas | L | Alto | No (mesa 6+) |
| **No** | Imán de empuje/ball-walker, flippers invertidos permanentes | Rompen la física o los controles | – | Alto | No |

### Recomendación: las primeras 8 piezas a construir (en orden)

1. **Mini-flipper superior ligado al botón del lado** (`flipper.gd` reutilizado, 70–85 px). Probarlo primero en una
   escena de prueba con `table_random` (Q-04) antes de integrarlo a Baker.
2. **Banco de drop targets** (`drop_target.gd` + banco): ya hay `kernel_bank.gd` como modelo de lógica de banco.
3. **Poste central ganado** (S): premio de misión; medirlo con `./tools/playtest.sh` antes/después y no pasar los
   90 s por bola.
4. **Imán "lupa" de captura** (aprovecha `saucer.gd`): retiene 1–1,5 s, lee la pista y suelta con una dirección.
5. **Desviador por reglas** (M).
6. **Bola cautiva** (S/M).
7. **Hurry-up / modo con reloj** (reglas puras).
8. **Teleport** (S) como atajo y para puzles.

Un cuidado general: **no sumar los 8 en la mesa 5**. La regla de diseño es *un eslabón nuevo por mesa*
(DISENO_MESAS §3). Baker Street estrena las piezas 1, 2 y 4 más el modo con reloj (7); el resto va a la mesa 6 o
se prueba como retrofit en las cuatro anteriores.

## 5. Propuestas de layout para la mesa 5 (Baker Street)

Ideas a nivel de concepto. Todas respetan: complejidad por encima de Alicia (que ya tiene estado de tamaño, gato
temporizado y una cadena de 12 pasos), **un solo eslabón nuevo** en la cadena principal, y una bola de 45–90 s.

### Concepto A. "El expediente de 221B" (mini-flippers + sospechosos)

- **Cadena principal:** 4 sospechosos en un banco de drop targets → al bajar uno se descarta; el último que
  queda es el culpable → "acusar" apuntando al saucer "Scotland Yard" (con lock) → multibola "Persecución".
- **Piezas nuevas:** banco de drop targets (sospechosos), **mini-flipper superior derecho** (la "Sala de Evidencia")
  que apunta al saucer.
- **Lo que suma frente a Alicia:** un *eslabón* (descartar sospechosos) y un *modo con reloj* (cuando queda un
  sospechoso, 30 s para acusarlo).
- **Riesgo:** el mini-flipper superior necesita salida para la bola; poner un kickout.

### Concepto B. "La niebla de Londres" (lupa e imán + desviador)

- **Idea:** la niebla **tapa** parte del campo (visual: se levanta con lámparas y blancos); la **lupa** es un imán
  que retiene la bola 1 s bajo un círculo y **revela** la pista de ese blanco (estado "revelado" que cambia el puntaje
  del blanco, como el tamaño de Alicia).
- **Cadena principal:** tres pistas (huella, carta, anillo) → cada una exige pasar por la lupa antes de golpear el
  blanco → desviador "Callejón" que cambia la ruta de la órbita Támesis según la pista → jackpot "Caso resuelto".
- **Piezas nuevas:** imán lupa, desviador de ruta, posible **poste central** como premio.
- **Riesgo:** legibilidad (la niebla no puede ocultar bola ni flippers; la niebla es **solo decorativa/de
  información**, nunca una zona donde la bola "desaparezca").

### Concepto C. "Moriarty" (bola cautiva + mini-flipper)

- **Idea:** una **bola cautiva** (Moriarty) en un carril a la izquierda y un **mini-flipper superior** a la derecha
  (Holmes). Golpear a Moriarty con la bola libre carga una barra; cada tiro del mini-flipper al saucer central
  "acusa". El tercer acierto abre el modo final (las Cataratas de Reichenbach, un hurry-up con reloj).
- **Piezas nuevas:** bola cautiva, mini-flipper, hurry-up.
- **Lo que suma frente a Alicia:** un *modo nuevo* (Reichenbach) con reloj, más un puzle de precisión.
- **Riesgo:** la bola cautiva que se escapa del carril (doble colisión + `Area2D` de rescate) y el costo de arte.

**Recomendación:** empezar por el **Concepto A** (la mejor relación entre costo y claridad), sumarle del B la **lupa
de captura** como segundo eslabón opcional, y guardar el C para después de medir con el runner.

## 6. Checklist de prueba antes de aceptar cualquier pieza nueva

Reglas heredadas de DISENO_MESAS §5, aplicadas a esta lista:

- [ ] **0 bolas escapadas, 0 trabadas sin rescate** con los cuatro bots (500 bolas por bot).
- [ ] Test headless propio de la pieza y entrada en `table_random` y `table_rules`.
- [ ] Duración media de la bola dentro de 45–90 s (hoy 11–14 s: la pieza no debe depender de eso).
- [ ] Pasa en pantalla de teléfono: se lee a 40 px o más y no tapa la bola.
- [ ] Sus números van en `resources/rules/<mesa>.tres` o `table_physics.tres`.
- [ ] Una pieza que dependa de "apuntar" se valida con el bot con puntería (`feature/playtest-bot-aim`).

## 7. Fuentes

Fuentes consultadas **en la web** durante esta investigación:

| Fuente | Qué se tomó |
|---|---|
| [Glossary of pinball terms (Wikipedia)](https://en.wikipedia.org/wiki/Glossary_of_pinball_terms) | Definiciones de popper (VUK), vari-target, up-post / magic post, captive ball, toy, lock, kickout hole, scoop/saucer, gobble hole, ramp, habitrail, loop (orbit), rollover, rollunder, magna-save |
| [A Pinball Glossary (Lysator, Universidad de Linköping)](https://www.lysator.liu.se/pinball/glossary/) | Magnasave, autoplunger, diverter, captive ball, drop target, lane change, trap, kickout |
| Búsqueda de glosario y patentes (Google Patents, [US4981298](https://patents.google.com/patent/US4981298), [US5507488](https://patents.google.com/patent/US5507488), [US5415402](https://patents.google.com/patent/US5415402), [US9561429](https://patents.google.com/patent/US9561429), [US5580052](https://patents.google.com/patent/US5580052)) | Diverters, imanes que arrastran o suspenden la bola, ball-walker |
| Pinside / Kineticist (resultados de búsqueda sobre flippers superiores) | Godzilla (Stern) con flipper superior izquierdo flotante y "Magna-Grab"; Haunted House (Gottlieb) con mini-campo superior con flippers propios |
| [Pro Pinball: Timeshock! (Wikipedia)](https://en.wikipedia.org/wiki/Pro_Pinball:_Timeshock!) | Reglas complejas, cuatro zonas de tiempo, salvabolas en el drenaje |
| Pinball FX (Epic Store: System Shock Pinball, Wikiwand: lista de mesas de Pinball FX) | Mini-playfield "Cyberspace Terminal"; mini-mesa que aparece al abrirse un panel |
| [Wizard mode (Wikiwand)](https://www.wikiwand.com/en/articles/Wizard_mode) | Modo final que se desbloquea completando todo |

**Aclaraciones honestas:**

- Los resultados de la búsqueda **no confirmaron** detalles de mesas como Black Knight 2000, Twilight Zone, Medieval
  Madness o Attack from Mars; esos ejemplos están marcados **(memoria)** y hay que verificarlos en IPDB/Pinside antes
  de citarlos en un documento público. Tampoco encontré en la web una descripción específica de los flippers
  superiores de Pinball Fantasies ni de Pro Pinball: no los cito.
- Los términos "mini-playfield" y "upper flipper" no figuran en las definiciones de Wikipedia ni de Lysator; la
  evidencia viene de reseñas de máquinas concretas (Godzilla, Haunted House) y de Pinball FX.
- Las estimaciones de viabilidad y esfuerzo (S/M/L) son del autor a partir del código actual (`flipper.gd`,
  `saucer.gd`, `kernel_bank.gd`, `touch_controls.gd`), sin prototipos; hay que confirmarlas con una prueba corta.
- Lo visto en el repo se verificó leyendo `scripts/table/*.gd`, `scenes/*.tscn`, `resources/rules/*.tres`,
  `docs/BACKLOG.md`, `docs/DISENO_MESAS.md` y `docs/mesas/*.md` en la rama `feature/nueva-mesa`.
