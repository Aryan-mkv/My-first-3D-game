extends CharacterBody3D

const SPEED = 5.5
const BULLET_3D = preload("uid://bc30re6c15dj2")


func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotation_degrees.y -= event.relative.x * 0.5
		%Camera3D.rotation_degrees.x -= event.relative.y * 0.5

		%Camera3D.rotation_degrees.x = clamp(
			%Camera3D.rotation_degrees.x, -80, 80
		)

	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _physics_process(delta):
	var input_direction_2d = Input.get_vector(
		"move_left", "move_right",
		"move_forward", "move_back"
	)

	var input_direction_3d = Vector3(
		input_direction_2d.x, 0.0, input_direction_2d.y
	)

	var direction = transform.basis * input_direction_3d

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	velocity.y -= 20.0 * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 10.0

	elif Input.is_action_just_released("jump") and velocity.y > 0.0:
		velocity.y = 5.0

	move_and_slide()

	if Input.is_action_pressed("shoot") and %Timer.is_stopped():
		shoot_bullet()


func shoot_bullet():
	var new_bullet = BULLET_3D.instantiate()
	new_bullet.shooter = self

	var camera = %Camera3D
	var space_state = get_world_3d().direct_space_state

	var screen_center = get_viewport().get_visible_rect().size / 2
	var ray_origin = camera.project_ray_origin(screen_center)
	var ray_direction = camera.project_ray_normal(screen_center)

	var ray_end = ray_origin + ray_direction * 1000

	var query = PhysicsRayQueryParameters3D.create(
		ray_origin, ray_end
	)

	query.exclude = [get_rid()]

	var result = space_state.intersect_ray(query)

	var target_position = ray_end

	if result:
		target_position = result.position

	get_tree().current_scene.add_child(new_bullet)

	new_bullet.global_position = %Marker3D.global_position
	new_bullet.look_at(target_position, Vector3.UP)

	%Timer.start()
	%AudioStreamPlayer.play()
