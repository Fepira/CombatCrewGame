class_name Combate
extends Object

func run_combat(jugador: Personaje, enemigo_pre: Personaje = null) -> Dictionary:
    randomize()
    var registro: Array = []
    var enemigo: Personaje = enemigo_pre if enemigo_pre != null else _generar_enemigo(jugador.nivel)
    var total_dano_jugador: int = 0
    var total_dano_enemigo: int = 0

    # Orden por agilidad (sin tirada): el de mayor agilidad inicia
    var turno_jugador: bool = jugador.atributos.agilidad >= enemigo.atributos.agilidad

    # Mensajes iniciales del combate
    registro.append("Empieza el combate!")
    registro.append("%s (%s | nivel %d | %d HP) contra %s (%s | nivel %d | %d HP)." % [
        jugador.nombre, (jugador.clase as ClasePersonaje).nombreClase, jugador.nivel, jugador.hp,
        enemigo.nombre, (enemigo.clase as ClasePersonaje).nombreClase, enemigo.nivel, enemigo.hp
    ])

    var turno: int = 1
    while jugador.hp > 0 and enemigo.hp > 0:
        registro.append("Turno %d:" % turno)
        if turno_jugador:
            var d1 := _evento_ataque(registro, jugador, enemigo)
            total_dano_jugador += d1
            if enemigo.hp <= 0:
                break
            var d2 := _evento_ataque(registro, enemigo, jugador)
            total_dano_enemigo += d2
        else:
            var d1 := _evento_ataque(registro, enemigo, jugador)
            total_dano_enemigo += d1
            if jugador.hp <= 0:
                break
            var d2 := _evento_ataque(registro, jugador, enemigo)
            total_dano_jugador += d2
        turno += 1

    if enemigo.hp <= 0:
        jugador.subirNivel()
        jugador.dinero += 50
        registro.append("¡Ganas el combate! Recibes 50 pesos.")
        if jugador.historial:
            jugador.historial.registrar_victoria("Victoria contra %s (nivel %d). +50 pesos." % [enemigo.nombre, enemigo.nivel])
        return {"log": registro, "victoria": true, "enemigo_clase": (enemigo.clase as ClasePersonaje).nombreClase, "total_dano_jugador": total_dano_jugador, "total_dano_enemigo": total_dano_enemigo}
    else:
        jugador.dinero -= 50
        registro.append("Pierdes el combate... Pierdes 50 pesos.")
        if jugador.historial:
            jugador.historial.registrar_derrota("Derrota contra %s (nivel %d). -50 pesos." % [enemigo.nombre, enemigo.nivel])
        return {"log": registro, "victoria": false, "enemigo_clase": (enemigo.clase as ClasePersonaje).nombreClase, "total_dano_jugador": total_dano_jugador, "total_dano_enemigo": total_dano_enemigo}

func _generar_enemigo(nivel_jugador: int) -> Personaje:
    var enemigo: Personaje = Personaje.new()
    var nivel: int = randi_range(nivel_jugador - 2, nivel_jugador + 1)
    nivel = max(1, nivel)
    enemigo.nivel = nivel
    enemigo.atributos = Atributos.new()
    enemigo.historial = Historial.new()
    enemigo.clase = _clase_aleatoria()
    enemigo.nombre = enemigo.clase.nombreClase
    enemigo.clase.aplicarBonificacionInicial(enemigo)
    enemigo.hpMax = enemigo.atributos.calcularHpMax()
    enemigo.hp = enemigo.hpMax
    return enemigo

func _clase_aleatoria() -> ClasePersonaje:
    var clases: Array = [Guerrero.new(), Mago.new(), Clerigo.new(), Luchador.new()]
    return clases[randi_range(0, clases.size() - 1)]

# Ataque individual conforme a la regla: prob_golpe = 100 - Agilidad del defensor
func _evento_ataque(registro: Array, atacante: Personaje, atacado: Personaje) -> int:
    var prob_golpe: int = 100 - atacado.atributos.agilidad
    var tirada: int = randi_range(1, 100)
    var at_nombre: String = atacante.nombre if atacante.nombre != "" else "Atacante"
    var def_nombre: String = atacado.nombre if atacado.nombre != "" else "Defensor"
    if tirada <= prob_golpe:
        var dano: int = atacante.atributos.calcular_danio()
        atacado.hp = max(0, atacado.hp - dano)
        registro.append("- %s ataca a %s, causando %d de daño. %s tiene %d HP restantes." % [
            at_nombre, def_nombre, dano, def_nombre, atacado.hp
        ])
        return dano
    else:
        registro.append("- %s ataca a %s, pero falla. %s no sufre daño." % [
            at_nombre, def_nombre, def_nombre
        ])
        return 0

# (sin funciones de previsualización para mantener lógica original)