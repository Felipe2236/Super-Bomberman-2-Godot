@tool
extends Node2D

signal _on_button_pressed

@export_range(1, 3) var style := 1:
	set(value):
		$Sprite2D.region_rect = sprite_regions["world_" + str(value)][int(pressed)]
		style = value

var sprite_regions := {"world_1": [Rect2i(120, 120, 16, 16), Rect2i(103, 120, 16, 16)],
					   "world_2": [Rect2i(475, 1, 16, 16), Rect2i(492, 1, 16, 16)],
					   "world_3": [Rect2i(813, 1, 16, 16), Rect2i(796, 1, 16, 16)]}

@export var pressed := false:
	set(value):
		if !Data.current_level.door.opened:
			$Sprite2D.region_rect = sprite_regions["world_" + str(style)][int(value)]
			pressed = value
			if value:
				_on_button_pressed.emit()


func _ready() -> void:
	$Sprite2D.region_rect = Rect2i(120, 120, 16, 16)
	_on_button_pressed.connect(Data.current_level.check_buttons)


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent().is_in_group("Explosions") and not $CooldownTimer.time_left:
		pressed = !pressed
		$CooldownTimer.start()
