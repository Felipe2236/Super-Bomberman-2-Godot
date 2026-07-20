@tool
extends Node2D

@export_enum("bomb", "flame", "skates", "spiked_bomb", "remote_bomb") var type := "bomb"
@export var current_level: Node2D

var animations := {"bomb": preload("res://resources/power-ups/bomb.tres"),
				   "flame": preload("res://resources/power-ups/flame.tres"),
				   "skates": preload("res://resources/power-ups/skates.tres"),
				   "spiked_bomb": preload("res://resources/power-ups/spiked_bomb.tres"),
				   "remote_bomb": preload("res://resources/power-ups/remote_bomb.tres")}

var player_attributes := {"bomb": "bombs", 
						 "flame": "power",
						 "skates": "speed",
						 "spiked_bomb": "bombs_type",
						 "remote_bomb": "bombs_type",}

var destroyed := false

signal _get_power_up


func setup(_type: String, _current_level: Node2D) -> void:
	type = _type
	current_level = _current_level


func _ready() -> void:
	_get_power_up.connect(current_level.get_power_up)
	$AnimatedSprite2D.sprite_frames = animations[type]
	$AnimatedSprite2D.play("default")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		var attribute = player_attributes[type]
		if type in ["bomb", "flame"]:
			body.set(attribute, body.get(attribute) + 1)
		else:
			body.set(attribute, type.replace("_bomb", ""))
		_get_power_up.emit()
		queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Explosions"):
		$AnimatedSprite2D.play("destroyed")
		$Area2D/CollisionShape2D.set_deferred("disabled", true)
		destroyed = true


func _on_animated_sprite_2d_animation_finished() -> void:
	if destroyed:
		queue_free()
