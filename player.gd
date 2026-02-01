extends CharacterBody2D
class_name Player

@export var speed := 200.0
@export var knockback_decay := 0.9

@export var pits_layer_path: NodePath
@export var fall_delay := 0.35

var knockback_velocity := Vector2.ZERO
var falling := false

var pits_layer: TileMapLayer
@onready var col_shape: CollisionShape2D = get_node_or_null("CollisionShape2D")

func _ready():
	add_to_group("player")
	pits_layer = get_node_or_null(pits_layer_path)

func _physics_process(delta: float) -> void:
	if falling:
		return

	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var move_velocity := direction * speed

	velocity = move_velocity + knockback_velocity
	knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, knockback_decay)

	_check_pit_underfoot()
	move_and_slide()

func _check_pit_underfoot() -> void:
	if not pits_layer:
		return

	var local_pos := pits_layer.to_local(global_position)
	var cell := pits_layer.local_to_map(local_pos)

	var source_id := pits_layer.get_cell_source_id(cell)
	if source_id == -1:
		return

	_start_fall()

func _start_fall() -> void:
	die()

func apply_knockback(push_direction: Vector2, push_force: float):
	if falling:
		return
	knockback_velocity = push_direction.normalized() * push_force

func take_damage(amount: int):
	if falling:
		return
	print("Took damage: ", amount)

func die() -> void:
	await get_tree().create_timer(1.0).timeout
	get_tree().reload_current_scene()
