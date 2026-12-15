extends Node2D

@onready var player: CharacterBody2D = $player
@onready var camera: Camera2D = $player/Camera2D
@onready var math_window: Window = $Popup/Window
@onready var cave_trigger: Area2D = $Cave2D

var cave_scene := "res://inside_cave.tscn"

const IRIS_SHADER := """
shader_type canvas_item;
uniform vec2 center = vec2(0.5, 0.5);
uniform float radius = 2.5;
uniform float aspect = 1.7778;
void fragment() {
	vec2 d = UV - center;
	d.x *= aspect;
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(radius - 0.01, radius, length(d)));
}
"""

var current_enemy: Node2D = null
var original_zoom: Vector2
var battle_zoom: Vector2
var entering_cave := false

func _ready() -> void:
	# 1. Force the math window to hide immediately when the game starts
	math_window.hide()
	
	# 2. Automatically remember whatever zoom you set in the Inspector
	original_zoom = camera.zoom
	# Zoom in 1.4x closer than your original zoom (tweak 1.4 if you want more/less zoom)
	battle_zoom = original_zoom * 1.4
	
	math_window.math_solved.connect(_on_math_solved)
	cave_trigger.body_entered.connect(_on_cave_entered)

# BATTLE START -> CENTER & ZOOM -> POPUP
func _on_enemy_2d_start_math_battle(enemy: Node2D) -> void:
	current_enemy = enemy
	player.can_move = true
	# Turn off camera drag so it doesn't fight our centering animation
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	# Find the exact middle point between the player and the enemy
	var midpoint: Vector2 = (player.global_position + enemy.global_position) / 2.0
	
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# set_parallel(true) makes the zoom AND the centering move happen at the exact same time!
	tween.set_parallel(true)
	tween.tween_property(camera, "zoom", battle_zoom, 0.5)
	tween.tween_property(camera, "global_position", midpoint, 0.5)
	
	await tween.finished
	math_window.new_question()
	math_window.popup_centered()

# ANSWERED -> RESET CAMERA -> ENEMY DIES
func _on_math_solved() -> void:
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true)
	# Zoom back out to your original zoom
	tween.tween_property(camera, "zoom", original_zoom, 0.4)
	# Return camera's local position to (0, 0) so it's centered back on the player
	tween.tween_property(camera, "position", Vector2.ZERO, 0.4)
	
	await tween.finished
	
	# Turn your camera drag back on
	camera.drag_horizontal_enabled = true
	camera.drag_vertical_enabled = true
	player.can_move = true
	if current_enemy != null:
		current_enemy.queue_free()
		current_enemy = null

# CAVE ENTER -> CIRCLE CLOSES ON PLAYER -> CHANGE SCENE -> CIRCLE OPENS
func _on_cave_entered(body: Node2D) -> void:
	if entering_cave or body != player:
		return
	entering_cave = true
	player.can_move = false

	var vp := get_viewport()
	var size := vp.get_visible_rect().size
	var screen_pos: Vector2 = vp.get_canvas_transform() * player.global_position

	var shader := Shader.new()
	shader.code = IRIS_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("aspect", size.x / size.y)
	mat.set_shader_parameter("center", screen_pos / size)
	mat.set_shader_parameter("radius", 2.5)

	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat

	# added to the tree root so it survives the scene change
	var layer := CanvasLayer.new()
	layer.layer = 100
	layer.add_child(rect)
	get_tree().root.add_child(layer)

	var tw := layer.create_tween()
	tw.tween_property(mat, "shader_parameter/radius", 0.0, 0.8)
	tw.tween_callback(get_tree().change_scene_to_file.bind(cave_scene))
	tw.tween_interval(0.1)
	tw.tween_callback(mat.set_shader_parameter.bind("center", Vector2(0.5, 0.5)))
	tw.tween_property(mat, "shader_parameter/radius", 2.5, 0.8)
	tw.tween_callback(layer.queue_free)


func _on_slime_start_math_battle(enemy: Variant) -> void:
	current_enemy = enemy
	player.can_move = true
	# Turn off camera drag so it doesn't fight our centering animation
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	# Find the exact middle point between the player and the enemy
	var midpoint: Vector2 = (player.global_position + enemy.global_position) / 2.0
	
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# set_parallel(true) makes the zoom AND the centering move happen at the exact same time!
	tween.set_parallel(true)
	tween.tween_property(camera, "zoom", battle_zoom, 0.5)
	tween.tween_property(camera, "global_position", midpoint, 0.5)
	
	await tween.finished
	math_window.new_question()
	math_window.popup_centered()



func _on_golem_start_math_battle(enemy: Variant) -> void:
	current_enemy = enemy
	player.can_move = true
	# Turn off camera drag so it doesn't fight our centering animation
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	# Find the exact middle point between the player and the enemy
	var midpoint: Vector2 = (player.global_position + enemy.global_position) / 2.0
	
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	# set_parallel(true) makes the zoom AND the centering move happen at the exact same time!
	tween.set_parallel(true)
	tween.tween_property(camera, "zoom", battle_zoom, 0.5)
	tween.tween_property(camera, "global_position", midpoint, 0.5)
	
	await tween.finished
	math_window.new_question()
	math_window.popup_centered()
