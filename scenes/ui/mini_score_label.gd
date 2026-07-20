extends Node2D

var textures := {100: "res://graphics/ui/enemies score/100.png",
				200: "res://graphics/ui/enemies score/200.png",
				400: "res://graphics/ui/enemies score/400.png"}

var target_position: Vector2
var score: int

signal _on_mini_score_label_enemy_died


func setup(pos, _score) -> void:
	target_position = pos
	score = _score


func _ready() -> void:
	global_position = target_position
	$Sprite2D.visible = true
	$Sprite2D.texture = load(textures[score])
	$AnimationPlayer.play("default")
	
	_on_mini_score_label_enemy_died.connect(Data.current_level.check_buttons)


func dissapear() -> void:
	_on_mini_score_label_enemy_died.emit()
	queue_free()
