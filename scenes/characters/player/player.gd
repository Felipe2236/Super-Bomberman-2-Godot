extends CharacterBody2D

var direction: Vector2
var input_direction: String
var speed := 100

@onready var current_level: Node2D = $"../.."
@onready var level_objects_bombs: Node2D = $"../PlayerBombs"
@onready var level_power_ups: Node2D = $"../PowerUps"
@onready var level_destructible_objects: Node2D = $"../DestructibleObjects"
@onready var level_snap: Marker2D = $"../PlayerSnap"

@onready var main_layer: TileMapLayer = $"../../Layers/MainLayer"
@onready var stairs_layer: TileMapLayer = $"../../Layers/StairsLayer"
@onready var move_state_machine: AnimationNodeStateMachinePlayback = $AnimationTree.get("parameters/MoveStateMachine/playback")

var bomb_scene := preload("res://scenes/objects/bomb/bomb.tscn")

var wall_detectors := {"top_left": false, "top": false, "top_right": false, "right": false, "bottom_right": false, "bottom": false, "bottom_left": false, "left": false}

var blocking_h_dir := false
var blocking_v_dir := false

var victory := false

var dead := false


var bombs: int = 1:
	set(value):
		bombs = clamp(value, 1, 9)
		Data.bombs = clamp(value, 1, 9)

var power: int = 1:
	set(value):
		power = clamp(value, 1, 9)
		Data.power = clamp(value, 1, 9)

var bombs_type: String = "normal":
	set(value):
		bombs_type = value
		Data.bombs_type = value


signal _on_player_victory


func _ready() -> void:
	bombs = Data.bombs
	power = Data.power
	bombs_type = Data.bombs_type
	
	_on_player_victory.connect(current_level.player_victory)


func _process(_delta: float) -> void:
	if not dead and not victory:
		get_input()
		move()
	animate()
	detect_nearby_tiles()
	
	if Input.is_key_pressed(KEY_Y):
		for chest in level_destructible_objects.get_children():
			chest.destroy()


func move() -> void:
	velocity = direction * speed
	
	# snap
	if velocity.y < 0 and get_real_velocity().y == 0:
		snap_player("up")
	elif velocity.y > 0 and get_real_velocity().y == 0:
		snap_player("down")
	elif velocity.x < 0 and get_real_velocity().x == 0:
		snap_player("left")
	elif velocity.x > 0 and get_real_velocity().x == 0:
		snap_player("right")
	
	move_and_slide()


func get_input() -> void:
	
	# directions
	if input_direction == "" or input_direction == "vertical":
		if Input.is_action_pressed("up"):
			if wall_detectors["top"] and velocity.y == 0 and not blocking_h_dir and (Input.is_action_pressed("left") or Input.is_action_pressed("right")):
				input_direction = "horizontal"
				direction.y = 0
				blocking_v_dir = true
			else:
				input_direction = "vertical"
				direction.y = -1
				blocking_v_dir = false
		elif Input.is_action_pressed("down"):
			if wall_detectors["bottom"] and velocity.y == 0 and not blocking_h_dir and (Input.is_action_pressed("left") or Input.is_action_pressed("right")):
				input_direction = "horizontal"
				direction.y = 0
				blocking_v_dir = true
			else:
				input_direction = "vertical"
				direction.y = 1
				blocking_v_dir = false
		else:
			direction.y = 0
			input_direction = ""
			blocking_v_dir = false
	
	if input_direction == "" or input_direction == "horizontal":
		if Input.is_action_pressed("left"):
			if wall_detectors["left"] and velocity.x == 0 and not blocking_v_dir and (Input.is_action_pressed("up") or Input.is_action_pressed("down")):
				input_direction = "vertical"
				direction.x = 0
				blocking_h_dir = true
			else:
				input_direction = "horizontal"
				direction.x = -1
				blocking_h_dir = false
		elif Input.is_action_pressed("right"):
			if wall_detectors["right"] and velocity.x == 0 and not blocking_v_dir and (Input.is_action_pressed("up") or Input.is_action_pressed("down")):
				input_direction = "vertical"
				direction.x = 0
				blocking_h_dir = true
			else:
				input_direction = "horizontal"
				direction.x = 1
				blocking_h_dir = false
		else:
			direction.x = 0
			input_direction = ""
			blocking_h_dir = false
	
	if Input.is_action_just_pressed("A"):
		var over_a_bomb := false
		for bomb in level_objects_bombs.get_children():
			if Vector2i(bomb.global_position) == get_current_tile_center():
				over_a_bomb = true
		
		@warning_ignore("integer_division")
		if get_current_tile_center() / Vector2i(16, 16) in stairs_layer.get_used_cells():
			over_a_bomb = true
		
		if not over_a_bomb:
			if len(level_objects_bombs.get_children()) < bombs:
				var pos := get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE) + Vector2i(16, 0)
				var over_a_button := false
				
				for button in current_level.buttons.get_children():
					if Vector2i(button.global_position) == pos:
						over_a_button = true
				
				var over_a_booster := false
				
				if "boosters" in current_level and len(current_level.boosters.get_children()) > 0:
					for booster in current_level.boosters.get_children():
						if Vector2i(booster.global_position) == pos:
							over_a_booster = true
				
				if not over_a_button:
					var bomb = bomb_scene.instantiate()
					if over_a_booster:
						bomb.setup(pos, 99, bombs_type, "player", self, main_layer, stairs_layer, level_power_ups, level_destructible_objects, level_objects_bombs)
						
					else:
						bomb.setup(pos, power, bombs_type, "player", self, main_layer, stairs_layer, level_power_ups, level_destructible_objects, level_objects_bombs)
					level_objects_bombs.add_child(bomb)
					$PlaceBomb.play()
	
	if Input.is_action_just_pressed("B"):
		for bomb in level_objects_bombs.get_children():
			if bomb.type == "remote":
				bomb.active = true
				break
	
	if Input.is_key_pressed(KEY_I):
		bombs_type = "normal"
	if Input.is_key_pressed(KEY_O):
		bombs_type = "spiked"
	if Input.is_key_pressed(KEY_P):
		bombs_type = "remote"


func animate() -> void:
	if not dead and not victory:
		if direction:
			move_state_machine.travel("Walk")
			var direction_animation = Vector2(round(direction.x), round(direction.y))
			$AnimationTree.set("parameters/MoveStateMachine/Idle/blend_position", direction_animation)
			$AnimationTree.set("parameters/MoveStateMachine/Walk/blend_position", direction_animation)
		else:
			move_state_machine.travel("Idle")
	
	if dead and move_state_machine.get_current_node() != "Dead":
		move_state_machine.travel("Dead")
	
	if victory and move_state_machine.get_current_node() != "Victory":
		move_state_machine.travel("Victory")
		$CollisionShape2D.disabled = true
		global_position = level_snap.global_position
		_on_player_victory.emit()


func snap_player(_direction) -> void:
	match _direction:
		"up":
			if (wall_detectors["top_left"] or wall_detectors["top_right"]) and not wall_detectors["top"]:
				if global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER).x + 1 and global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_SIDE).x:
					global_position.x += 0.9
					return
				
				if global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER).x - 1 and global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_SIDE).x:
					global_position.x -= 0.9
					return
			
			elif wall_detectors["top"]:
				if global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_SIDE).x + 1 and not wall_detectors["right"] and not wall_detectors["top_right"]:
					global_position.x += 0.9
					return
				
				if global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_SIDE).x - 1  and not wall_detectors["left"] and not wall_detectors["top_left"]:
					global_position.x -= 0.9
		
		"down":
			if (wall_detectors["bottom_left"] or wall_detectors["bottom_right"]) and not wall_detectors["bottom"]:
				if global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER).x + 1 and global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE).x:
					global_position.x += 0.9
					return
				
				if global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER).x - 1 and global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE).x:
					global_position.x -= 0.9
					return
			
			elif wall_detectors["bottom"]:
				if global_position.x > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE).x + 1 and not wall_detectors["right"] and not wall_detectors["bottom_right"]:
					global_position.x += 0.9
					return
				
				if global_position.x < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE).x - 1 and not wall_detectors["left"] and not wall_detectors["bottom_left"]:
					global_position.x -= 0.9
		
		"left":
			if (wall_detectors["top_left"] or wall_detectors["bottom_left"]) and not wall_detectors["left"]:
				if global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER).y + 1 and global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE).y:
					global_position.y += 0.9
					return
				
				if global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER).x - 1 and global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE).y:
					global_position.y -= 0.9
					return
			
			elif wall_detectors["left"]:
				if global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE).y + 1 and not wall_detectors["bottom"] and not wall_detectors["bottom_left"]:
					global_position.y += 0.9
					return
				
				if global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE).y - 1 and not wall_detectors["top"] and not wall_detectors["top_left"]:
					global_position.y -= 0.9
		
		"right":
			if (wall_detectors["top_right"] or wall_detectors["bottom_right"]) and not wall_detectors["right"]:
				if global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER).y + 1 and global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_RIGHT_SIDE).y:
					global_position.y += 0.9
					return
				
				if global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER).y - 1 and global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_RIGHT_SIDE).y:
					global_position.y -= 0.9
					return
			
			elif wall_detectors["right"]:
				if global_position.y > get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_RIGHT_SIDE).y + 1 and not wall_detectors["bottom"] and not wall_detectors["bottom_right"]:
					global_position.y += 0.9
					return
				
				if global_position.y < get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_RIGHT_SIDE).y - 1 and not wall_detectors["top"] and not wall_detectors["top_right"]:
					global_position.y -= 0.9
	
	if not Input.is_action_pressed("left") and not Input.is_action_pressed("right"):
		blocking_h_dir = false
	if not Input.is_action_pressed("up") and not Input.is_action_pressed("down"):
		blocking_v_dir = false


func detect_nearby_tiles() -> void:
	$WallDetectors.get_child(0).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER) - Vector2i(8, 8)
	$WallDetectors.get_child(1).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_SIDE) - Vector2i(8, 8)
	$WallDetectors.get_child(2).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER) - Vector2i(8, 8)
	$WallDetectors.get_child(3).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_RIGHT_SIDE) - Vector2i(8, 8)
	$WallDetectors.get_child(4).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER) - Vector2i(8, 8)
	$WallDetectors.get_child(5).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE) - Vector2i(8, 8)
	$WallDetectors.get_child(6).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER) - Vector2i(8, 8)
	$WallDetectors.get_child(7).global_position = get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE) - Vector2i(8, 8)
	
	for sprite in $WallDetectors.get_children():
		if sprite.global_position / Vector2(16, 16) in main_layer.get_used_cells():
			sprite.modulate = Color(1, 0, 0, 0.25)
			wall_detectors[wall_detectors.keys()[sprite.get_index()]] = true
		else:
			sprite.modulate = Color(0, 1, 0, 0.25)
			wall_detectors[wall_detectors.keys()[sprite.get_index()]] = false


func get_neighbor_tile_center(_direction: TileSet.CellNeighbor) -> Vector2i:
	var neighbor_global_pos := main_layer.get_neighbor_cell(Vector2i(int(position.x / Data.TILE_SIZE), int(position.y / Data.TILE_SIZE)), _direction) * Vector2i(16, 16)
	return neighbor_global_pos + Vector2i(8, 8)


func get_current_tile_center() -> Vector2i:
	return get_neighbor_tile_center(TileSet.CELL_NEIGHBOR_LEFT_SIDE) + Vector2i(16, 0)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("Explosions") or area.get_parent().is_in_group("Enemies"):
		dead = true


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies") and not body.dead:
		dead = true
