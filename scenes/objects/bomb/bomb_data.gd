class_name BombData extends Resource

@export var texture: CompressedTexture2D
@export var fuse_time := 3.0
@export var radius := 1
@export_enum("normal", "remote", "spiked") var type := "normal"
@export var parent := "player"
