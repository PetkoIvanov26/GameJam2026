extends Area2D
class_name MaskSystem

@export var mask_radius = 80.0
@export var max_energy = 100.0
@export var drain_rate = 15.0
@export var recharge_rate = 5.0
@export var mask_offset = 40.0

var current_energy = max_energy
var mask_active = false
var last_direction = Vector2.RIGHT

@onready var collision_shape = $CollisionShape2D
@onready var sprite = $Sprite2D

var overlapping_hidden: Dictionary = {}
var overlapping_illusions: Dictionary = {}

func _ready():
	add_to_group("mask_system")
	
	var circle = CircleShape2D.new()
	circle.radius = mask_radius
	collision_shape.shape = circle
	
	collision_layer = 0
	collision_mask = 0xFFFFFFFF
	monitoring = true
	monitorable = true
	
	sprite.visible = false
	
	area_entered.connect(_on_body_entered)
	area_exited.connect(_on_body_exited)

func _process(delta):
	mask_active = Input.is_action_pressed("ui_accept")
	
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir != Vector2.ZERO:
		last_direction = input_dir.normalized()
	
	position = last_direction * mask_offset
	
	sprite.visible = mask_active
	
	if mask_active:
		current_energy -= drain_rate * delta
		if current_energy <= 0:
			current_energy = 0
			mask_active = false
	else:
		current_energy = min(current_energy + recharge_rate * delta, max_energy)
	
	update_reveals()

func _on_body_entered(body):
	if body.is_in_group("hidden_objects"):
		overlapping_hidden[body] = true
	if body.is_in_group("illusion_objects"):
		overlapping_illusions[body] = true

func _on_body_exited(body):
	if overlapping_hidden.has(body):
		overlapping_hidden.erase(body)
		restore_hidden(body)
	if overlapping_illusions.has(body):
		overlapping_illusions.erase(body)
		restore_illusion(body)

func update_reveals():
	for obj in overlapping_hidden.keys():
		if not obj or obj.is_queued_for_deletion():
			overlapping_hidden.erase(obj)
			continue
		if mask_active:
			reveal_hidden(obj, calculate_coverage(obj))
		else:
			restore_hidden(obj)
	
	for obj in overlapping_illusions.keys():
		if not obj or obj.is_queued_for_deletion():
			overlapping_illusions.erase(obj)
			continue
		if mask_active:
			reveal_illusion(obj, calculate_coverage(obj))
		else:
			restore_illusion(obj)

func reveal_hidden(obj: Node2D, coverage: float):
	obj.visible = true
	var s = obj.get_node_or_null("Visual/Sprite2D")
	if s:
		s.modulate.a = coverage

func restore_hidden(obj: Node2D):
	if not obj or obj.is_queued_for_deletion():
		return
	obj.visible = false

func reveal_illusion(obj: Node2D, coverage: float):
	obj.visible = true
	var s = obj.get_node_or_null("Visual/Sprite2D")
	if s:
		s.modulate.a = 1.0 - coverage

func restore_illusion(obj: Node2D):
	if not obj or obj.is_queued_for_deletion():
		return
	obj.visible = true
	var s = obj.get_node_or_null("Visual/Sprite2D")
	if s:
		s.modulate.a = 1.0

func calculate_coverage(obj: Node2D) -> float:
	var mask_pos = global_position
	var obj_pos = obj.global_position
	
	var obj_collision = obj.get_node_or_null("CollisionShape2D")
	if not obj_collision or not obj_collision.shape:
		return 1.0
	
	var obj_shape = obj_collision.shape
	var obj_half_size = Vector2.ZERO
	
	if obj_shape is RectangleShape2D:
		obj_half_size = obj_shape.size / 2.0
	elif obj_shape is CircleShape2D:
		obj_half_size = Vector2(obj_shape.radius, obj_shape.radius)
	
	var corners = [
		obj_pos + Vector2(-obj_half_size.x, -obj_half_size.y),
		obj_pos + Vector2( obj_half_size.x, -obj_half_size.y),
		obj_pos + Vector2(-obj_half_size.x,  obj_half_size.y),
		obj_pos + Vector2( obj_half_size.x,  obj_half_size.y),
	]
	
	var covered = 0
	for corner in corners:
		if mask_pos.distance_to(corner) <= mask_radius:
			covered += 1
	
	return covered / 4.0

func get_energy_percentage() -> float:
	return (current_energy / max_energy) * 100.0
