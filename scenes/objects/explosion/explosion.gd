extends Node2D

@onready var current_level: Level = Data.current_level

@export var radius: int
@export var main_layer: TileMapLayer
@export var stairs_layer: TileMapLayer
var level_power_ups: Node2D
var level_destructible_objects: Node2D
var level_player_bombs: Node2D

var parent_type: String

var animations := {"up": preload("res://resources/explosion/explosion_up.tres"),
				   "down": preload("res://resources/explosion/explosion_down.tres"),
				   "left": preload("res://resources/explosion/explosion_left.tres"),
				   "right": preload("res://resources/explosion/explosion_right.tres"),
				   "horizontal": preload("res://resources/explosion/explosion_horizontal.tres"),
				   "vertical": preload("res://resources/explosion/explosion_vertical.tres")}


func setup(pos: Vector2, _radius: int, _parent_type: String, _main_layer: TileMapLayer, _stairs_layer: TileMapLayer, _level_power_ups: Node2D, _level_destructible_objects: Node2D, _level_player_bombs: Node2D) -> void:
	global_position = pos
	radius = _radius
	parent_type = _parent_type
	main_layer = _main_layer
	stairs_layer = _stairs_layer
	level_power_ups = _level_power_ups
	level_destructible_objects = _level_destructible_objects
	level_player_bombs = _level_player_bombs
	create_sprites()


func _ready() -> void:
	if parent_type == "spiked":
		z_index = 2
	for animated_sprite in $AnimatedSprites.get_children():
		animated_sprite.play("default")


func _process(_delta: float) -> void:
	var counter = 0
	for animated_sprite in $AnimatedSprites.get_children():
		if not animated_sprite.is_playing():
			counter += 1
		if counter == len($AnimatedSprites.get_children()):
			queue_free()


func create_sprites() -> void:
	for dir in ["left", "right", "up", "down"]:
		for i in range(radius):
			if (i + 1) > radius:
				break
			var axis = 0 if dir in ["left", "right"] else 1
			var target_pos = Data.TILE_SIZE * (i + 1) if dir in ["right", "down"] else -Data.TILE_SIZE * (i + 1)
			match axis:
				0:
					if Vector2(global_position.x + target_pos, global_position.y) / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in main_layer.get_used_cells() + stairs_layer.get_used_cells():
						var true_radius: int = Data.TILE_SIZE * i
						set_collision_shapes(true_radius, dir)
						break
					
					if parent_type != "spiked":
						if len(level_power_ups.get_children()) > 0:
							var to_continue := false
							for power_up in level_power_ups.get_children():
								if power_up.global_position == Vector2(global_position.x + target_pos, global_position.y):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(level_destructible_objects.get_children()) > 0:
							var to_continue := false
							for destructible_obj in level_destructible_objects.get_children():
								if destructible_obj.global_position == Vector2(global_position.x + target_pos, global_position.y):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(level_player_bombs.get_children()) > 0:
							var to_continue := false
							for destructible_obj in level_player_bombs.get_children():
								if destructible_obj.global_position == Vector2(global_position.x + target_pos, global_position.y):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(Data.current_level.indestructible_objects.get_children()) > 0:
							var to_continue := false
							for indestructible_obj in Data.current_level.indestructible_objects.get_children():
								if indestructible_obj.global_position == Vector2(global_position.x + target_pos, global_position.y):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
				1:
					if Vector2(global_position.x, global_position.y + target_pos) / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in main_layer.get_used_cells() + stairs_layer.get_used_cells():
						var true_radius: int = Data.TILE_SIZE * i
						set_collision_shapes(true_radius, dir)
						break
					
					if parent_type != "spiked":
						if len(level_power_ups.get_children()) > 0:
							var to_continue := false
							for power_up in level_power_ups.get_children():
								if power_up.global_position == Vector2(global_position.x, global_position.y + target_pos):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(level_destructible_objects.get_children()) > 0:
							var to_continue := false
							for destructible_obj in level_destructible_objects.get_children():
								if destructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(level_player_bombs.get_children()) > 0:
							var to_continue := false
							for destructible_obj in level_player_bombs.get_children():
								if destructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
						
						if len(Data.current_level.indestructible_objects.get_children()) > 0:
							var to_continue := false
							for indestructible_obj in Data.current_level.indestructible_objects.get_children():
								if indestructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
									var true_radius: int = Data.TILE_SIZE * (i + 1)
									set_collision_shapes(true_radius, dir)
									to_continue = true
									break
							if to_continue:
								break
					
			var animated_sprite = AnimatedSprite2D.new()
			$AnimatedSprites.add_child(animated_sprite)
			animated_sprite.position[axis] += target_pos
			animated_sprite.sprite_frames = animations[["horizontal", "vertical"][axis]] if (i + 1) < radius else animations[dir]
			animated_sprite.z_index = 0
			
			if (i + 1) == radius:
				var true_radius: int = Data.TILE_SIZE * (i + 1)
				set_collision_shapes(true_radius, dir)
				#get_node(dir.capitalize()).shape.size[axis] = true_radius
				#get_node(dir.capitalize()).position[axis] += true_radius / 2.0 if dir in ["right", "down"] else -(true_radius / 2.0)


# adapts the collision_shapes of every side of the explosion
func set_collision_shapes(true_radius: int, dir: String) -> void:
	if dir == "right":
		$"Right/CollisionShape2D".shape.size.x = true_radius
		$"Right/CollisionShape2D".position.x += true_radius / 2.0
	if dir == "left":
		$"Left/CollisionShape2D".shape.size.x = true_radius
		$"Left/CollisionShape2D".position.x -= true_radius / 2.0
	if dir == "down":
		$"Down/CollisionShape2D".shape.size.y = true_radius
		$"Down/CollisionShape2D".position.y += true_radius / 2.0
	if dir == "up":
		$"Up/CollisionShape2D".shape.size.y = true_radius
		$"Up/CollisionShape2D".position.y -= true_radius / 2.0
