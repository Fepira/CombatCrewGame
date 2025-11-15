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

func atacar():
    pass

func recibirDaño():
    pass

func subirNivel() -> void:
    nivel += 1
    # Incrementos básicos por nivel
    if atributos:
        atributos.fuerza += 1
        atributos.inteligencia += 1
        atributos.agilidad += 1
        atributos.vitalidad += 1
    # Hitos de nivel
    if nivel == 10 and clase:
        clase.evolucionar(self, "10")
        if atributos:
            atributos.vitalidad += 2
            atributos.agilidad += 1
    if nivel == 20 and clase:
        clase.evolucionar(self, "20")
        if atributos:
            atributos.fuerza += 2
            atributos.inteligencia += 2
    # Recalcular y sanar
    if atributos:
        hpMax = atributos.calcularHpMax()
        sanar()
    registrarAccion("%s sube a nivel %d" % [nombre, nivel])

func sanar() -> void:
    hp = hpMax

func registrarAccion(msg: String = "") -> void:
    if historial:
        historial.agregarAccion(msg)