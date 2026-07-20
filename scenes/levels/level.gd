class_name Level
extends Node2D

@onready var main_layer: TileMapLayer = $Layers/MainLayer
@onready var stairs_layer: TileMapLayer = $Layers/StairsLayer

@onready var power_ups: Node2D = $Objects/PowerUps
@onready var destructible_objects: Node2D = $Objects/DestructibleObjects
@onready var indestructible_objects: Node2D = $Objects/IndestructibleObjects
@onready var player_bombs: Node2D = $Objects/PlayerBombs
@onready var buttons: Node2D = $Objects/Buttons

@onready var objects: Node2D = $Objects
@onready var enemies: Node2D = $Objects/Enemies

@onready var boosters: Node2D = $Objects/Boosters

@onready var door: StaticBody2D = $Objects/Door/Exit

var mini_score_label_scene := preload("res://scenes/ui/mini_score_label.tscn")

func _ready() -> void:
	$ColorRect.visible = true
	for magnet in indestructible_objects.get_children():
		if magnet.has_method("update_magnet_range"):
			magnet.update_magnet_range()


func bomb_has_exploded() -> void:
	if $SFX/BombExplosion.playing:
		$SFX/BombExplosion.stop()
	$SFX/BombExplosion.play()


func enemy_dies() -> void:
	if $SFX/EnemyDies.playing:
		$SFX/EnemyDies.stop()
	$SFX/EnemyDies.play()


func create_score_label(pos: Vector2, score: int):
	var mini_score_label = mini_score_label_scene.instantiate()
	mini_score_label.setup(pos, score)
	$UI.add_child(mini_score_label)


func get_power_up() -> void:
	if $SFX/ItemGet.playing:
		$SFX/ItemGet.stop()
	$SFX/ItemGet.play()


func check_buttons() -> void:
	var all_pressed := true
	for button in buttons.get_children():
		if not button.pressed:
			all_pressed = false
	
	if len(buttons.get_children()) == 0:
		all_pressed = false
	
	if all_pressed and not enemies.get_children():
		$Timers/DoorTimer.start()


func open_door() -> void:
	if not $Objects/Door/Exit.opened:
		$Objects/Door/Exit.open()
		$SFX/ExitOpens.play()


func player_victory() -> void:
	$SFX/StageClear.play()


func _on_timer_timeout() -> void:
	open_door()
