extends StaticBody2D

var opened := false


func open() -> void:
	opened = true
	$AnimatedSprite2D.play("opening")
	$CollisionShape2D.set_deferred("disabled", true)


func _on_area_2d_body_entered(body: Node2D) -> void:
	body.victory = true
