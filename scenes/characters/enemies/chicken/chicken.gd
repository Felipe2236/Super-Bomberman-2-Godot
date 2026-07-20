extends Enemy

var speed := 20
var current_direction := "down"
var last_direction := "down"
var direction: Vector2

var wall_detectors := {"left": false, "right": false, "up": false, "down": false}

@export var main_layer: TileMapLayer
@export var level_destructible_objects: Node2D
var current_level: Node2D

## Triggers the flash shader.
@export var blinking := false

## The score given to the player when the enemy dies.
@export var score := 100

signal _on_enemy_dying_sound
signal _on_enemy_create_score(score)


func _ready() -> void:
	current_level = get_tree().current_scene
	_on_enemy_dying_sound.connect(current_level.enemy_dies)
	_on_enemy_create_score.connect(current_level.create_score_label)


func _process(_delta: float) -> void:
	if main_layer != null:
		detect_nearby_tiles()
		update_sprites()
	if not dead:
		change_direction()
		move()
		animate()
	if dead:
		update_flash_shader()


func change_direction() -> void:
	if velocity == Vector2.ZERO and not $ChangeDirectionTimer.time_left:
		$ChangeDirectionTimer.start()
	if velocity != Vector2.ZERO:
		last_direction = current_direction
		$ChangeDirectionTimer.stop()
	match current_direction:
		"left":
			direction = Vector2(-1, 0)
		"right":
			direction = Vector2(1, 0)
		"up":
			direction = Vector2(0, -1)
		"down":
			direction = Vector2(0, 1)


func move() -> void:
	velocity = direction * speed
	move_and_slide()


func animate() -> void:
	var direction_animation = Vector2(round(direction.x), round(direction.y))
	$AnimationTree.set("parameters/StateMachine/Move/blend_position", direction_animation)


func detect_nearby_tiles() -> void:
	wall_detectors["left"] = main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_LEFT_SIDE) in main_layer.get_used_cells()
	wall_detectors["right"] = main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_RIGHT_SIDE) in main_layer.get_used_cells()
	wall_detectors["up"] = main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_TOP_SIDE) in main_layer.get_used_cells()
	wall_detectors["down"] = main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_BOTTOM_SIDE) in main_layer.get_used_cells()
	
	for object in level_destructible_objects.get_children():
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_LEFT_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(object.global_position):
			wall_detectors["left"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_RIGHT_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(object.global_position):
			wall_detectors["right"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_TOP_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(object.global_position):
			wall_detectors["up"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_BOTTOM_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(object.global_position):
			wall_detectors["down"] = true
	
	for bomb in level_destructible_objects.get_children():
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_LEFT_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(bomb.global_position):
			wall_detectors["left"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_RIGHT_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(bomb.global_position):
			wall_detectors["right"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_TOP_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(bomb.global_position):
			wall_detectors["up"] = true
		if (main_layer.get_neighbor_cell(Vector2i(int(global_position.x / Data.TILE_SIZE), int(global_position.y / Data.TILE_SIZE)), TileSet.CELL_NEIGHBOR_BOTTOM_SIDE) * Vector2i(Data.TILE_SIZE, Data.TILE_SIZE)) + Vector2i(8, 8) == Vector2i(bomb.global_position):
			wall_detectors["down"] = true


func update_sprites() -> void:
	if wall_detectors["up"]:
		$WallDetectors/Sprite2D.modulate = Color(1, 0, 0, 0.25)
	else:
		$WallDetectors/Sprite2D.modulate = Color(0, 1, 0, 0.25)
	
	if wall_detectors["right"]:
		$WallDetectors/Sprite2D2.modulate = Color(1, 0, 0, 0.25)
	else:
		$WallDetectors/Sprite2D2.modulate = Color(0, 1, 0, 0.25)
	
	if wall_detectors["down"]:
		$WallDetectors/Sprite2D3.modulate = Color(1, 0, 0, 0.25)
	else:
		$WallDetectors/Sprite2D3.modulate = Color(0, 1, 0, 0.25)
	
	if wall_detectors["left"]:
		$WallDetectors/Sprite2D4.modulate = Color(1, 0, 0, 0.25)
	else:
		$WallDetectors/Sprite2D4.modulate = Color(0, 1, 0, 0.25)


func update_flash_shader() -> void:
	$AnimatedSprite2D.material.set_shader_parameter("active", blinking)


func _on_change_direction_timer_timeout() -> void:
	var posible_directions := []
	for dir in wall_detectors.keys():
		if not wall_detectors[dir]:
			posible_directions.append(dir)
	if posible_directions != []:
		current_direction = posible_directions.pick_random()
	else:
		push_error("Chicken doesn't have posible directions to take. chicken.gd:130")


func _on_animation_tree_animation_finished(_anim_name: StringName) -> void:
	$AnimatedSprite2D.visible = false
	$ExplosionEffect.visible = true
	$ExplosionEffect.play("default")
	_on_enemy_dying_sound.emit()


func _on_explosion_effect_animation_finished() -> void:
	_on_enemy_create_score.emit(global_position, score)
	Data.score += score
	queue_free()
