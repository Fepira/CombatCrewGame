extends Node2D

func _ready():
	print("CombatCrew listo")
	var ui_scene: PackedScene = preload("res://scenes/combat_ui.tscn")
	var ui: Node = ui_scene.instantiate()
	add_child(ui)
