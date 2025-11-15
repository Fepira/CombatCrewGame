# CombatCrew (Godot 4 + GDScript)

Pequeño proyecto base en Godot 4 para experimentar con combate por turnos, clases de personaje y guardado/carga de partida.

## Estructura del proyecto

- `project.godot`: configuración del proyecto (autoloads, ajustes del engine, main scene).
- `autoload/`: singletons globales cargados al iniciar el juego.
  - `globals.gd`: estado global ligero (variables compartidas).
  - `SaveManager.gd`: sistema de persistencia en `user://saves` (formato `.tres`).
- `scenes/`: escenas del juego.
  - `main.tscn`: escena principal que arranca el juego.
  - `combat_ui.tscn`: UI mínima para iniciar un combate y ver el log.
- `scripts/`: scripts del juego.
  - `main.gd`: adjunto a `main.tscn`, instancia `combat_ui.tscn` al iniciar.
  - `combat_ui.gd`: lógica de la UI de combate (botón “Combatir”, log de acciones, estado del jugador).
  - `data/`: capa de datos (entidades/recursos).
    - `Personaje.gd`: Resource con estado del personaje (nombre, nivel, clase, atributos, HP, dinero, historial).
    - `Atributos.gd`: Resource con stats (fuerza, inteligencia, agilidad, vitalidad) y `calcularHpMax()`.
    - `Historial.gd`: Resource para registrar y mostrar acciones/eventos (`acciones`, `agregarAccion`, `mostrarHistorial`).
  - `logic/`: capa de lógica (sistemas).
    - `Combate.gd`: sistema de combate; `run_combat(personaje)` devuelve `{"log": Array, "victoria": bool}`.
    - `Evolucion.gd`: lógica de subida de nivel y elección de mejoras.
  - `classes/`: clases de personaje y sus bonificaciones.
    - `ClasePersonaje.gd`: base para clases; define interfaz de bonificaciones y evolución.
    - `Guerrero.gd`, `Luchador.gd`, `Mago.gd`, `Clerigo.gd`: implementaciones de clase con bonificaciones iniciales.
- `.godot/`: cachés del editor (no necesario para ejecución).
- `.vscode/`: ajustes del editor.
- `mockup_godot.html`: referencia visual de un mockup de UI (no usado por el juego).

## Flujo principal

- `Main (main.tscn)` ejecuta `main.gd`.
- `main.gd` instancia `combat_ui.tscn` y lo añade a la escena.
- `combat_ui.gd` crea un `Personaje` por defecto, muestra sus datos y al pulsar “Combatir” usa `Combate.run_combat()` para generar un log de combate que se muestra en `RichTextLabel`.

## Persistencia (SaveManager)

- Ubicación de partidas: `user://saves/`.
- Formato: recursos `.tres` (texto) guardados con `ResourceSaver`.
- API:
  - `SaveManager.save_personaje(save_name: String, personaje: Personaje) -> bool`.
  - `SaveManager.load_personaje(save_name: String) -> Personaje | null`.
  - `SaveManager.list_saves() -> Array[String]`.
  - `SaveManager.delete_save(save_name: String) -> bool`.

Ejemplo:

```gdscript
var ok := SaveManager.save_personaje("perfil1", jugador)
var nombres := SaveManager.list_saves()
var p := SaveManager.load_personaje("perfil1")
var borrado := SaveManager.delete_save("perfil1")
```

## Convenciones de código

- Nombres de nodos: `PascalCase`.
- Archivos y símbolos (funciones, variables, señales): `snake_case`.
- Scripts por capas: `data` (entidades), `logic` (sistemas), `classes` (tipos), `ui` (interfaz).

## Cómo ejecutar

- Instala Godot 4.
- Abre la carpeta del proyecto desde el editor de Godot.
- Ejecuta el juego con F5 (o el botón “Play”).
- La escena principal (`main.tscn`) cargará la UI de combate.

## Notas

- El mockup de UI fue retirado; la UI activa es `combat_ui.tscn`.
- `Combate.run_combat` garantiza devolver siempre un diccionario con `log` y `victoria`.
- Si necesitas una UI más completa (menú, creación de personaje, historial, carga), se puede ampliar `combat_ui.tscn` o añadir nuevas escenas.