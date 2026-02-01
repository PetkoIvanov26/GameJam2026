extends Area2D

var direction = Vector2.RIGHT
var speed = 400.0

func _ready():
	body_entered.connect(_on_body_entered)
	
	await get_tree().process_frame
	rotation = direction.angle() + deg_to_rad(90)
	
	await get_tree().create_timer(5.0).timeout
	queue_free()

func _process(delta):
	position += direction.normalized() * speed * delta

func _on_body_entered(body):
	if body is Player:
		body.die()
		queue_free()
	elif body is TileMap or body is StaticBody2D:
		queue_free()
