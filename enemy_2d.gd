extends Node2D

signal start_math_battle(enemy)

@export var max_health: int = 20
@export var damage: int = 5

var health: int
var player: Node2D


func _ready() -> void:
	health = max_health


func take_damage(amount: int) -> void:	
	health -= amount
	health = max(health, 0)

	print("Enemy HP: ", health)

	if health <= 0:
		queue_free()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "player":
		print("Player touched the enemy!")
		player = body
		player.can_move = false


func battle_started(body: Node2D) -> void:
	if body.name == "player":
		print("BATTLE STARTED!")
		player = body
		player.can_move = false
		start_math_battle.emit(self)


func end_encounter() -> void:
	player.can_move = true
