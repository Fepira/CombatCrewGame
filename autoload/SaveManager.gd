extends Node

const SAVE_DIR := "user://saves"

func _ready():
	_ensure_dir()

func _ensure_dir() -> void:
	var user_dir := DirAccess.open("user://")
	if user_dir and not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)

func _resolve_path(save_name: String) -> String:
	# Guardamos recursos en formato de texto `.tres` para mejor versionado
	return "%s/%s.tres" % [SAVE_DIR, save_name]

func list_saves() -> Array:
	_ensure_dir()
	var result: Array = []
	var dir := DirAccess.open(SAVE_DIR)
	if dir:
		dir.list_dir_begin()
		var file := dir.get_next()
		while file != "":
			if not dir.current_is_dir() and file.ends_with(".tres"):
				result.append(file.trim_suffix(".tres"))
			file = dir.get_next()
		dir.list_dir_end()
	return result

func delete_save(save_name: String) -> bool:
	var path := _resolve_path(save_name)
	if FileAccess.file_exists(path):
		return DirAccess.remove_absolute(path) == OK
	return false

# Guardar/Cargar Personaje como Resource
func save_personaje(save_name: String, personaje: Personaje) -> bool:
	if personaje == null:
		return false
	_ensure_dir()
	var path := _resolve_path(save_name)
	var err := ResourceSaver.save(personaje, path)
	return err == OK

func load_personaje(save_name: String) -> Personaje:
	var path := _resolve_path(save_name)
	if not FileAccess.file_exists(path):
		return null
	var res := ResourceLoader.load(path)
	if res is Personaje:
		return res
	return null
