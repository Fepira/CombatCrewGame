class_name Atributos
extends Resource

@export var fuerza: int = 0
@export var inteligencia: int = 0
@export var agilidad: int = 0
@export var vitalidad: int = 0

func clamp_ranges() -> void:
    fuerza = clamp(fuerza, 0, 100)
    inteligencia = clamp(inteligencia, 0, 100)
    agilidad = clamp(agilidad, 10, 100)
    vitalidad = clamp(vitalidad, 10, 100)

func calcularHpMax() -> int:
    # HP se calcula como Vitalidad / 2 (redondeo hacia abajo)
    var hp: int = int(floor(float(vitalidad) / 2.0))
    return max(hp, 1)

func calcular_danio() -> int:
    var base: int = fuerza
    if inteligencia > fuerza:
        base = inteligencia
    var d := int(floor(float(base) / 20.0))
    return max(d, 1)