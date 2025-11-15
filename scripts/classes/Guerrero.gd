class_name Guerrero
extends ClasePersonaje

func _init():
    nombreClase = "Guerrero"

func aplicarBonificacionInicial(p: Personaje) -> void:
    if p and p.atributos:
        p.atributos.fuerza += 5
        p.atributos.vitalidad += 3
        p.atributos.agilidad += 1