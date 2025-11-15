class_name Atributos
extends Resource

@export var fuerza: int = 0
@export var inteligencia: int = 0
@export var agilidad: int = 0
@export var vitalidad: int = 0

func calcularDaño() -> int:
    var base := float(fuerza) / 20.0
    var dmg := int(round(base))
    return max(dmg, 1)

func calcularHpMax() -> int:
    var hp := vitalidad * 10 + agilidad * 2
    return max(hp, 1)