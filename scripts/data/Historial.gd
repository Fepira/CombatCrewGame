class_name Historial
extends Resource

@export var acciones: Array = []
@export var ganadas: int = 0
@export var perdidas: int = 0

func agregarAccion(a: String) -> void:
	acciones.append(a)

func mostrarHistorial() -> Array:
	return acciones

func registrar_victoria(msg: String = "") -> void:
	ganadas += 1
	if msg != "":
		agregarAccion(msg)

func registrar_derrota(msg: String = "") -> void:
	perdidas += 1
	if msg != "":
		agregarAccion(msg)

# Compatibilidad con el código existente
func add_event(texto: String) -> void:
	agregarAccion(texto)

func to_dict() -> Dictionary:
	return {"eventos": acciones, "ganadas": ganadas, "perdidas": perdidas}

static func from_dict(d: Dictionary) -> Historial:
	var h := Historial.new()
	h.acciones = d.get("eventos", [])
	h.ganadas = int(d.get("ganadas", 0))
	h.perdidas = int(d.get("perdidas", 0))
	return h
