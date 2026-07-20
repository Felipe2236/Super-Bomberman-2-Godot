class_name Dynamite
extends StaticBody2D

var explosion_scene := preload("res://scenes/objects/explosion/explosion.tscn")
@export var radius := 2
@export_enum("normal", "spiked") var explosion_type := "normal"

signal _on_player_bomb_exploded


func _ready() -> void:
	_on_player_bomb_exploded.connect(Data.current_level.bomb_has_exploded)


func explode() -> void:
	var distance = Data.TILE_SIZE * 2
	var distance_2 = Data.TILE_SIZE
	var positions_list = [global_position, Vector2(global_position.x + distance, global_position.y), Vector2(global_position.x - distance, global_position.y), Vector2(global_position.x, global_position.y - distance), Vector2(global_position.x, global_position.y + distance)]
	var positions_list_2 = [global_position, Vector2(global_position.x + distance_2, global_position.y), Vector2(global_position.x - distance_2, global_position.y), Vector2(global_position.x, global_position.y - distance_2), Vector2(global_position.x, global_position.y + distance_2)]
	
	for i in range(positions_list.size()):
		if not positions_list[i] / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in Data.current_level.main_layer.get_used_cells() + Data.current_level.stairs_layer.get_used_cells() and not positions_list_2[i] / Vector2(Data.TILE_SIZE, Data.TILE_SIZE) in Data.current_level.main_layer.get_used_cells() + Data.current_level.stairs_layer.get_used_cells():
			var explosion = explosion_scene.instantiate()
			explosion.setup(positions_list[i], radius, explosion_type, Data.current_level.main_layer, Data.current_level.stairs_layer, Data.current_level.power_ups, Data.current_level.destructible_objects, Data.current_level.player_bombs)
			Data.current_level.objects.call_deferred("add_child", explosion)
			_on_player_bomb_exploded.emit()


func _on_area_2d_area_entered(_area: Area2D) -> void:
	explode()
	queue_free()
