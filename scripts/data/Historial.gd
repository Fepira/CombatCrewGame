class_name Historial
extends Resource

@export var acciones: Array[String] = []

func agregarAccion(a: String) -> void:
    acciones.append(a)

func mostrarHistorial() -> Array[String]:
    return acciones

# Compatibilidad con el código existente
func add_event(texto: String) -> void:
    agregarAccion(texto)

func to_dict() -> Dictionary:
    return {"eventos": acciones}

static func from_dict(d: Dictionary) -> Historial:
    var h := Historial.new()
    h.acciones = d.get("eventos", [])
    return h