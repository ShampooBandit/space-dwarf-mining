class_name Player extends CharacterBody2D

signal BreakBlock

const OVERLAY = preload("res://src/world/mining_overlay.tscn")

@export var speed := 100.0
@export var gravity := 300.0
@export var jump_impulse := 200.0

@export var ship: CharacterBody2D = null

@onready var animation_player : AnimatedSprite2D = $AnimatedSprite2D
@onready var drill := $Drill
@onready var target := $ColorRect

var h_flip := false
var aim := Vector2.ZERO
var selected_tile := Vector2i(17, 12)

var target_tile := Vector2i.ZERO
var target_tile_id := -1
var mining_range: int = 48
var mining_power: int = 2
var mining_speed: int = 30
var mine_cell := Vector2i.ZERO
var mine_hp: int = 0
var mine_progress: int = 0
var mine_cooldown: int = 0
var mining_overlay : MiningOverlay = null

func _ready() -> void:
	if ship:
		global_position = ship.global_position

func _process(delta: float) -> void:
	aim_at_nearest_tile()
	
	mine_cooldown -= 1
	if Input.is_action_pressed("mining") and target.visible and mine_cooldown <= 0:
		mine(target_tile, delta)

func aim_at_nearest_tile() -> void:
	target.global_position = target_tile - Vector2i(4, 4)
	
	if global_position.distance_to(target.global_position) <= mining_range and target_tile_id > -1:
		target.visible = true
	else:
		target.visible = false

func mine(cell: Vector2i, delta: float) -> void:
	if cell != mine_cell:
		mine_cell = cell
		mine_progress = 0
		mine_hp = 10
		print("Setting mine hp: " + str(mine_hp))

	mine_progress += mining_power
	mine_cooldown = mining_speed

	update_mining_overlay()
	
	if mine_progress >= mine_hp:
		mine_progress = 0
		BreakBlock.emit(mine_cell)

func update_mining_overlay() -> void:
	if !mining_overlay:
		mining_overlay = OVERLAY.instantiate()
		add_child(mining_overlay)
	
	mining_overlay.global_position = target_tile
	mining_overlay.set_frame(float(mine_progress)/mine_hp)
