extends StaticBody2D

@export var illusion_wall_tilemap_path: NodePath
@export var tile_size: Vector2 = Vector2(32, 32)

@onready var illusion_tilemap: TileMapLayer = get_node(illusion_wall_tilemap_path)

var collision_shapes: Dictionary = {}

func _ready():
	for cell in illusion_tilemap.get_used_cells():
		create_collision_for_cell(cell)

func create_collision_for_cell(cell_pos: Vector2i):
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = tile_size
	collision.shape = shape
	
	collision.position = illusion_tilemap.map_to_local(cell_pos) + tile_size / 2.0
	
	add_child(collision)
	collision_shapes[cell_pos] = collision

func set_tile_collision(cell_pos: Vector2i, enabled: bool):
	if collision_shapes.has(cell_pos):
		collision_shapes[cell_pos].disabled = !enabled

func reset_all_collisions():
	for cell_pos in collision_shapes:
		collision_shapes[cell_pos].disabled = false
