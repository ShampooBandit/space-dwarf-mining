class_name OxygenTank
extends Node2D

@export var Owner : Node2D

var capacity: float = 30.0
var current_volume: float = 30.0
var consumption_rate: float = 1.0
var refill_rate: float = 3.0
var filling: bool = false
var fade_timer: int = 0

func _process(delta: float) -> void:
	if filling:
		current_volume = minf(capacity, current_volume + (refill_rate * delta))
		if current_volume == capacity:
			fade_timer -= 1
			if fade_timer <= 0:
				visible = false
	else:
		visible = true
		fade_timer = 60
		current_volume = maxf(0.0, current_volume - (consumption_rate * delta))
	queue_redraw()

func _draw() -> void:
	draw_arc(position - Vector2(0, 16), 6, 0, (current_volume / capacity) * TAU, 16, Color.LIGHT_SKY_BLUE, 3)

func _on_refill_area_entered(area: Area2D) -> void:
	filling = true

func _on_refill_area_exited(area: Area2D) -> void:
	filling = false
