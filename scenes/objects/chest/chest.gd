@tool
extends StaticBody2D

@export_enum(" ", "bomb", "flame", "skates", "spiked_bomb", "remote_bomb") var content := " "

@onready var level_power_ups: Node2D = $"../../PowerUps"
var power_up_scene := preload("res://scenes/objects/power-up/power_up.tscn")

# * this manages the thumbnail of the content in the editor
var power_ups_texture: CompressedTexture2D = preload("res://graphics/objects/power-ups/87958.png")

var destroyed := false


func _ready() -> void:
	if not Engine.is_editor_hint():
		$Sprite2D.hide()


func _process(_delta: float) -> void:
	update_thumbnail_in_editor()

# *
func update_thumbnail_in_editor() -> void:
	match content:
		"bomb":
			$Sprite2D.texture = power_ups_texture
			$Sprite2D.region_enabled = true
			$Sprite2D.region_rect = Rect2i(0, 48, 16, 16)
		"flame":
			$Sprite2D.texture = power_ups_texture
			$Sprite2D.region_enabled = true
			$Sprite2D.region_rect = Rect2i(16, 48, 16, 16)
		"skates":
			$Sprite2D.texture = power_ups_texture
			$Sprite2D.region_enabled = true
			$Sprite2D.region_rect = Rect2i(16, 64, 16, 16)
		"spiked_bomb":
			$Sprite2D.texture = power_ups_texture
			$Sprite2D.region_enabled = true
			$Sprite2D.region_rect = Rect2i(32, 48, 16, 16)
		"remote_bomb":
			$Sprite2D.texture = power_ups_texture
			$Sprite2D.region_enabled = true
			$Sprite2D.region_rect = Rect2i(112, 48, 16, 16)


func destroy() -> void:
	$AnimatedSprite2D.play("destroyed")
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	destroyed = true


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Explosions"):
		destroy()


func _on_animated_sprite_2d_animation_finished() -> void:
	if content != " " and content != "":
		var power_up = power_up_scene.instantiate()
		power_up.setup(content, get_tree().current_scene)
		power_up.global_position = global_position
		level_power_ups.add_child(power_up)
	queue_free()
