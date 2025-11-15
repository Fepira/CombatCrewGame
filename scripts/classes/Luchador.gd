class_name Luchador
extends ClasePersonaje

func _init():
    nombreClase = "Luchador"

func aplicarBonificacionInicial(p: Personaje) -> void:
    if p and p.atributos:
        p.atributos.fuerza += 4
        p.atributos.agilidad += 3
        p.atributos.vitalidad += 2