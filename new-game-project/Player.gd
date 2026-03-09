extends CharacterBody3D

# SPEED
const WALK_SPEED: float = 5.0
const SPRINT_SPEED: float = 9.0
const JUMP_VELOCITY: float = 4.5

# STAMINA
var stamina: float = 100.0
var max_stamina: float = 100.0
var stamina_drain: float = 35.0
var stamina_recover: float = 20.0

var regen_delay: float = 2.0
var regen_timer: float = 0.0

# CAMERA
var mouse_sens: float = 0.002

# FOV
var normal_fov: float = 75.0
var sprint_fov: float = 90.0

# HEADBOB
var headbob_time: float = 0.0
var headbob_amount: float = 0.05
var headbob_speed: float = 10.0

# NODE
@onready var neck: Node3D = $Neck
@onready var camera: Camera3D = $Neck/Camera3D
@onready var stamina_bar = get_node_or_null("../CanvasLayer/StaminaBar")

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	camera.fov = normal_fov


func _unhandled_input(event):

	if event is InputEventMouseMotion:
		neck.rotate_y(-event.relative.x * mouse_sens)
		camera.rotate_x(-event.relative.y * mouse_sens)

		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-60),
			deg_to_rad(60)
		)

	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _physics_process(delta):

	# GRAVITY
	if not is_on_floor():
		velocity += get_gravity() * delta


	# JUMP
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY


	# INPUT
	var input_dir = Input.get_vector("kiri", "kanan", "maju", "mundur")

	var direction: Vector3 = (
		neck.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	).normalized()


	# SPRINT SYSTEM
	var current_speed = WALK_SPEED
	var is_sprinting = false

	if Input.is_action_pressed("sprint") and stamina > 0 and direction != Vector3.ZERO:

		is_sprinting = true
		current_speed = SPRINT_SPEED

		stamina -= stamina_drain * delta
		regen_timer = regen_delay

	else:

		if regen_timer > 0:
			regen_timer -= delta
		else:
			stamina += stamina_recover * delta

	stamina = clamp(stamina, 0.0, max_stamina)


	# FOV EFFECT
	if is_sprinting:
		camera.fov = lerp(camera.fov, sprint_fov, delta * 6.0)
	else:
		camera.fov = lerp(camera.fov, normal_fov, delta * 6.0)


	# MOVEMENT
	if direction != Vector3.ZERO:

		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed

		# HEADBOB
		headbob_time += delta * headbob_speed
		camera.transform.origin.y = sin(headbob_time) * headbob_amount

	else:

		velocity.x = move_toward(velocity.x, 0.0, current_speed)
		velocity.z = move_toward(velocity.z, 0.0, current_speed)

		camera.transform.origin.y = 0.0


	move_and_slide()


	# UPDATE STAMINA BAR
	if stamina_bar:
		stamina_bar.value = stamina
