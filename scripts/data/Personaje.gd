class_name Personaje
extends Resource

@export var nombre: String = ""
@export var nivel: int = 1
@export var hp: int = 0
@export var hpMax: int = 0
@export var dinero: int = 0

@export var clase: Resource
@export var atributos: Atributos
@export var historial: Historial

@export var puntos_por_nivel: int = 3
@export var puntos_disponibles: int = 0

func atacar():
    pass

func recibir_danio():
    pass

func subirNivel() -> void:
    nivel += 1
    puntos_disponibles += puntos_por_nivel
    if atributos:
        atributos.clamp_ranges()
        hpMax = atributos.calcularHpMax()
        sanar()
    registrarAccion("%s sube a nivel %d. Tienes %d puntos para asignar." % [nombre, nivel, puntos_disponibles])

func atributos_permitidos() -> Array:
    if clase and clase is ClasePersonaje:
        var usa_fuerza: bool = (clase as ClasePersonaje).usa_fuerza
        var arr: Array = []
        if usa_fuerza:
            arr = ["fuerza", "agilidad", "vitalidad"]
        else:
            arr = ["inteligencia", "agilidad", "vitalidad"]
        return arr
    # Por defecto, permitir los tres comunes
    return ["fuerza", "agilidad", "vitalidad"]

func asignar_puntos(atributo: String, cantidad: int) -> bool:
    if puntos_disponibles <= 0 or cantidad <= 0:
        return false
    if not atributos:
        return false
    var permitidos: Array = atributos_permitidos()
    if atributo not in permitidos:
        return false
    var a: String = atributo
    var aplicado: int = min(cantidad, puntos_disponibles)
    match a:
        "fuerza":
            atributos.fuerza = clamp(atributos.fuerza + aplicado, 10, 100)
        "inteligencia":
            atributos.inteligencia = clamp(atributos.inteligencia + aplicado, 10, 100)
        "agilidad":
            atributos.agilidad = clamp(atributos.agilidad + aplicado, 10, 100)
        "vitalidad":
            atributos.vitalidad = clamp(atributos.vitalidad + aplicado, 10, 100)
        _:
            return false
    puntos_disponibles -= aplicado
    atributos.clamp_ranges()
    hpMax = atributos.calcularHpMax()
    return true

func sanar() -> void:
    hp = hpMax

func registrarAccion(msg: String = "") -> void:
    if historial:
        historial.agregarAccion(msg)

func elegir_evolucion(opcion: String) -> void:
    if clase and clase is ClasePersonaje:
        (clase as ClasePersonaje).evolucionar(self, opcion)
        if atributos:
            atributos.clamp_ranges()
            hpMax = atributos.calcularHpMax()
            sanar()
        registrarAccion("%s elige %s en nivel %d" % [nombre, opcion, nivel])