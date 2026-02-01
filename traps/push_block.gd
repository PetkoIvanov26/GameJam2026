extends BaseTrap

@export var push_vector: Vector2 = Vector2.RIGHT
@export var push_intensity: float = 1000.0

func trigger_trap(player: Player) -> void:
	if player.has_method("apply_knockback"):
		player.apply_knockback(push_vector, push_intensity)
		
	
	play_animation(push_vector)

func play_animation(push_direction: Vector2):
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "position", push_direction * 5, 0.1)
		tween.tween_property(sprite, "position", Vector2.ZERO, 0.1)
