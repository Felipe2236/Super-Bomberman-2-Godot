class_name Enemy extends CharacterBody2D

@onready var state_machine: AnimationNodeStateMachinePlayback = $AnimationTree.get("parameters/StateMachine/playback")

@export var lives := 1
var dead := false


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Explosions") and not $InvencibilityTimer.time_left:
		lives -= 1
		$InvencibilityTimer.start()
		if lives <= 0:
			die()


func die() -> void:
	dead = true
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	state_machine.travel("Dead")
