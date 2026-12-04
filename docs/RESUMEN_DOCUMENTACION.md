# Resumen de la documentación — Godot 4 "Paso a paso"

Fuente: <https://docs.godotengine.org/es/4.x/getting_started/step_by_step/index.html>
y la cheat sheet de atajos <https://github.com/JamesSkemp/godot-cheat-sheets>.

Cada resumen termina con **"En el proyecto"**, que indica dónde se aplicó lo leído en *Memorama Souls*.

---

## Lección 1 — Nodos y escenas

**Nodos**
- El nodo es el bloque de construcción básico de un juego en Godot. Hay muchos tipos (`Node2D`,
  `Sprite2D`, `Camera2D`, `Timer`, `Label`, `Area2D`...), y cada uno tiene una función específica.
- Todos los nodos tienen:
  - un **nombre**,
  - **propiedades** que se pueden editar en el Inspector,
  - **callbacks** que el motor llama cada frame o en ciertos momentos (`_ready`, `_process`),
  - la posibilidad de tener **hijos**, y de extenderse con nuevas propiedades y funciones.
- Los nodos se organizan en un **árbol**. Combinando nodos sencillos se construyen comportamientos
  complejos. Por ejemplo, un personaje puede ser un `CharacterBody2D` con un `Sprite2D`, un
  `CollisionShape2D` y una `Camera2D` como hijos.

**Escenas**
- Una escena es un árbol de nodos con un **nodo raíz** único. Se guarda en disco como archivo `.tscn`.
- Una escena puede ser un personaje, un arma, un menú o un nivel completo. Se puede **ejecutar** sola
  (F6) y se puede **instanciar** dentro de otras escenas.
- El proyecto necesita una **escena principal**, que es la que se ejecuta con F5. Se define en
  *Proyecto → Configuración del Proyecto → Application → Run → Main Scene*.
- Flujo básico en el editor: crear escena → *Agregar nodo* (Ctrl+A) → configurar en el Inspector →
  guardar (Ctrl+S) → ejecutar (F6/F5).

**En el proyecto:** hay dos escenas, `main.tscn` (raíz `Main`, `Node2D`) y `card.tscn` (raíz `Card`,
`Area2D`). La escena principal se configuró como `res://scenes/main.tscn` en `project.godot`.

---

## Lección 2 — Crear instancias

- Una **instancia** es una copia de una escena colocada dentro de otra escena. Una misma escena se
  puede instanciar todas las veces que se quiera.
- Cada instancia es **independiente**: se pueden cambiar sus propiedades (por ejemplo, la posición)
  sin afectar a las demás. Las propiedades modificadas muestran un ícono para **revertir** al valor
  original.
- Si se modifica la **escena original**, todas las instancias reciben el cambio.
- Formas de instanciar:
  - **en el editor:** con el botón de cadena *Instanciar escena hija* (Ctrl+Shift+A), o arrastrando
    el `.tscn` desde el Sistema de Archivos;
  - **por código:** `preload("res://...tscn")` y después `instantiate()` + `add_child()`.
- **Lenguaje de diseño:** la documentación recomienda pensar el juego como un árbol de escenas que
  representan "cosas" del juego (jugador, enemigo, carta, nivel). Así cada pieza se diseña, prueba y
  corrige por separado.

**En el proyecto:** `card.tscn` es la escena reutilizable (el equivalente al "planeta" del ejemplo de
la práctica). `main.gd` la carga con `preload` y crea **16 instancias** dentro del nodo `Board`, cada
una con su propia posición y su propio `card_id`. Si se modifica `card.tscn`, cambian las 16 cartas.

---

## Lección 3 — Lenguajes de scripting

- Un **script** se adjunta a un nodo y **extiende** su comportamiento. El script hereda todas las
  funciones y propiedades del nodo (`extends Area2D`).
- Godot soporta oficialmente **GDScript** y **C#** (.NET). Mediante GDExtension también se pueden usar
  C++ y otros lenguajes.
- **GDScript** es el lenguaje integrado y el recomendado para empezar:
  - su sintaxis es parecida a Python (indentación, `func`, `var`);
  - está pensado específicamente para Godot (tipos como `Vector2` y `Color` integrados);
  - tiene **tipado opcional** (`var vidas: int = 3` o `:=`);
  - se edita y recarga desde el propio editor, sin compilar.
- **C#** conviene para proyectos grandes o equipos que ya lo conocen, pero requiere la versión .NET
  del editor.

**En el proyecto:** se usó GDScript con tipado estático. `card.gd` (`class_name Card`, `extends Area2D`)
y `main.gd` (`extends Node2D`) usan constantes, `@onready`, `match`, `Tween` y la función `_draw()`.

---

## Complemento — Usar señales

- Una **señal** es un mensaje que un nodo emite cuando le pasa algo: `pressed` de un `Button`,
  `timeout` de un `Timer`, `input_event` de un `Area2D`.
- Las señales implementan el **patrón observador**: el emisor no necesita saber quién lo escucha, y
  esto **desacopla** los nodos.
- Formas de conectarlas:
  - **en el editor:** pestaña *Nodo → Señales*, doble clic en la señal y elegir el método receptor
    (se nombra `_on_<nodo>_<señal>` por convención);
  - **por código:** `nodo.senal.connect(funcion)`.
- Se pueden crear **señales propias** con `signal nombre(parametros)` y emitirlas con
  `nombre.emit(...)`.

**En el proyecto** hay 4 conexiones (ver capturas 07, 08 y 10):

| Señal | Emisor → Receptor | Conexión |
|---|---|---|
| `input_event` | Card → `card.gd::_on_input_event` | Editor |
| `card_clicked(card)` *(propia)* | Card → `main.gd::_on_card_clicked` | Código |
| `timeout` | FlipBackTimer → `main.gd::_on_flip_back_timer_timeout` | Editor |
| `pressed` | RestartButton → `main.gd::_on_restart_button_pressed` | Editor |

---

## Atajos de teclado más usados (cheat sheet)

| Atajo | Acción |
|---|---|
| **Ctrl+S** | Guardar escena (¡siempre antes de ejecutar!) |
| **F5** | Ejecutar proyecto (escena principal) |
| **F6** | Ejecutar escena actual |
| **F8** | Detener ejecución |
| Ctrl+N | Nueva escena |
| Ctrl+A | Agregar nodo hijo |
| Ctrl+Shift+A | Instanciar escena hija |
| Ctrl+D | Duplicar nodo |
| F2 | Renombrar nodo |
| Q / W / E / S | Herramientas Seleccionar / Mover / Rotar / Escalar |
| Ctrl+F1 / F2 / F3 | Cambiar a vista 2D / 3D / Script |
| F1 | Buscar en la ayuda |

---

## Errores comunes que se evitaron

- **Guardar antes de ejecutar:** todas las escenas están guardadas en `scenes/`.
- **Coordenadas globales vs locales:** las cartas se posicionan **localmente** respecto a `Board`. Al
  mover `Board`, se mueve todo el tablero.
- **Camera2D:** `main.tscn` incluye `MainCamera`, centrada en (576, 324), la mitad de la ventana de
  1152×648.
- **Nombres descriptivos:** no hay nodos genéricos como "Node2D37". Todos tienen nombres como
  `FlipBackTimer`, `RestartButton`, `CardCollision` o `Card00`–`Card15`.
