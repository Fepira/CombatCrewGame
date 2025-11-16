class_name ClasePersonaje
extends Resource

@export var nombreClase: String = ""
@export var usa_fuerza: bool = false
@export var camino: Array = []

func aplicarBonificacionInicial(_p: Personaje) -> void:
	# Implementado en subclases
	pass

func evolucionar(_p: Personaje, _opcion: String) -> void:
	# Implementado en subclases: añade _opcion ("Luz"/"Oscuridad") a camino
	pass

func _set_baseline(p: Personaje) -> void:
	if not p or not p.atributos:
		return
	if usa_fuerza:
		p.atributos.fuerza = max(p.atributos.fuerza, 10)
		p.atributos.inteligencia = 0
	else:
		p.atributos.inteligencia = max(p.atributos.inteligencia, 10)
		p.atributos.fuerza = 0
	p.atributos.agilidad = max(p.atributos.agilidad, 10)
	p.atributos.vitalidad = max(p.atributos.vitalidad, 10)
	p.atributos.clamp_ranges()

func _sumar(p: Personaje, attr: String, cantidad: int) -> void:
	if not p or not p.atributos:
		return
	match attr:
		"fuerza":
			if usa_fuerza:
				p.atributos.fuerza = clamp(p.atributos.fuerza + cantidad, 10, 100)
		"inteligencia":
			if not usa_fuerza:
				p.atributos.inteligencia = clamp(p.atributos.inteligencia + cantidad, 10, 100)
		"agilidad":
			p.atributos.agilidad = clamp(p.atributos.agilidad + cantidad, 10, 100)
		"vitalidad":
			p.atributos.vitalidad = clamp(p.atributos.vitalidad + cantidad, 10, 100)
	p.atributos.clamp_ranges()
