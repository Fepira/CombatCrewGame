class_name Evolucion
extends RefCounted

func subir_nivel(p: Personaje) -> void:
    p.atributos.level += 1
    p.atributos.max_hp += 5
    p.atributos.atk += 2
    p.atributos.def += 1
    p.atributos.hp = p.atributos.max_hp
    p.historial.add_event("%s sube a nivel %d" % [p.nombre, p.atributos.level])