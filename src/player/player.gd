class_name Player extends CharacterBody2D

@export var speed := 100.0
@export var gravity := 300.0
@export var jump_impulse := 200.0

@onready var animation_player : AnimatedSprite2D = $AnimatedSprite2D
@onready var drill := $Drill
@onready var target := $ColorRect

var h_flip := false
var target_tile := Vector2i.ZERO
var aim := Vector2.ZERO
var selected_tile := Vector2i(17, 12)

func _process(_delta: float) -> void:
	aim = Input.get_vector("right_stick_left", "right_stick_right", "right_stick_up", "right_stick_down")
	
	drill.rotation = aim.angle()
	
	aim_at_nearest_tile()

func aim_at_nearest_tile() -> void:
	target.global_position = target_tile - Vector2i(4, 4)
