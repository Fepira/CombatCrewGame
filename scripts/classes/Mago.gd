class_name Mago
extends ClasePersonaje

func _init():
    nombreClase = "Mago"

func aplicarBonificacionInicial(p: Personaje) -> void:
    if p and p.atributos:
        p.atributos.inteligencia += 6
        p.atributos.agilidad += 2
        p.atributos.vitalidad += 1