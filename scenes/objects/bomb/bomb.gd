@tool
extends CharacterBody2D

@export var radius := 1
@export_enum("normal", "remote", "spiked") var type := "normal"
@export var parent := "player"
@export var parent_node: CharacterBody2D
@export var main_layer: TileMapLayer
@export var stairs_layer: TileMapLayer
@export var level_power_ups: Node2D
@export var level_destructible_objects: Node2D
@export var level_player_bombs: Node2D

@onready var current_level: Node2D = get_tree().current_scene

var explosion_scene := preload("res://scenes/objects/explosion/explosion.tscn")
var active := false

# This is used when the bomb is attracted by a magnet
var direction := 0

var magnet_detected := false

var gone_up := false

signal _on_player_bomb_exploded


func setup(pos: Vector2i, _radius: int, _type: String, _parent: String, _parent_node: CharacterBody2D, _main_layer: TileMapLayer, _stairs_layer: TileMapLayer, _level_power_ups: Node2D, _level_destructible_objects: Node2D, _level_player_bombs: Node2D) -> void:
	global_position = pos
	radius = _radius
	type = _type
	parent = _parent
	parent_node = _parent_node
	main_layer = _main_layer
	stairs_layer = _stairs_layer
	level_power_ups = _level_power_ups
	level_destructible_objects = _level_destructible_objects
	level_player_bombs = _level_player_bombs


func _ready() -> void:
	_on_player_bomb_exploded.connect(current_level.bomb_has_exploded)
	$AnimationPlayer.play(type)
	if type != "remote":
		$ExplosionTimer.start()


func _process(_delta: float) -> void:
	if get_index() == 0 and active:
		var tween = get_tree().create_tween()
		tween.tween_interval(0.1)
		tween.tween_callback(explode)
	elif get_index() > 0 and active:
		var flag := false
		var bombs = get_parent().get_children()
		for i in range(get_index(), len(bombs) - 1):
			if i < len(bombs):
				bombs.remove_at(i)
		for bomb in bombs:
			if bomb.active:
				flag = true
		if flag:
			var tween = get_tree().create_tween()
			tween.tween_interval(0.1)
			tween.tween_callback(explode)
	
	if velocity != Vector2.ZERO:
		move_and_slide()


func explode() -> void:
	global_position = Vector2(round(global_position.x), round(global_position.y))
	var explosion = explosion_scene.instantiate()
	explosion.setup(global_position, radius, type, main_layer, stairs_layer, level_power_ups, level_destructible_objects, level_player_bombs)
	$"../..".add_child(explosion)
	_on_player_bomb_exploded.emit()
	queue_free()


func _on_explosion_timer_timeout() -> void:
	active = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		set_collision_layer_value(4, true)
	if body.is_in_group("Enemies"):
		set_collision_layer_value(5, true)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("Explosions"):
		$ChainExplosion.start()
	elif area.get_parent().is_in_group("Magnets"):
		var magnet: Node2D = area.get_parent()
		direction = int(rad_to_deg(global_position.angle_to_point(magnet.global_position)))
		match direction:
			90:
				velocity.y = 64
			180:
				velocity.x = -64
			-90:
				velocity.y = -64
			0:
				velocity.x = 64


func _on_chain_explosion_timeout() -> void:
	active = true


func _on_magnet_detection_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Magnets") and not magnet_detected:
		velocity = Vector2.ZERO
		match direction:
			# up
			90:
				global_position.y -= 2
				$MagnetBounceTimer.start()
			
			# right
			180:
				global_position.x += 2
				$MagnetBounceTimer.start()
			
			# down
			-90:
				global_position.y += 2
				$MagnetBounceTimer.start()
			
			# left
			0:
				global_position.x -= 2
				$MagnetBounceTimer.start()
		
		magnet_detected = true


func _on_magnet_bounce_timer_timeout() -> void:
	if not gone_up:
		match direction:
			90:
				global_position.y += 2
			180:
				global_position.x -= 2
			-90:
				global_position.y -= 2
			0:
				global_position.x += 2
		
		global_position = Vector2(round(global_position.x), round(global_position.y))
		
		gone_up = true
		$MagnetBounceTimer.start()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies"):
		set_collision_layer_value(5, false)
