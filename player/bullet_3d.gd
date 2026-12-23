extends Area3D

const SPEED = 20.0
const RANGE = 40.0

var travelled_distance = 0.0
var shooter: Node3D


func _physics_process(delta):
	var movement = -global_transform.basis.z * SPEED * delta

	global_position += movement
	travelled_distance += movement.length()

	if travelled_distance >= RANGE:
		queue_free()


func _on_body_entered(body):
	# Do not collide with the player
	if body == shooter:
		return

	if body.has_method("take_damage"):
		body.take_damage()

	queue_free()
