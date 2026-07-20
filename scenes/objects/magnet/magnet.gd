@tool
extends StaticBody2D

var sprite_regions = {"up": Rect2i(1, 120, 16, 16),
					  "right": Rect2i(18, 120, 16, 16),
					  "down": Rect2i(35, 120, 16, 16),
					  "left": Rect2i(52, 120, 16, 16)}


@export_enum("up", "right", "down", "left") var direction := "up":
	set(value):
		direction = value
		$Sprite2D.region_rect = sprite_regions[direction]


@export var magnet_range := 4

var turn_index := 0:
	set(value):
		turn_index = 0 if value > 3 else value
		direction = sprite_regions.keys()[turn_index]


func _ready() -> void:
	$Sprite2D.region_rect = sprite_regions["up"]


func update_magnet_range() -> void:
	for i in range(magnet_range):
		if (i + 1) > magnet_range:
			break
		var axis = 0 if direction in ["left", "right"] else 1
		var target_pos = Data.TILE_SIZE * (i + 1) if direction in ["right", "down"] else -Data.TILE_SIZE * (i + 1)
		match axis:
			0:
				if Vector2(global_position.x + target_pos, global_position.y) / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in Data.current_level.main_layer.get_used_cells() + Data.current_level.stairs_layer.get_used_cells():
					var true_radius: int = Data.TILE_SIZE * i
					set_collision_shape(true_radius)
					break
				
				if len(Data.current_level.destructible_objects.get_children()) > 0:
					var to_continue := false
					for destructible_obj in Data.current_level.destructible_objects.get_children():
						if destructible_obj.global_position == Vector2(global_position.x + target_pos, global_position.y):
							var true_radius: int = Data.TILE_SIZE * (i + 1)
							set_collision_shape(true_radius)
							to_continue = true
							break
					if to_continue:
						break
				
				if len(Data.current_level.indestructible_objects.get_children()) > 0:
					var to_continue := false
					for indestructible_obj in Data.current_level.indestructible_objects.get_children():
						if indestructible_obj.global_position == Vector2(global_position.x + target_pos, global_position.y):
							var true_radius: int = Data.TILE_SIZE * (i + 1)
							set_collision_shape(true_radius)
							to_continue = true
							break
					if to_continue:
						break
			1:
				if Vector2(global_position.x, global_position.y + target_pos) / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in Data.current_level.main_layer.get_used_cells() + Data.current_level.stairs_layer.get_used_cells():
					var true_radius: int = Data.TILE_SIZE * i
					set_collision_shape(true_radius)
					break
				
				if len(Data.current_level.destructible_objects.get_children()) > 0:
					var to_continue := false
					for destructible_obj in Data.current_level.destructible_objects.get_children():
						if destructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
							var true_radius: int = Data.TILE_SIZE * (i + 1)
							set_collision_shape(true_radius)
							to_continue = true
							break
					if to_continue:
						break
				
				if len(Data.current_level.player_bombs.get_children()) > 0:
					var to_continue := false
					for destructible_obj in Data.current_level.player_bombs.get_children():
						if destructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
							var true_radius: int = Data.TILE_SIZE * (i + 1)
							set_collision_shape(true_radius)
							to_continue = true
							break
					if to_continue:
						break
				
				if len(Data.current_level.indestructible_objects.get_children()) > 0:
					var to_continue := false
					for indestructible_obj in Data.current_level.indestructible_objects.get_children():
						if indestructible_obj.global_position == Vector2(global_position.x, global_position.y + target_pos):
							var true_radius: int = Data.TILE_SIZE * (i + 1)
							set_collision_shape(true_radius)
							to_continue = true
							break
					if to_continue:
						break
		
		if (i + 1) == magnet_range:
			var true_radius: int = Data.TILE_SIZE * (i + 1)
			set_collision_shape(true_radius)

# adapts the collision_shape of the attraction area
func set_collision_shape(true_radius: int) -> void:
	match direction:
		"right":
			$"AttractionArea2D/CollisionShape2D".shape.size.x = true_radius
			$"AttractionArea2D/CollisionShape2D".shape.size.y = 16
			$"AttractionArea2D/CollisionShape2D".position.y = 0
			$"AttractionArea2D/CollisionShape2D".position.x += (true_radius + 16) / 2.0
		"left":
			$"AttractionArea2D/CollisionShape2D".shape.size.x = true_radius
			$"AttractionArea2D/CollisionShape2D".shape.size.y = 16
			$"AttractionArea2D/CollisionShape2D".position.y = 0
			$"AttractionArea2D/CollisionShape2D".position.x -= (true_radius + 16) / 2.0
		"down":
			$"AttractionArea2D/CollisionShape2D".shape.size.y = true_radius
			$"AttractionArea2D/CollisionShape2D".shape.size.x = 16
			$"AttractionArea2D/CollisionShape2D".position.x = 0
			$"AttractionArea2D/CollisionShape2D".position.y += (true_radius + 16) / 2.0
		"up":
			$"AttractionArea2D/CollisionShape2D".shape.size.y = true_radius
			$"AttractionArea2D/CollisionShape2D".shape.size.x = 16
			$"AttractionArea2D/CollisionShape2D".position.x = 0
			$"AttractionArea2D/CollisionShape2D".position.y -= (true_radius + 16) / 2.0


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Explosions"):
		turn_index += 1
		$AttractionArea2D/CollisionShape2D.set_deferred("disabled", false)
		update_magnet_range()


func _on_attraction_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().get_parent() == Data.current_level.player_bombs:
		$AttractionArea2D/CollisionShape2D.set_deferred("disabled", true)
