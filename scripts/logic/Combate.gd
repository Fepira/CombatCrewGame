class_name Combate
extends Object

func run_combat(jugador: Personaje) -> Dictionary:
    randomize()
    var log: Array[String] = []
    var enemigo := _generar_enemigo(jugador.nivel)

    var turno_jugador := jugador.atributos.agilidad >= enemigo.atributos.agilidad

    while jugador.hp > 0 and enemigo.hp > 0:
        var atacante := jugador if turno_jugador else enemigo
        var atacado := enemigo if turno_jugador else jugador

        var prob_golpe := 100 - atacado.atributos.agilidad
        prob_golpe = clamp(prob_golpe, 5, 95)
        var tirada := randi_range(1, 100)

        var at_nombre := atacante.nombre if atacante.nombre != "" else "Jugador"
        var def_nombre := atacado.nombre if atacado.nombre != "" else "Enemigo"

        if tirada <= prob_golpe:
            var dano := atacante.atributos.calcularDaño()
            atacado.hp = max(0, atacado.hp - dano)
            log.append("%s ataca a %s, causando %d de daño. %s tiene %d HP restantes." % [at_nombre, def_nombre, dano, def_nombre, atacado.hp])
        else:
            log.append("%s ataca a %s, pero falla." % [at_nombre, def_nombre])

        turno_jugador = !turno_jugador

    if enemigo.hp <= 0:
        jugador.subirNivel()
        jugador.dinero += 50
        log.append("¡Ganas el combate! Recibes 50 pesos.")
        return {"log": log, "victoria": true}
    else:
        jugador.dinero -= 50
        log.append("Pierdes el combate... Pierdes 50 pesos.")
        return {"log": log, "victoria": false}
        return {"log": log, "victoria": false}

func _generar_enemigo(nivel_jugador: int) -> Personaje:
    var enemigo := Personaje.new()
    var nivel := randi_range(nivel_jugador - 2, nivel_jugador + 1)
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