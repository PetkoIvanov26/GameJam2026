extends Area2D
class_name BaseTrap

@export var visible_with_mask = true
@export var is_illusion = false
@export var cooldown_time = 0.5

var can_trigger = true
var has_timer = true

@onready var sprite = $Visual/Sprite2D

func _ready():
	collision_layer = 1
	collision_mask = 1
	
	body_entered.connect(_on_body_entered)
	
	if is_illusion:
		visible = true
		add_to_group("illusion_objects")
	elif visible_with_mask:
		visible = false
		add_to_group("hidden_objects")
	
	if sprite:
		sprite.modulate.a = 1.0

func _on_body_entered(body):
	if body is Player and can_trigger:
		trigger_trap(body)
		start_cooldown()

func trigger_trap(player: Player):
	pass

func start_cooldown():
	if has_timer:
		can_trigger = false
		await get_tree().create_timer(cooldown_time).timeout
		can_trigger = true
