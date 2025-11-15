class_name Clerigo
extends ClasePersonaje

func _init():
    nombreClase = "Clerigo"

func aplicarBonificacionInicial(p: Personaje) -> void:
    if p and p.atributos:
        p.atributos.inteligencia += 3
        p.atributos.vitalidad += 4
        p.atributos.fuerza += 1