class_name Clerigo
extends ClasePersonaje

func _init():
    nombreClase = "Clerigo"
    usa_fuerza = false

func aplicarBonificacionInicial(p: Personaje) -> void:
    _set_baseline(p)
    # +5 Inteligencia, +5 Agilidad, +10 Vitalidad
    _sumar(p, "inteligencia", 5)
    _sumar(p, "agilidad", 5)
    _sumar(p, "vitalidad", 10)

func evolucionar(p: Personaje, opcion: String) -> void:
    if opcion != "Luz" and opcion != "Oscuridad":
        return
    camino.append(opcion)
    if camino.size() == 1:
        if opcion == "Luz":
            _sumar(p, "vitalidad", 10)
        else:
            _sumar(p, "inteligencia", 10)
    elif camino.size() == 2:
        var combo := "%s/%s" % [camino[0], camino[1]]
        match combo:
            "Luz/Luz":
                _sumar(p, "inteligencia", 5)
                _sumar(p, "vitalidad", 10)
            "Luz/Oscuridad":
                _sumar(p, "inteligencia", 10)
                _sumar(p, "vitalidad", 5)
            "Oscuridad/Luz":
                _sumar(p, "inteligencia", 5)
                _sumar(p, "vitalidad", 10)
            "Oscuridad/Oscuridad":
                _sumar(p, "inteligencia", 10)
                _sumar(p, "vitalidad", 5)