extends CharacterBody3D

@export var move_speed: float = 7.0
@export var acceleration: float = 24.0
@export var deceleration: float = 30.0
@export var jump_velocity: float = 6.5
@export var joystick_path: NodePath

var jump_requested := false
var joystick: Control
var camera_pivot: Node3D

func _ready() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var visual := MeshInstance3D.new()
    visual.name = "Arian"
    visual.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.18, 0.29)
    mat.metallic = 0.25
    mat.roughness = 0.48
    visual.material_override = mat
    visual.position.y = 0.9
    add_child(visual)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.45, 0)
    add_child(camera_pivot)
    var spring := SpringArm3D.new()
    spring.spring_length = 6.0
    spring.position = Vector3(0, 0.25, 0)
    spring.rotation_degrees.x = -12
    camera_pivot.add_child(spring)
    var camera := Camera3D.new()
    camera.current = true
    camera.fov = 72
    spring.add_child(camera)

    await get_tree().process_frame
    if joystick_path != NodePath("") and get_node_or_null(joystick_path):
        joystick = get_node(joystick_path)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    elif jump_requested or Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity
    jump_requested = false

    # Godot's screen-space joystick has positive Y pointing down.
    # Convert it so pushing up always moves the character forward.
    var input_vec := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_up") - Input.get_action_strength("ui_down")
    )

    if joystick and joystick.has_method("get_value"):
        var touch_vec: Vector2 = joystick.get_value()
        touch_vec.y = -touch_vec.y
        if touch_vec.length() > 0.12:
            input_vec = touch_vec

    input_vec = input_vec.limit_length()
    var forward := -camera_pivot.global_basis.z
    var right := camera_pivot.global_basis.x
    var direction := right * input_vec.x + forward * input_vec.y
    direction.y = 0.0
    direction = direction.normalized()

    if direction.length() > 0.05:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 9.0, 1.0))
    else:
        velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)

    move_and_slide()
