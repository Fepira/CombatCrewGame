extends Control

@onready var name_input: LineEdit = $VBox/Setup/NameRow/NameInput
@onready var class_select: OptionButton = $VBox/Setup/ClassRow/ClassSelect
@onready var button_create: Button = $VBox/Setup/Create

@onready var info_label: Label = $VBox/Info
@onready var stats_f: Label = $VBox/Stats/Fuerza
@onready var stats_i: Label = $VBox/Stats/Inteligencia
@onready var stats_a: Label = $VBox/Stats/Agilidad
@onready var stats_v: Label = $VBox/Stats/Vitalidad
@onready var evo_container: HBoxContainer = $VBox/Evolution
@onready var evo_select: OptionButton = $VBox/Evolution/EvoSelect
@onready var evo_apply: Button = $VBox/Evolution/ApplyEvo
@onready var button_fight: Button = $VBox/Actions/Fight
@onready var button_next: Button = $VBox/Actions/NextFight
@onready var button_heal: Button = $VBox/Actions/Heal
@onready var button_retire: Button = $VBox/Actions/Retire
@onready var button_quit: Button = $VBox/Actions/Quit
@onready var log_view: RichTextLabel = $VBox/Log
@onready var save_name: LineEdit = $VBox/Saves/SaveRow/SaveName
@onready var save_btn: Button = $VBox/Saves/SaveRow/SaveBtn
@onready var load_select: OptionButton = $VBox/Saves/LoadRow/LoadSelect
@onready var load_btn: Button = $VBox/Saves/LoadRow/LoadBtn
@onready var refresh_btn: Button = $VBox/Saves/LoadRow/RefreshBtn
@onready var delete_btn: Button = $VBox/Saves/LoadRow/DeleteBtn
@onready var saved_info: Label = $VBox/Saves/SavedInfo
@onready var history_tabs: TabContainer = $VBox/HistoryTabs

@onready var player_sprite: Sprite2D = $PlayerSprite
@onready var enemy_sprite: Sprite2D = $EnemySprite
@onready var full_history_log: RichTextLabel = $VBox/HistoryTabs/Resumen/FullHistoryLog
@onready var enemy_info_summary: Label = $VBox/EnemyInfoSummary
@onready var player_actions_log: RichTextLabel = $VBox/HistoryTabs/Acciones/PlayerActionsLog
@onready var enemy_actions_log: RichTextLabel = $VBox/HistoryTabs/Acciones/EnemyActionsLog
@onready var player_damage_label: Label = $VBox/HistoryTabs/Acciones/PlayerDamageLabel
@onready var enemy_damage_label: Label = $VBox/HistoryTabs/Acciones/EnemyDamageLabel

# Panel de estadísticas del enemigo
@onready var enemy_title: Label = $EnemyStats/EnemyTitle
@onready var enemy_info: Label = $EnemyStats/EnemyInfo
@onready var enemy_stats_f: Label = $EnemyStats/EnemyFuerza
@onready var enemy_stats_i: Label = $EnemyStats/EnemyInteligencia
@onready var enemy_stats_a: Label = $EnemyStats/EnemyAgilidad
@onready var enemy_stats_v: Label = $EnemyStats/EnemyVitalidad


var jugador: Personaje
var puede_evolucionar: bool = false
var enemy_class_last: String = ""
var proximo_enemigo: Personaje = null

# Traduce códigos numéricos del historial a texto legible
func _accion_a_texto(codigo) -> String:
	var num := 0
	if codigo is int:
		num = int(codigo)
	elif codigo is String:
		return String(codigo)
	else:
		num = int(codigo)
	match num:
		0:
			return "Combatir"
		1:
			return "Ganó"
		2:
			return "Perdió"
		3:
			return "Se sanó"
		4:
			return "Se retiró"
		5:
			return "Gastó dinero"
		6:
			return "Subió de nivel"
		7:
			return "Creó personaje"
		_:
			return "Acción %d" % num

func _ready():
	# Popular clases en el selector
	class_select.clear()
	class_select.add_item("Guerrero")
	class_select.add_item("Mago")
	class_select.add_item("Clerigo")
	class_select.add_item("Luchador")

	# Conexiones de botones
	button_create.pressed.connect(Callable(self, "_on_create"))
	button_fight.pressed.connect(Callable(self, "_on_fight"))
	# "NextFight" puede no existir en la escena actual
	if button_next:
		button_next.pressed.connect(Callable(self, "_on_preview_next_enemy"))
	button_heal.pressed.connect(Callable(self, "_on_heal"))
	button_retire.pressed.connect(Callable(self, "_on_retire"))
	button_quit.pressed.connect(Callable(self, "_on_quit"))
	evo_apply.pressed.connect(Callable(self, "_on_apply_evo"))
	save_btn.pressed.connect(Callable(self, "_on_save"))
	load_btn.pressed.connect(Callable(self, "_on_load"))
	refresh_btn.pressed.connect(Callable(self, "_on_refresh"))
	delete_btn.pressed.connect(Callable(self, "_on_delete"))

	# Deshabilitar acciones hasta crear personaje
	_set_actions_enabled(false)
	info_label.text = "Sin personaje"
	evo_container.visible = false
	evo_select.clear()
	evo_select.add_item("Luz")
	evo_select.add_item("Oscuridad")
	_refresh_saves()
	# Línea de resumen del enemigo por defecto
	if enemy_info_summary:
		enemy_info_summary.text = "Enemigo: —"

func _set_actions_enabled(enabled: bool) -> void:
	button_fight.disabled = not enabled
	if button_next:
		button_next.disabled = not enabled
	button_heal.disabled = not enabled
	button_retire.disabled = not enabled
	if player_sprite:
		player_sprite.visible = enabled
	if enemy_sprite:
		enemy_sprite.visible = enabled
	if not enabled:
		_clear_enemy_stats()
		if enemy_info_summary:
			enemy_info_summary.text = "Enemigo: —"

func _on_create() -> void:
	var nombre: String = name_input.text.strip_edges()
	if nombre == "":
		nombre = "Jugador"
	jugador = Personaje.new()
	jugador.nombre = nombre
	jugador.nivel = 1
	jugador.dinero = 100
	jugador.atributos = Atributos.new()
	jugador.historial = Historial.new()
	# Clase desde selector
	var _idx: int = class_select.get_selected_id()
	var clase_name: String = class_select.get_item_text(class_select.get_selected())
	match clase_name:
		"Guerrero":
			jugador.clase = Guerrero.new()
		"Mago":
			jugador.clase = Mago.new()
		"Clerigo":
			jugador.clase = Clerigo.new()
		"Luchador":
			jugador.clase = Luchador.new()
		_:
			jugador.clase = Guerrero.new()
	(jugador.clase as ClasePersonaje).aplicarBonificacionInicial(jugador)
	jugador.hpMax = jugador.atributos.calcularHpMax()
	jugador.hp = jugador.hpMax

	if jugador.historial:
		jugador.historial.agregarAccion(7)

	_update_info()
	_set_actions_enabled(true)
	_append_log("Personaje creado: %s (%s | nivel %d). Dinero: %d" % [
		jugador.nombre, (jugador.clase as ClasePersonaje).nombreClase, jugador.nivel, jugador.dinero
	])
	_update_battle_sprites()
	_clear_enemy_stats()
	if enemy_info_summary:
		enemy_info_summary.text = "Enemigo: —"
	# Asegurar orientación vertical al crear nuevo personaje
	if player_sprite:
		player_sprite.rotation_degrees = 0
	if enemy_sprite:
		enemy_sprite.rotation_degrees = 0
		# No mostrar enemigo hasta previsualizar el próximo
		enemy_sprite.visible = false
	# Reglas de botones iniciales: no pelear hasta "Siguiente combate"
	if button_fight:
		button_fight.disabled = true
	if button_next:
		button_next.disabled = false



func _update_info() -> void:
	if jugador == null:
		info_label.text = "Sin personaje"
		return
	var clase_nombre: String = (jugador.clase as ClasePersonaje).nombreClase
	var a := jugador.atributos
	info_label.text = "%s (%s | nivel %d | %d/%d HP) Dinero: %d | Atrib: F:%d I:%d A:%d V:%d" % [
		jugador.nombre, clase_nombre, jugador.nivel, jugador.hp, jugador.hpMax,
		jugador.dinero, a.fuerza, a.inteligencia, a.agilidad, a.vitalidad
	]
	_update_stats()

func _update_stats() -> void:
	if jugador == null:
		if stats_f:
			stats_f.text = "Fuerza: 0"
		if stats_i:
			stats_i.text = "Inteligencia: 0"
		if stats_a:
			stats_a.text = "Agilidad: 0"
		if stats_v:
			stats_v.text = "Vitalidad: 0"
		return
	var a := jugador.atributos
	if a == null:
		if stats_f:
			stats_f.text = "Fuerza: 0"
		if stats_i:
			stats_i.text = "Inteligencia: 0"
		if stats_a:
			stats_a.text = "Agilidad: 0"
		if stats_v:
			stats_v.text = "Vitalidad: 0"
		return
	if stats_f:
		stats_f.text = "Fuerza: %d" % a.fuerza
	if stats_i:
		stats_i.text = "Inteligencia: %d" % a.inteligencia
	if stats_a:	
		stats_a.text = "Agilidad: %d" % a.agilidad
	if stats_v:
		stats_v.text = "Vitalidad: %d" % a.vitalidad

# --- Panel de estadísticas del enemigo ---
func _update_enemy_stats(e: Personaje) -> void:
	if e == null:
		_clear_enemy_stats()
		return
	var c: String = (e.clase as ClasePersonaje).nombreClase
	if enemy_title:
		enemy_title.text = "Enemigo"
	if enemy_info:
		enemy_info.text = "%s (%s | Nivel %d) HP: %d/%d" % [
			e.nombre, c, e.nivel, e.hp, e.hpMax
		]
	if enemy_stats_f:
		enemy_stats_f.text = "Fuerza: %d" % e.atributos.fuerza
	if enemy_stats_i:
		enemy_stats_i.text = "Inteligencia: %d" % e.atributos.inteligencia
	if enemy_stats_a:
		enemy_stats_a.text = "Agilidad: %d" % e.atributos.agilidad
	if enemy_stats_v:
		enemy_stats_v.text = "Vitalidad: %d" % e.atributos.vitalidad

func _clear_enemy_stats() -> void:
	if enemy_title:
		enemy_title.text = "Enemigo"
	if enemy_info:
		enemy_info.text = "—"
	if enemy_stats_f:
		enemy_stats_f.text = "Fuerza: 0"
	if enemy_stats_i:
		enemy_stats_i.text = "Inteligencia: 0"
	if enemy_stats_a:
		enemy_stats_a.text = "Agilidad: 0"
	if enemy_stats_v:
		enemy_stats_v.text = "Vitalidad: 0"

func _append_log(line: String) -> void:
	log_view.append_text(line + "\n")
	if log_view.scroll_active:
		log_view.scroll_to_line(log_view.get_line_count())

func _update_actions_logs(lines: Array) -> void:
	if player_actions_log:
		player_actions_log.clear()
		player_actions_log.append_text("Acciones del jugador:\n")
	if enemy_actions_log:
		enemy_actions_log.clear()
		enemy_actions_log.append_text("Acciones del enemigo:\n")
	if lines == null:
		return
	for l in lines:
		if not (l is String):
			continue
		var s := String(l)
		if s.begins_with("- "):
			var rest := s.substr(2)
			var sep := " ataca a "
			var pos := rest.find(sep)
			var atacante: String = rest
			if pos >= 0:
				atacante = rest.substr(0, pos)
			if jugador and atacante == jugador.nombre:
				if player_actions_log:
					player_actions_log.append_text(s + "\n")
			else:
				if enemy_actions_log:
					enemy_actions_log.append_text(s + "\n")

func _update_damage_totals(total_j: int, total_e: int) -> void:
	if player_damage_label:
		player_damage_label.text = "Daño total jugador: %d" % total_j
	if enemy_damage_label:
		enemy_damage_label.text = "Daño total enemigo: %d" % total_e


func _on_heal() -> void:
	if jugador == null:
		return
	if jugador.dinero < 20:
		_append_log("No tienes dinero suficiente para sanar (20 pesos).")
		return
	# Fórmula: int(vitalidad / 4.0) + randi_range(0, int(vitalidad / 4.0))
	var base: int = int(jugador.atributos.vitalidad / 4.0)
	var hp_recuperado: int = base + randi_range(0, base)
	jugador.dinero -= 20
	if jugador.historial:
		jugador.historial.agregarAccion(5)
	jugador.hp = min(jugador.hpMax, jugador.hp + hp_recuperado)
	if jugador.historial:
		jugador.historial.agregarAccion(3)
	jugador.registrarAccion("Sanación: +%d HP por 20 pesos." % hp_recuperado)
	if player_sprite:
		player_sprite.rotation_degrees = 0
	_append_log("Sanado por %d HP. Dinero restante: %d. HP: %d/%d" % [hp_recuperado, jugador.dinero, jugador.hp, jugador.hpMax])
	_update_info()
	puede_evolucionar = false
	evo_container.visible = false
	# Tras sanar, no mostrar enemigo hasta próxima previsualización
	if enemy_sprite:
		enemy_sprite.visible = false
	if enemy_info_summary:
		enemy_info_summary.text = "Enemigo: —"
	# Reglas de botones: siempre requerir previsualización
	if button_fight:
		button_fight.disabled = true
	if button_next:
		button_next.disabled = jugador.hp <= 0
		
func _on_preview_next_enemy() -> void:
	if jugador == null:
		return
	if jugador.hp <= 0:
		_append_log("%s tiene 0 HP y no puede previsualizar combate." % jugador.nombre)
		return
	# Generar enemigo localmente (sin depender de Combate.gd)
	proximo_enemigo = _generar_enemigo_local(jugador.nivel)
	if proximo_enemigo:
		var clase_nombre: String = (proximo_enemigo.clase as ClasePersonaje).nombreClase
		enemy_class_last = clase_nombre
		_set_enemy_sprite_by_class(clase_nombre)
		# El nuevo enemigo debe mostrarse vertical y visible
		if enemy_sprite:
			enemy_sprite.rotation_degrees = 0
			enemy_sprite.visible = true
		# Al iniciar siguiente combate, devolver al jugador a vertical
		if player_sprite:
			player_sprite.rotation_degrees = 0

		# Tras previsualizar, habilitar combate
		if button_fight:
			button_fight.disabled = false
		_update_enemy_stats(proximo_enemigo)
		# Actualiza línea resumen bajo Info
		var a := proximo_enemigo.atributos
		if enemy_info_summary and a:
			enemy_info_summary.text = "Enemigo: %s (%s | nivel %d | %d/%d HP) | Atrib: F:%d I:%d A:%d V:%d" % [
				proximo_enemigo.nombre, clase_nombre, proximo_enemigo.nivel, proximo_enemigo.hp, proximo_enemigo.hpMax,
				a.fuerza, a.inteligencia, a.agilidad, a.vitalidad
			]
		log_view.clear()
		_append_log("Próximo enemigo: %s (%s | nivel %d | %d/%d HP)." % [
			proximo_enemigo.nombre, clase_nombre, proximo_enemigo.nivel, proximo_enemigo.hp, proximo_enemigo.hpMax
		])
		_append_log("Pulsa 'Combatir' para iniciar el combate contra el enemigo presentado.")

func _generar_enemigo_local(nivel_jugador: int) -> Personaje:
	var enemigo: Personaje = Personaje.new()
	var nivel: int = randi_range(nivel_jugador - 2, nivel_jugador + 1)
	nivel = max(1, nivel)
	enemigo.nivel = nivel
	enemigo.atributos = Atributos.new()
	enemigo.historial = Historial.new()
	enemigo.clase = _clase_aleatoria_local()
	enemigo.nombre = (enemigo.clase as ClasePersonaje).nombreClase
	(enemigo.clase as ClasePersonaje).aplicarBonificacionInicial(enemigo)
	enemigo.hpMax = enemigo.atributos.calcularHpMax()
	enemigo.hp = enemigo.hpMax
	return enemigo

func _clase_aleatoria_local() -> ClasePersonaje:
	var clases: Array = [Guerrero.new(), Mago.new(), Clerigo.new(), Luchador.new()]
	return clases[randi_range(0, clases.size() - 1)]

func _on_retire() -> void:
	if jugador == null:
		return
	if jugador.historial:
		jugador.historial.agregarAccion(4)
	var resumen: Array = []
	if jugador.historial:
		resumen = jugador.historial.mostrarHistorial()
	# Mostrar en nueva pestaña
	if full_history_log:
		full_history_log.clear()
		full_history_log.append_text("Historial de carrera de %s:\n" % jugador.nombre)
		if resumen.is_empty():
			full_history_log.append_text("(sin acciones)\n")
		else:
			for e in resumen:
				full_history_log.append_text("- " + _accion_a_texto(e) + "\n")
		if history_tabs:
			history_tabs.current_tab = 0
	# También dejar un breve resumen en el Log
	_append_log("Resumen de carrera de %s (abre pestaña Historial)." % jugador.nombre)
	_set_actions_enabled(false)
	puede_evolucionar = false
	evo_container.visible = false
	# Guardar automáticamente el personaje retirado
	var auto_name := "retirado_%s" % jugador.nombre
	var suffix := 1
	var final_name := auto_name
	var existentes := SaveManager.list_saves()
	while final_name in existentes:
		suffix += 1
		final_name = "%s_%d" % [auto_name, suffix]
	var ok := SaveManager.save_personaje(final_name, jugador)
	if ok:
		_append_log("Personaje retirado guardado como '%s'." % final_name)
		_refresh_saves()
	else:
		_append_log("No se pudo guardar el personaje retirado.")

func _on_quit() -> void:
	get_tree().quit()

func _on_apply_evo() -> void:
	if jugador == null:
		return
	if not puede_evolucionar:
		return
	var opcion: String = evo_select.get_item_text(evo_select.get_selected())
	jugador.elegir_evolucion(opcion)
	_append_log("Evolución aplicada: %s" % opcion)
	puede_evolucionar = false
	evo_container.visible = false
	_update_info()

func _refresh_saves() -> void:
	load_select.clear()
	var saves := SaveManager.list_saves()
	for s in saves:
		load_select.add_item(s)
	saved_info.text = "Guardado: (sin datos)"

func _on_save() -> void:
	if jugador == null:
		_append_log("Crea un personaje antes de guardar.")
		return
	var name := save_name.text.strip_edges()
	if name == "":
		_append_log("Ingresa un nombre de guardado.")
		return
	var ok := SaveManager.save_personaje(name, jugador)
	if ok:
		_append_log("Guardado '%s' creado." % name)
		_refresh_saves()
	else:
		_append_log("Error al guardar '%s'." % name)

func _on_load() -> void:
	var idx := load_select.get_selected()
	if idx < 0:
		_append_log("No hay guardados seleccionados.")
		return
	var name := load_select.get_item_text(idx)
	var p := SaveManager.load_personaje(name)
	if p == null:
		_append_log("No se pudo cargar '%s'." % name)
		return
	jugador = p
	_append_log("Cargado '%s': %s nivel %d." % [name, (jugador.clase as ClasePersonaje).nombreClase, jugador.nivel])
	_set_actions_enabled(true)
	_update_info()
	_update_battle_sprites()
	if jugador.historial:
		saved_info.text = "Guardado: %s | Victorias: %d | Derrotas: %d | Acciones: %d" % [
			name, jugador.historial.ganadas, jugador.historial.perdidas, jugador.historial.acciones.size()
		]
	# Asegurar orientación vertical tras cargar
	if player_sprite:
		player_sprite.rotation_degrees = 0
	if enemy_sprite:
		enemy_sprite.rotation_degrees = 0
	if enemy_info_summary:
		enemy_info_summary.text = "Enemigo: —"
	# No se puede combatir hasta previsualizar enemigo tras cargar
	if button_fight:
		button_fight.disabled = true
	if button_next:
		button_next.disabled = false

func _on_refresh() -> void:
	_refresh_saves()

func _on_delete() -> void:
	var idx := load_select.get_selected()
	if idx < 0:
		return
	var name := load_select.get_item_text(idx)
	var ok := SaveManager.delete_save(name)
	if ok:
		_append_log("Guardado '%s' eliminado." % name)
		_refresh_saves()
	else:
		_append_log("No se pudo eliminar '%s'." % name)
func _update_battle_sprites() -> void:
	if jugador == null:
		return
	var clase_nombre: String = (jugador.clase as ClasePersonaje).nombreClase
	_set_player_sprite_by_class(clase_nombre)
	if enemy_class_last != "":
		_set_enemy_sprite_by_class(enemy_class_last)

func _set_enemy_sprite_by_class(cls_name: String) -> void:
	var map: Dictionary = {
		"Guerrero": "res://guerrero.png",
		"Mago": "res://mago.png",
		"Clerigo": "res://clerigo.png",
		"Luchador": "res://luchador.png",
	}
	var tex_e: String = String(map.get(cls_name, "res://mago.png"))
	var te: Texture2D = load(tex_e) as Texture2D
	if enemy_sprite and te:
		enemy_sprite.texture = te

func _set_player_sprite_by_class(cls_name: String) -> void:
	var map: Dictionary = {
		"Guerrero": "res://guerrero.png",
		"Mago": "res://mago.png",
		"Clerigo": "res://clerigo.png",
		"Luchador": "res://luchador.png",
	}
	var tex_p: String = String(map.get(cls_name, "res://guerrero.png"))
	var tp: Texture2D = load(tex_p) as Texture2D
	if player_sprite and tp:
		player_sprite.texture = tp


func _on_fight() -> void:
	if jugador == null:
		return
	if jugador.hp <= 0:
		_append_log("%s tiene 0 HP y no puede pelear." % jugador.nombre)
		return
	# Requerir que se haya previsualizado un enemigo previamente
	if proximo_enemigo == null:
		_append_log("Primero pulsa 'Siguiente combate' para presentar al enemigo.")
		return
	# Reiniciar rotación de sprites al iniciar combate
	if player_sprite:
		player_sprite.rotation_degrees = 0
	if enemy_sprite:
		enemy_sprite.rotation_degrees = 0
	# Mantener las estadísticas del enemigo mostradas durante el combate
	# ya fueron establecidas en la previsualización.
	log_view.clear()
	if jugador.historial:
		jugador.historial.agregarAccion(0)
	var comb := Combate.new()
	var result: Dictionary = comb.run_combat(jugador, proximo_enemigo)
	# Limpiar cualquier previsualización previa tras iniciar combate
	proximo_enemigo = null
	for line in result.get("log", []):
		_append_log(line)
	_update_actions_logs(result.get("log", []))
	_update_damage_totals(int(result.get("total_dano_jugador", 0)), int(result.get("total_dano_enemigo", 0)))
	# Rotar al perdedor horizontalmente
	var victoria := bool(result.get("victoria", false))
	if victoria:
		if enemy_sprite:
			enemy_sprite.rotation_degrees = 90
			# Mantener enemigo visible horizontal hasta pulsar "Siguiente combate"
			enemy_sprite.visible = true
		# Reafirmar que el jugador conserva su misma textura al girar/animar
		_set_player_sprite_by_class((jugador.clase as ClasePersonaje).nombreClase)
		# Permitir pasar al siguiente combate
		if button_next:
			button_next.disabled = false
	else:
		if player_sprite:
			player_sprite.rotation_degrees = 90
		# Si pierdes, no debe aparecer un nuevo enemigo: desactivar botones
		if button_next:
			button_next.disabled = true
		if button_fight:
			button_fight.disabled = true
		_append_log("Derrota: sana o retírate. No hay próximo enemigo hasta recuperarte.")
	# Tras terminar el combate, volver a requerir previsualización para pelear
	if button_fight:
		button_fight.disabled = true
	if button_next and jugador.hp > 0:
		button_next.disabled = false
	_update_info()
	puede_evolucionar = result.get("victoria", false)
	evo_container.visible = puede_evolucionar
	if puede_evolucionar:
		_append_log("Puedes elegir evolución: Luz u Oscuridad.")

	if jugador.historial:
		if result.get("victoria", false):
			jugador.historial.agregarAccion(1)
		else:
			jugador.historial.agregarAccion(2)
