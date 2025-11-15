class_name Guerrero
extends ClasePersonaje

func _init():
    nombreClase = "Guerrero"
    usa_fuerza = true

func aplicarBonificacionInicial(p: Personaje) -> void:
    _set_baseline(p)
    # Atributos iniciales: +10 Fuerza, +5 Agilidad, +5 Vitalidad
    _sumar(p, "fuerza", 10)
    _sumar(p, "agilidad", 5)
    _sumar(p, "vitalidad", 5)

func evolucionar(p: Personaje, opcion: String) -> void:
    if opcion != "Luz" and opcion != "Oscuridad":
        return
    camino.append(opcion)
    if camino.size() == 1:
        # Nivel 10
        if opcion == "Luz":
            _sumar(p, "vitalidad", 10)
        else:
            _sumar(p, "fuerza", 10)
    elif camino.size() == 2:
        var combo := "%s/%s" % [camino[0], camino[1]]
        match combo:
            "Luz/Luz":
                _sumar(p, "fuerza", 10)
                _sumar(p, "vitalidad", 5)
            "Luz/Oscuridad":
                _sumar(p, "fuerza", 5)
                _sumar(p, "vitalidad", 10)
            "Oscuridad/Luz":
                _sumar(p, "fuerza", 5)
                _sumar(p, "agilidad", 10)
            "Oscuridad/Oscuridad":
                _sumar(p, "fuerza", 10)
                _sumar(p, "agilidad", 5)