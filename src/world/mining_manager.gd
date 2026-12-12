class_name MiningManager
extends Node

@export var ground: TileMapLayer
@export var player: Player

func _ready() -> void:
	player.BreakBlock.connect(_on_player_break_block)

func _process(delta: float) -> void:
	var tile = get_target_tile_position()
	player.target_tile = tile[0]
	player.target_tile_id = tile[1] 

func get_target_tile_position() -> Array:
	var tile_pos := ground.local_to_map(ground.get_local_mouse_position())
	
	if ground.get_cell_source_id(tile_pos) > -1:
		return [ground.map_to_local(tile_pos), get_tile_id(ground.get_cell_atlas_coords(tile_pos))]
	
	return [Vector2i.ZERO, -1]

func get_tile_id(coord: Vector2i) -> int:
	match coord:
		Vector2i(3, 12):
			return 0
		Vector2i(3, 3):
			return 1
		Vector2i(17, 3):
			return 2
		_:
			return -1

func _on_player_break_block(cell: Vector2i) -> void:
	ground.set_cell(ground.local_to_map(cell), 0, Vector2i(5, 0))
