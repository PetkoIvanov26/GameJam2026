extends BaseTrap

var arrow_scene = preload("res://traps/projectile/arrow_projectile.tscn")
@export var fire_direction = Vector2.RIGHT
@export var arrow_speed = 300.0
@export var arrows_per_volley = 3
@export var arrow_interval = 0.3 

@onready var timer = $Timer

var arrows_fired = 0
var is_firing = false

func trigger_trap(player: Player) -> void:
	if is_firing:
		return
	
	is_firing = true
	arrows_fired = 0
	fire_volley()

func fire_volley():
	fire_single_arrow()
	arrows_fired += 1
	
	if arrows_fired < arrows_per_volley:
		await get_tree().create_timer(arrow_interval).timeout
		fire_volley()
	else:
		is_firing = false


func fire_single_arrow():
	var arrow = arrow_scene.instantiate()
	get_parent().add_child(arrow)
	
	arrow.global_position = global_position
	arrow.direction = fire_direction
	arrow.speed = arrow_speed
	arrow.visible = visible
	
	if is_in_group("hidden_objects"):
		arrow.add_to_group("hidden_objects")
