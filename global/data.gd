extends Node2D

const TILE_SIZE := 16

var bombs := 2
var power := 2
var bombs_type := "normal"

var score := 0

@onready var current_level: Level = get_parent().get_child(1)
