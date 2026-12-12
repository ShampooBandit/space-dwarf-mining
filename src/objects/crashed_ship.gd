extends CharacterBody2D

func _ready() -> void:
	velocity.y = 80

func _process(delta: float) -> void:
	move_and_slide()
	
	if get_last_slide_collision():
		velocity.y = 0
		collision_layer = 0
		collision_mask = 0
