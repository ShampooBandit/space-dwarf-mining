class_name MiningOverlay
extends Node2D

@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void: 
	visible = false

func set_frame(dmg: float) -> void:
	visible = true
	if dmg <= 0.2:
		sprite.frame = 1
	elif dmg <= 0.4:
		sprite.frame = 2
	elif dmg <= 0.6:
		sprite.frame = 3
	elif dmg <= 0.8:
		sprite.frame = 4
	else:
		queue_free()
