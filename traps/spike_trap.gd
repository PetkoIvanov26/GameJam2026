extends BaseTrap

func _ready() -> void: 
	has_timer = false
	body_entered.connect(_on_body_entered)
	
	if sprite:
		sprite.modulate.a = 0.3
	
	if visible_with_mask:
		add_to_group("hidden_objects")
		visible = false

func trigger_trap(player: Player):
	player.die() 
