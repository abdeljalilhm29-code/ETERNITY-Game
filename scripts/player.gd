extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var acceleration: float = 24.0
@export var deceleration: float = 30.0
@export var jump_velocity: float = 6.5
@export var joystick_path: NodePath

var jump_requested := false
var joystick: Control
var camera_pivot: Node3D

# Lightweight procedural pose references. These are visual pivots, not a skeletal rig.
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var torso_visual: Node3D
var animation_clock := 0.0
var movement_blend := 0.0
var current_move_speed := 0.0
var landing_pulse := 0.0
var previous_player_yaw := 0.0
var camera_base_height := 1.45

func _ready() -> void:
    _build_player_visual()

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, camera_base_height, 0)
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

func _build_player_visual() -> void:
    var jacket := _make_material(Color(0.075, 0.105, 0.15), 0.72, 0.18)
    var armor := _make_material(Color(0.16, 0.21, 0.27), 0.48, 0.32)
    var skin := _make_material(Color(0.62, 0.39, 0.27), 0.82)
    var hair := _make_material(Color(0.045, 0.04, 0.045), 0.9)
    var dark := _make_material(Color(0.025, 0.035, 0.05), 0.55)
    var cyan := _make_material(Color(0.025, 0.55, 0.68), 0.28, 1.15)
    var visor := _make_material(Color(0.015, 0.12, 0.17), 0.22, 0.45)

    # Torso and head remain stable while the limb pivots animate.
    torso_visual = Node3D.new()
    torso_visual.name = "TorsoVisual"
    add_child(torso_visual)
    _visual_capsule("JacketTorso", 0.34, 0.92, Vector3(0, 1.12, 0), jacket, torso_visual)
    _visual_box("ChestArmor", Vector3(0, 1.28, -0.285), Vector3(0.42, 0.34, 0.075), armor, torso_visual)
    _visual_capsule("Neck", 0.105, 0.22, Vector3(0, 1.67, 0), skin, torso_visual)
    _visual_sphere("Head", Vector3(0, 1.86, -0.015), Vector3(0.235, 0.29, 0.22), skin, torso_visual)
    _visual_sphere("HairCap", Vector3(0, 2.035, 0.015), Vector3(0.245, 0.16, 0.235), hair, torso_visual)
    _visual_sphere("FrontHair", Vector3(0.075, 1.99, -0.19), Vector3(0.12, 0.19, 0.09), hair, torso_visual)
    _visual_sphere("LeftEye", Vector3(-0.085, 1.88, -0.218), Vector3(0.025, 0.022, 0.012), visor, torso_visual)
    _visual_sphere("RightEye", Vector3(0.085, 1.88, -0.218), Vector3(0.025, 0.022, 0.012), visor, torso_visual)

    # Arms rotate from shoulder pivots; legs rotate from hip pivots.
    left_arm_pivot = _make_limb_pivot("LeftArmPivot", Vector3(-0.43, 1.49, 0))
    right_arm_pivot = _make_limb_pivot("RightArmPivot", Vector3(0.43, 1.49, 0))
    _visual_capsule("LeftSleeve", 0.115, 0.78, Vector3(0, -0.36, 0), jacket, left_arm_pivot)
    _visual_capsule("RightSleeve", 0.115, 0.78, Vector3(0, -0.36, 0), jacket, right_arm_pivot)
    _visual_sphere("LeftGlove", Vector3(0, -0.75, -0.015), Vector3(0.12, 0.13, 0.12), dark, left_arm_pivot)
    _visual_sphere("RightGlove", Vector3(0, -0.75, -0.015), Vector3(0.12, 0.13, 0.12), dark, right_arm_pivot)

    left_leg_pivot = _make_limb_pivot("LeftLegPivot", Vector3(-0.19, 0.78, 0.015))
    right_leg_pivot = _make_limb_pivot("RightLegPivot", Vector3(0.19, 0.78, 0.015))
    _visual_capsule("LeftLeg", 0.13, 0.78, Vector3(0, -0.36, 0), dark, left_leg_pivot)
    _visual_capsule("RightLeg", 0.13, 0.78, Vector3(0, -0.36, 0), dark, right_leg_pivot)
    _visual_box("LeftBoot", Vector3(0, -0.68, -0.07), Vector3(0.27, 0.20, 0.43), dark, left_leg_pivot)
    _visual_box("RightBoot", Vector3(0, -0.68, -0.07), Vector3(0.27, 0.20, 0.43), dark, right_leg_pivot)

    # Cyan shoulder and knee accents.
    _visual_box("LeftShoulderLight", Vector3(-0.39, 1.49, -0.015), Vector3(0.19, 0.055, 0.16), cyan, torso_visual)
    _visual_box("RightShoulderLight", Vector3(0.39, 1.49, -0.015), Vector3(0.19, 0.055, 0.16), cyan, torso_visual)
    _visual_box("LeftKneeLight", Vector3(0, -0.30, -0.13), Vector3(0.12, 0.045, 0.035), cyan, left_leg_pivot)
    _visual_box("RightKneeLight", Vector3(0, -0.30, -0.13), Vector3(0.12, 0.045, 0.035), cyan, right_leg_pivot)

    # Compact field pack and wrist scanner.
    _visual_box("Backpack", Vector3(0, 1.22, 0.30), Vector3(0.42, 0.54, 0.20), armor, torso_visual)
    _visual_cylinder("PackTubeLeft", Vector3(-0.14, 1.25, 0.40), 0.035, 0.42, cyan, torso_visual)
    _visual_cylinder("PackTubeRight", Vector3(0.14, 1.25, 0.40), 0.035, 0.42, cyan, torso_visual)
    _visual_box("WristScanner", Vector3(0.055, -0.48, -0.06), Vector3(0.13, 0.12, 0.16), visor, right_arm_pivot)
    _visual_box("ScannerScreen", Vector3(0.055, -0.465, -0.145), Vector3(0.075, 0.055, 0.018), cyan, right_arm_pivot)

func _make_limb_pivot(label: String, pos: Vector3) -> Node3D:
    var pivot := Node3D.new()
    pivot.name = label
    pivot.position = pos
    add_child(pivot)
    return pivot

func _make_material(color: Color, roughness: float, glow: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    if glow > 0.0:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = glow
    return material

func _visual_capsule(label: String, radius: float, height: float, pos: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    return _add_visual_mesh(label, mesh, pos, material, parent)

func _visual_sphere(label: String, pos: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    var node := _add_visual_mesh(label, mesh, pos, material, parent)
    node.scale = size
    return node

func _visual_box(label: String, pos: Vector3, size: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    return _add_visual_mesh(label, mesh, pos, material, parent)

func _visual_cylinder(label: String, pos: Vector3, radius: float, height: float, material: Material, parent: Node3D = null) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    return _add_visual_mesh(label, mesh, pos, material, parent)

func _add_visual_mesh(label: String, mesh: Mesh, pos: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    if parent:
        parent.add_child(node)
    else:
        add_child(node)
    return node

func _update_procedural_animation(delta: float, input_amount: float) -> void:
    animation_clock += delta
    movement_blend = move_toward(movement_blend, input_amount, delta * 5.0)

    var airborne := not is_on_floor()
    var is_running := current_move_speed > walk_speed + 0.1
    var stride_rate := 9.0 if is_running else 6.0
    var swing := sin(animation_clock * stride_rate) * movement_blend
    var arm_amount := 0.48 if is_running else 0.32

    if airborne:
        var rising := velocity.y > 0.0
        var arm_pose := -0.38 if rising else -0.12
        left_arm_pivot.rotation.x = lerp_angle(left_arm_pivot.rotation.x, arm_pose, delta * 8.0)
        right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, arm_pose, delta * 8.0)
        left_arm_pivot.rotation.z = lerp_angle(left_arm_pivot.rotation.z, -0.16, delta * 8.0)
        right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, 0.16, delta * 8.0)
        left_leg_pivot.rotation.x = lerp_angle(left_leg_pivot.rotation.x, 0.16 if rising else -0.24, delta * 8.0)
        right_leg_pivot.rotation.x = lerp_angle(right_leg_pivot.rotation.x, -0.16 if rising else -0.24, delta * 8.0)
    else:
        left_arm_pivot.rotation.x = lerp_angle(left_arm_pivot.rotation.x, swing * arm_amount, delta * 10.0)
        right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, -swing * arm_amount, delta * 10.0)
        left_leg_pivot.rotation.x = lerp_angle(left_leg_pivot.rotation.x, -swing * 0.62, delta * 10.0)
        right_leg_pivot.rotation.x = lerp_angle(right_leg_pivot.rotation.x, swing * 0.62, delta * 10.0)
        left_arm_pivot.rotation.z = lerp_angle(left_arm_pivot.rotation.z, 0.0, delta * 8.0)
        right_arm_pivot.rotation.z = lerp_angle(right_arm_pivot.rotation.z, 0.0, delta * 8.0)

    landing_pulse = move_toward(landing_pulse, 0.0, delta * 3.8)
    var idle_bob := sin(animation_clock * 2.2) * 0.018 * (1.0 - movement_blend)
    var walk_bob := absf(sin(animation_clock * stride_rate * 2.0)) * 0.035 * movement_blend
    var landing_drop := landing_pulse * 0.055
    torso_visual.position.y = lerpf(torso_visual.position.y, idle_bob + walk_bob - landing_drop, delta * 12.0)
    var squash := landing_pulse * 0.045
    torso_visual.scale = torso_visual.scale.lerp(Vector3(1.0 + squash, 1.0 - squash, 1.0 + squash), minf(delta * 14.0, 1.0))

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    elif jump_requested or Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity
    jump_requested = false

    # Godot's screen-space joystick has positive Y pointing down.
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
        current_move_speed = run_speed if input_vec.length() > 0.72 else walk_speed
        velocity.x = move_toward(velocity.x, direction.x * current_move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * current_move_speed, acceleration * delta)
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 9.0, 1.0))
    else:
        current_move_speed = 0.0
        velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)

    var was_airborne := not is_on_floor()
    move_and_slide()
    if was_airborne and is_on_floor():
        landing_pulse = 1.0
    # Subtle body lean follows angular velocity, keeping turns readable without snapping.
    var yaw_change := angle_difference(previous_player_yaw, rotation.y)
    var turn_rate := yaw_change / maxf(delta, 0.001)
    var target_lean := clampf(-turn_rate * 0.035, -0.12, 0.12)
    torso_visual.rotation.z = lerp_angle(torso_visual.rotation.z, target_lean, minf(delta * 7.0, 1.0))
    previous_player_yaw = rotation.y

    # A small vertical camera response anticipates jumps and settles smoothly on landing.
    var camera_height_offset := clampf(velocity.y * 0.018, -0.12, 0.12)
    var target_camera_height := camera_base_height + camera_height_offset
    camera_pivot.position.y = lerpf(camera_pivot.position.y, target_camera_height, minf(delta * 5.0, 1.0))

    _update_procedural_animation(delta, input_vec.length())
