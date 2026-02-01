extends Node
class_name TilemapMaskHandler

@export var hidden_paths_path: NodePath
@export var hidden_walls_path: NodePath 
@export var illusion_walls_path: NodePath
@export var illusion_ground_path: NodePath
@export var illusion_collision_path: NodePath 

@export var mask_radius: float = 80.0

var hidden_paths: TileMapLayer
var hidden_walls: TileMapLayer
var illusion_walls: TileMapLayer
var illusion_ground: TileMapLayer
var illusion_collision: StaticBody2D

var hidden_paths_cells: Dictionary = {}
var hidden_walls_cells: Dictionary = {}

var illusion_walls_data: Dictionary = {}
var illusion_ground_data: Dictionary = {}

var illusion_walls_original_cells: Array = []
var illusion_ground_original_cells: Array = []

var current_state: Dictionary = {}

func _ready():
	hidden_paths = get_node_or_null(hidden_paths_path)
	hidden_walls = get_node_or_null(hidden_walls_path)
	illusion_walls = get_node_or_null(illusion_walls_path)
	illusion_ground = get_node_or_null(illusion_ground_path)
	illusion_collision = get_node_or_null(illusion_collision_path)
	
	if illusion_walls:
		for cell in illusion_walls.get_used_cells():
			illusion_walls_data[cell] = {
				"source_id": illusion_walls.get_cell_source_id(cell),
				"atlas_coords": illusion_walls.get_cell_atlas_coords(cell)
			}
	
	if illusion_ground:
		for cell in illusion_ground.get_used_cells():
			illusion_ground_data[cell] = {
				"source_id": illusion_ground.get_cell_source_id(cell),
				"atlas_coords": illusion_ground.get_cell_atlas_coords(cell)
			}
	
	if hidden_paths:
		for cell in hidden_paths.get_used_cells():
			hidden_paths_cells[cell] = {
				"source_id": hidden_paths.get_cell_source_id(cell),
				"atlas_coords": hidden_paths.get_cell_atlas_coords(cell)
			}
		hidden_paths.clear()
	
	if hidden_walls:
		for cell in hidden_walls.get_used_cells():
			hidden_walls_cells[cell] = {
				"source_id": hidden_walls.get_cell_source_id(cell),
				"atlas_coords": hidden_walls.get_cell_atlas_coords(cell)
			}
		hidden_walls.clear()
	
	if illusion_walls:
		illusion_walls_original_cells = illusion_walls.get_used_cells()
	if illusion_ground:
		illusion_ground_original_cells = illusion_ground.get_used_cells()

func _process(_delta):
	var mask_active = Input.is_action_pressed("ui_accept")
	var player = get_tree().get_first_node_in_group("player")
	
	if not player:
		return
	
	var player_pos = player.global_position
	
	process_hidden_tilemap(hidden_paths, hidden_paths_cells, player_pos, mask_active)
	process_hidden_tilemap(hidden_walls, hidden_walls_cells, player_pos, mask_active)
	
	process_illusion_tilemap(illusion_walls,illusion_walls_data, player_pos, mask_active, true)
	process_illusion_tilemap(illusion_ground,illusion_ground_data , player_pos, mask_active, false)

func process_hidden_tilemap(tilemap: TileMapLayer, stored_cells: Dictionary, player_pos: Vector2, mask_active: bool):
	if not tilemap:
		return
	
	for cell_pos in stored_cells:
		var coverage = get_tile_coverage(tilemap, cell_pos, player_pos)
		var key = str(tilemap.get_path()) + str(cell_pos)
		
		if mask_active and coverage > 0:
			# Restore tile if not already there
			if not current_state.has(key) or current_state[key] == false:
				tilemap.set_cell(cell_pos, stored_cells[cell_pos]["source_id"], stored_cells[cell_pos]["atlas_coords"])
				current_state[key] = true
			
			# Adjust alpha based on coverage
			# TileMap doesn't support per-tile alpha easily
			# So we show/hide based on coverage threshold
			if coverage < 0.5:
				tilemap.set_cell(cell_pos)  # Hide
				current_state[key] = false
		else:
			# Hide tile
			if current_state.has(key) and current_state[key] == true:
				tilemap.set_cell(cell_pos)  # Clears the tile
				current_state[key] = false

# --- Illusion Tilemap: hide tiles near mask ---
func process_illusion_tilemap(tilemap: TileMapLayer, stored_data: Dictionary, player_pos: Vector2, mask_active: bool, has_collision: bool):
	if not tilemap:
		return
	
	for cell_pos in stored_data:
		var coverage = get_tile_coverage(tilemap, cell_pos, player_pos)
		var key = str(tilemap.get_path()) + str(cell_pos)
		
		if mask_active and coverage >= 0.5:
			# Hide illusion
			if not current_state.has(key) or current_state[key] == true:
				tilemap.set_cell(cell_pos)
				current_state[key] = false
				
				if has_collision and illusion_collision:
					illusion_collision.set_tile_collision(cell_pos, false)
		else:
			# Restore illusion
			if not current_state.has(key) or current_state[key] == false:
				tilemap.set_cell(
					cell_pos,
					stored_data[cell_pos]["source_id"],
					stored_data[cell_pos]["atlas_coords"]
				)
				current_state[key] = true
				
				if has_collision and illusion_collision:
					illusion_collision.set_tile_collision(cell_pos, true)

# --- Coverage calculation ---
func get_tile_coverage(tilemap: TileMapLayer, cell_pos: Vector2i, player_pos: Vector2) -> float:
	var tile_size = Vector2(tilemap.tile_set.tile_size)
	var world_pos = tilemap.map_to_local(cell_pos) + tile_size / 2.0
	
	var half = tile_size / 2.0
	var corners = [
		world_pos + Vector2(-half.x, -half.y),
		world_pos + Vector2( half.x, -half.y),
		world_pos + Vector2(-half.x,  half.y),
		world_pos + Vector2( half.x,  half.y),
	]
	
	var covered = 0
	for corner in corners:
		if player_pos.distance_to(corner) <= mask_radius:
			covered += 1
	
	return covered / 4.0
