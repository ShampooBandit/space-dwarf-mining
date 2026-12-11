class_name ChunkManager
extends Node

enum TileIds {
	AIR = -1,
	GRASS,
	DIRT,
	STONE
}

const CHUNK_SIZE := 32
const LOAD_RADIUS := 3
const UNLOAD_RADIUS := 4
const CHUNKS_PER_FRAME := 2

const SURFACE_AMPLITUDE := 24.0
const DIRT_DEPTH := 6
const CAVE_START := 4
const CAVE_FADE := 20.0
const CAVE_THRESHOLD := 0.35

@export var ground: TileMapLayer
@export var player: Player
@export var world_seed := 12345

var surface_noise := FastNoiseLite.new()
var cave_noise := FastNoiseLite.new()

var loaded: Dictionary[Vector2i, bool] = {}
var load_queue: Array[Vector2i] = []
var last_player_chunk := Vector2i(1 << 30, 1 << 30)

var saved_chunks: Dictionary[Vector2i, PackedInt32Array] = {}

func _ready() -> void:
	surface_noise.seed = world_seed
	surface_noise.frequency = 0.01
	surface_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	surface_noise.fractal_octaves = 3
	
	cave_noise.seed = world_seed + 1
	cave_noise.frequency = 0.02
	
	player.position.y -= 256

func _process(_delta: float) -> void:
	if player:
		var pc := world_to_chunk(player.global_position)
		if pc != last_player_chunk:
			last_player_chunk = pc
			_refresh_wanted(pc)
		
		for i in mini(CHUNKS_PER_FRAME, load_queue.size()):
			load_chunk(load_queue.pop_front())
		
		player.target_tile = get_target_tile_position()
		
		if Input.is_action_pressed("mining"):
			ground.set_cell(ground.local_to_map(player.target_tile), 0, Vector2i(5, 0))
		elif Input.is_action_pressed("right_click"):
			ground.set_cell(ground.local_to_map(player.target_tile), 0, player.selected_tile)

# Coordinates

func cell_to_chunk(cell: Vector2i) -> Vector2i:
	return Vector2i(
		floori(cell.x / float(CHUNK_SIZE)),
		floori(cell.y / float(CHUNK_SIZE))
	)

func world_to_chunk(world_pos: Vector2) -> Vector2i:
	return cell_to_chunk(ground.local_to_map(ground.to_local(world_pos)))

func get_target_tile_position() -> Vector2i:
	var tile_pos := ground.local_to_map(ground.get_local_mouse_position())
	
	if ground.get_cell_source_id(tile_pos) > -1:
		return ground.map_to_local(tile_pos)
	
	return Vector2i.ZERO

func get_atlas_coords(t: int) -> Vector2i:
	match t:
		TileIds.GRASS:
			return Vector2i(3, 12)
		TileIds.DIRT:
			return Vector2i(3, 3)
		TileIds.STONE:
			return Vector2i(17, 3)
		_:
			return Vector2i(5, 0)

# Streaming

func _refresh_wanted(center: Vector2i) -> void:
	load_queue.clear()
	for cx in range(center.x - LOAD_RADIUS, center.x + LOAD_RADIUS + 1):
		for cy in range(center.y - LOAD_RADIUS, center.y + LOAD_RADIUS + 1):
			var c := Vector2i(cx, cy)
			if not loaded.has(c):
				load_queue.append(c)
	load_queue.sort_custom(func(a, b): return a.distance_squared_to(center) < b.distance_squared_to(center))
	
	for c in loaded.keys():
		if maxi(absi(c.x - center.x), absi(c.y - center.y)) > UNLOAD_RADIUS:
			unload_chunk(c)

func load_chunk(c: Vector2i) -> void:
	if loaded.has(c):
		return
	
	if not saved_chunks.has(c) and _is_sky_chunk(c):
		loaded[c] = false
		return
	
	var tiles := _get_chunk_tiles(c)
	var origin := c * CHUNK_SIZE
	var placed_any := false
	for y in CHUNK_SIZE:
		for x in CHUNK_SIZE:
			var t := tiles[y * CHUNK_SIZE + x]
			ground.set_cell(origin + Vector2i(x, y), 0, get_atlas_coords(t))
			placed_any = true
	loaded[c] = placed_any

func unload_chunk(c: Vector2i) -> void:
	#save_chunk_if_modified(c)
	if loaded[c]:
		var origin := c * CHUNK_SIZE
		for x in CHUNK_SIZE:
			for y in CHUNK_SIZE:
				ground.erase_cell(origin + Vector2i(x, y))
	loaded.erase(c)

# Generation

func surface_y(x: int) -> int:
	return roundi(surface_noise.get_noise_1d(x) * SURFACE_AMPLITUDE)

func _is_sky_chunk(c: Vector2i) -> bool:
	return c.y * CHUNK_SIZE + CHUNK_SIZE - 1 < -SURFACE_AMPLITUDE

func _tile_at(cell: Vector2i, surf: int) -> int:
	var depth := cell.y - surf
	if depth < 0:
		return TileIds.AIR
	
	var t := clampf((depth - CAVE_START) / CAVE_FADE, 0.0, 1.0)
	var threshold := lerpf(1.0, CAVE_THRESHOLD, t)
	if cave_noise.get_noise_2d(cell.x, cell.y) > threshold:
		return TileIds.AIR
	
	if depth == 0: return TileIds.GRASS
	if depth < DIRT_DEPTH: return TileIds.DIRT
	return TileIds.STONE

func _get_chunk_tiles(c: Vector2i) -> PackedInt32Array:
	if saved_chunks.has(c):
		return saved_chunks[c]
	
	var out := PackedInt32Array()
	out.resize(CHUNK_SIZE * CHUNK_SIZE)
	var origin := c * CHUNK_SIZE
	
	for x in CHUNK_SIZE:
		var surf := surface_y(origin.x + x)
		for y in CHUNK_SIZE:
			out[y * CHUNK_SIZE + x] = _tile_at(origin + Vector2i(x, y), surf)
	
	return out
