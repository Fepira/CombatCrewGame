extends Control

@onready var label_player: Label = $VBox/Player
@onready var button_fight: Button = $VBox/Fight
@onready var log_view: RichTextLabel = $VBox/Log

var jugador: Personaje

func _ready():
    jugador = Personaje.new()
    jugador.nombre = "Felix"
    jugador.nivel = 1
    jugador.clase = Guerrero.new()
    jugador.atributos = Atributos.new()
    jugador.historial = Historial.new()
    jugador.clase.aplicarBonificacionInicial(jugador)
    jugador.hpMax = jugador.atributos.calcularHpMax()
    jugador.hp = jugador.hpMax

    _update_player()
    button_fight.pressed.connect(Callable(self, "_on_fight"))

func _update_player() -> void:
    label_player.text = "%s (Lvl %d) HP:%d/%d" % [jugador.nombre, jugador.nivel, jugador.hp, jugador.hpMax]

func _on_fight() -> void:
    print("Combatir presionado")
    log_view.clear()
    var result: Dictionary = Combate.new().run_combat(jugador)
    for line in result.get("log", []):
        log_view.append_text(line + "\n")
    # Asegura que el RichTextLabel se desplace al final
    if log_view.scroll_active:
        log_view.scroll_to_line(log_view.get_line_count())
    _update_player()