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
    _build_player_visual()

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

func _build_player_visual() -> void:
    var jacket := _make_material(Color(0.075, 0.105, 0.15), 0.72, 0.18)
    var armor := _make_material(Color(0.16, 0.21, 0.27), 0.48, 0.32)
    var skin := _make_material(Color(0.62, 0.39, 0.27), 0.82)
    var hair := _make_material(Color(0.045, 0.04, 0.045), 0.9)
    var dark := _make_material(Color(0.025, 0.035, 0.05), 0.55)
    var cyan := _make_material(Color(0.025, 0.55, 0.68), 0.28, 1.15)
    var visor := _make_material(Color(0.015, 0.12, 0.17), 0.22, 0.45)

    # Layered technical jacket and fitted trousers.
    _visual_capsule("JacketTorso", 0.34, 0.92, Vector3(0, 1.12, 0), jacket)
    _visual_box("ChestArmor", Vector3(0, 1.28, -0.285), Vector3(0.42, 0.34, 0.075), armor)
    _visual_capsule("Neck", 0.105, 0.22, Vector3(0, 1.67, 0), skin)
    _visual_capsule("LeftLeg", 0.13, 0.78, Vector3(-0.19, 0.43, 0.015), dark)
    _visual_capsule("RightLeg", 0.13, 0.78, Vector3(0.19, 0.43, 0.015), dark)
    _visual_box("LeftBoot", Vector3(-0.19, 0.12, -0.07), Vector3(0.27, 0.20, 0.43), dark)
    _visual_box("RightBoot", Vector3(0.19, 0.12, -0.07), Vector3(0.27, 0.20, 0.43), dark)

    # Head, short wind-swept hair, and restrained facial features.
    _visual_sphere("Head", Vector3(0, 1.86, -0.015), Vector3(0.235, 0.29, 0.22), skin)
    _visual_sphere("HairCap", Vector3(0, 2.035, 0.015), Vector3(0.245, 0.16, 0.235), hair)
    _visual_sphere("FrontHair", Vector3(0.075, 1.99, -0.19), Vector3(0.12, 0.19, 0.09), hair)
    _visual_sphere("LeftEye", Vector3(-0.085, 1.88, -0.218), Vector3(0.025, 0.022, 0.012), visor)
    _visual_sphere("RightEye", Vector3(0.085, 1.88, -0.218), Vector3(0.025, 0.022, 0.012), visor)

    # Arms are slightly separated from the torso for a readable third-person silhouette.
    _visual_capsule("LeftSleeve", 0.115, 0.78, Vector3(-0.43, 1.12, 0), jacket)
    _visual_capsule("RightSleeve", 0.115, 0.78, Vector3(0.43, 1.12, 0), jacket)
    _visual_sphere("LeftGlove", Vector3(-0.44, 0.69, -0.015), Vector3(0.12, 0.13, 0.12), dark)
    _visual_sphere("RightGlove", Vector3(0.44, 0.69, -0.015), Vector3(0.12, 0.13, 0.12), dark)

    # Subtle cyan shoulder and joint strips, not emissive point lights.
    _visual_box("LeftShoulderLight", Vector3(-0.39, 1.49, -0.015), Vector3(0.19, 0.055, 0.16), cyan)
    _visual_box("RightShoulderLight", Vector3(0.39, 1.49, -0.015), Vector3(0.19, 0.055, 0.16), cyan)
    _visual_box("LeftKneeLight", Vector3(-0.19, 0.48, -0.13), Vector3(0.12, 0.045, 0.035), cyan)
    _visual_box("RightKneeLight", Vector3(0.19, 0.48, -0.13), Vector3(0.12, 0.045, 0.035), cyan)

    # Compact field pack and visible energy conduits.
    _visual_box("Backpack", Vector3(0, 1.22, 0.30), Vector3(0.42, 0.54, 0.20), armor)
    _visual_cylinder("PackTubeLeft", Vector3(-0.14, 1.25, 0.40), 0.035, 0.42, cyan)
    _visual_cylinder("PackTubeRight", Vector3(0.14, 1.25, 0.40), 0.035, 0.42, cyan)
    _visual_box("WristScanner", Vector3(0.49, 1.02, -0.06), Vector3(0.13, 0.12, 0.16), visor)
    _visual_box("ScannerScreen", Vector3(0.49, 1.035, -0.145), Vector3(0.075, 0.055, 0.018), cyan)

func _make_material(color: Color, roughness: float, glow: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    if glow > 0.0:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = glow
    return material

func _visual_capsule(label: String, radius: float, height: float, pos: Vector3, material: Material) -> void:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    _add_visual_mesh(label, mesh, pos, material)

func _visual_sphere(label: String, pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    var node := _add_visual_mesh(label, mesh, pos, material)
    node.scale = size

func _visual_box(label: String, pos: Vector3, size: Vector3, material: Material) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    _add_visual_mesh(label, mesh, pos, material)

func _visual_cylinder(label: String, pos: Vector3, radius: float, height: float, material: Material) -> void:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    _add_visual_mesh(label, mesh, pos, material)

func _add_visual_mesh(label: String, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    add_child(node)
    return node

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
