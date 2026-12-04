# Memorama Souls — Práctica 2 (Godot 4)

Juego de memorama con temática de fantasía oscura inspirada en *Dark Souls*.
Hay que encontrar las 8 parejas (16 cartas) antes de quedarse sin vidas.

## Cómo jugar
1. Abrir Godot 4.7, **Importar** y seleccionar `project.godot`.
2. Presionar **F5** (ejecutar proyecto).
3. Hacer clic en dos cartas: si son iguales se quedan boca arriba con borde dorado;
   si no, se voltean de nuevo y se pierde una vida.
4. Con 12 errores aparece **"HAS MUERTO"**; al encontrar todas las parejas aparece **"VICTORIA CONSEGUIDA"**.
5. El botón **Reiniciar** vuelve a mezclar las cartas.

## Estructura del proyecto
```
Memorama_Souls/
├── project.godot        Configuración (escena principal, tamaño de ventana, color de fondo)
├── scenes/
│   ├── main.tscn        Escena principal: cámara, tablero, temporizador y HUD
│   └── card.tscn        Escena reutilizable de una carta
├── scripts/
│   ├── main.gd          Reglas del juego (parejas, intentos, victoria/derrota)
│   └── card.gd          Comportamiento y dibujo de cada carta
└── docs/
    ├── RESUMEN_DOCUMENTACION.md   Resúmenes de la documentación "Paso a paso" + atajos
    └── capturas/                  Capturas del editor y del juego
```

## Capturas
| Juego | |
|---|---|
| ![Tablero](docs/capturas/01_tablero_inicial.png) | ![En curso](docs/capturas/02_partida_en_curso.png) |
| ![Victoria](docs/capturas/03_victoria.png) | ![Has muerto](docs/capturas/04_has_muerto.png) |

**Editor**
- [Jerarquía de `main.tscn` + Inspector de Camera2D](docs/capturas/06_editor_main_jerarquia_camera2d.png)
- [Señal `timeout` del Timer conectada](docs/capturas/07_editor_senal_timeout.png)
- [Señal `pressed` del botón conectada](docs/capturas/08_editor_senal_boton.png)
- [`card.tscn`: CollisionShape2D en el Inspector](docs/capturas/09_editor_card_collision.png)
- [`card.tscn`: señal `input_event` y señal propia `card_clicked`](docs/capturas/10_editor_card_senal_input_event.png)
- [Editor de scripts con `main.gd`](docs/capturas/11_editor_script_main.png)

## Jerarquía de nodos
**card.tscn**
```
Card (Area2D)              -> script card.gd, detecta clics y dibuja la carta
└── CardCollision (CollisionShape2D)  -> rectángulo de 90x120 para recibir el clic
```
**main.tscn**
```
Main (Node2D)              -> script main.gd
├── MainCamera (Camera2D)  -> centrada en la pantalla
├── Board (Node2D)         -> contenedor; aquí se instancian las 16 cartas
├── FlipBackTimer (Timer)  -> espera 0.9 s antes de voltear cartas incorrectas
└── HUD (CanvasLayer)      -> interfaz que no se mueve con la cámara
    ├── TitleLabel / SubtitleLabel
    ├── AttemptsLabel / PairsLabel / FailsLabel
    ├── RestartButton (Button)
    └── MessageLabel       -> "VICTORIA CONSEGUIDA" / "HAS MUERTO"
```

## Señales utilizadas
| Señal | Emisor | Receptor | Dónde se conecta |
|---|---|---|---|
| `input_event` | Card (Area2D) | `card.gd::_on_input_event` | Editor (card.tscn) |
| `card_clicked(card)` *(personalizada)* | Card | `main.gd::_on_card_clicked` | Código (`connect` al instanciar) |
| `timeout` | FlipBackTimer | `main.gd::_on_flip_back_timer_timeout` | Editor (main.tscn) |
| `pressed` | RestartButton | `main.gd::_on_restart_button_pressed` | Editor (main.tscn) |

## Elementos extra (creatividad)
- Temática Souls: hoguera, espada, escudo, frasco, calavera, anillo, sol y luna.
- Cartas dibujadas 100 % por código (`_draw()`), sin imágenes externas.
- Animación de volteo con `Tween` y destello dorado al encontrar pareja.
- Sistema de vidas con pantalla de derrota "HAS MUERTO".

## Resumen de la documentación ("Paso a paso")
> Versión completa (3 lecciones, señales, atajos y errores evitados):
> [docs/RESUMEN_DOCUMENTACION.md](docs/RESUMEN_DOCUMENTACION.md)

- **Nodos y escenas:** el nodo es el bloque básico de Godot (tiene nombre, propiedades, puede recibir
  callbacks y tener hijos). Una escena es un árbol de nodos guardado como archivo (`.tscn`) que puede
  ejecutarse o instanciarse dentro de otras escenas.
- **Crear instancias:** una escena se puede instanciar muchas veces; cada instancia es independiente,
  pero si se modifica la escena original, todas las instancias se actualizan. Así se creó la carta
  una sola vez y se repite 16 veces.
- **Lenguajes de script / GDScript:** se adjunta un script a un nodo para extender su comportamiento.
  GDScript es el lenguaje integrado, con sintaxis parecida a Python y tipado opcional.
- **Señales:** son mensajes que emite un nodo cuando ocurre algo (un botón presionado, un temporizador
  que termina). Permiten que los nodos se comuniquen sin depender directamente unos de otros.

## Preguntas de reflexión
**¿Qué diferencia hay entre un nodo y una escena?**
Un nodo es una pieza individual con una función (Timer, Label, Area2D...). Una escena es un conjunto
de nodos organizados en árbol y guardado en un archivo, que funciona como un "molde" reutilizable.

**¿Por qué es importante la jerarquía de nodos?**
Los hijos heredan la transformación del padre (posición, escala, rotación) y dependen de él: si el padre
se mueve, se escala o se elimina, los hijos también. Por ejemplo, la animación de volteo escala el
`Card` y su `CardCollision` se ajusta automáticamente.

**¿Cómo se relaciona el Inspector con el Viewport?**
El Inspector muestra y edita las propiedades del nodo seleccionado; los cambios se reflejan al instante
en el Viewport, y mover un nodo en el Viewport actualiza sus valores en el Inspector.

**¿Qué ventajas tienen las escenas reutilizables?**
Se diseña una vez y se usa muchas veces (las 16 cartas salen de `card.tscn`), cualquier corrección se
aplica a todas las instancias y el proyecto queda más ordenado y fácil de mantener.
