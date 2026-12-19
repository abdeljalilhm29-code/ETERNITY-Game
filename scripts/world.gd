extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D

func _ready() -> void:
    _make_environment()
    _make_world()
    _make_player()
    _make_hud()

func _make_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.035, 0.055, 0.14)
    sky_mat.sky_horizon_color = Color(0.95, 0.38, 0.19)
    sky_mat.ground_bottom_color = Color(0.025, 0.035, 0.07)
    sky_mat.ground_horizon_color = Color(0.22, 0.12, 0.19)
    sky.sky_material = sky_mat
    e.sky = sky
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.45, 0.48, 0.7)
    e.ambient_light_energy = 0.65
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.glow_enabled = true
    e.glow_intensity = 0.6
    env.environment = e
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_color = Color(1.0, 0.62, 0.4)
    sun.light_energy = 1.6
    sun.shadow_enabled = true
    add_child(sun)

func _make_world() -> void:
    _box("Island", Vector3(0, -0.7, 0), Vector3(90, 1.2, 90), Color(0.10, 0.16, 0.20))
    _box("CentralPath", Vector3(0, -0.03, 0), Vector3(8, 0.12, 54), Color(0.20, 0.22, 0.27))
    _box("CrossPath", Vector3(0, 0.0, -2), Vector3(45, 0.14, 7), Color(0.18, 0.20, 0.25))

    # Distant silhouettes frame the playable island.
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        var radius := 38.0
        var p := Vector3(cos(angle) * radius, 4.0, sin(angle) * radius)
        var h := 8.0 + float((i * 7) % 11)
        _cone("DistantPeak", p + Vector3(0, h * 0.35, 0), 5.0 + float(i % 3), h, Color(0.07, 0.10, 0.17))

    # Crystal gardens and warm lanterns.
    for i in range(18):
        var x := float((i * 13) % 29) - 14.0
        var z := float((i * 17) % 35) - 17.0
        if abs(x) < 5.0 and abs(z) < 7.0:
            continue
        _crystal(Vector3(x, 0.3, z), 0.7 + float(i % 4) * 0.18)

    for i in range(10):
        var x := -18.0 + float(i) * 4.0
        _lamp(Vector3(x, 0.0, -5.0))
        _lamp(Vector3(x, 0.0, 9.0))

    # Low-cost vegetation and cliff dressing to give the island a stronger silhouette.
    for i in range(14):
        var x := float((i * 19) % 34) - 17.0
        var z := float((i * 11) % 38) - 19.0
        if abs(x) < 6.0 and abs(z) < 8.0:
            continue
        _tree(Vector3(x, 0.0, z), 0.8 + float(i % 4) * 0.12)

    _make_ground_cover()

    for i in range(24):
        var angle := TAU * float(i) / 24.0
        var radius := 42.0 + float(i % 3) * 1.2
        var rock_pos := Vector3(cos(angle) * radius, -0.15, sin(angle) * radius)
        _rock(rock_pos, Vector3(2.8 + float(i % 3), 2.0 + float(i % 4) * 0.45, 2.5))

    _make_portal(Vector3(0, 0.15, -23))
    _make_under_island()
    _make_satellite_islands()
    _make_city_district()

func _make_city_district() -> void:
    # Compact skyline on the eastern edge, leaving the central play routes clear.
    for i in range(5):
        var x := 17.0 + float(i % 3) * 5.2
        var z := -13.0 + float(i / 3) * 11.0
        var height := 7.0 + float((i * 5) % 4) * 2.0
        _city_building(Vector3(x, height * 0.5, z), Vector3(4.0, height, 4.2), i)

    # Two market pavilions with warm fabric roofs and simple geometric supports.
    for i in range(2):
        var z := 2.0 + float(i) * 7.0
        for side in [-1.0, 1.0]:
            _city_mesh_box(Vector3(24.0 + side * 2.1, 1.35, z), Vector3(0.16, 2.7, 0.16), Color(0.25, 0.17, 0.13))
        _city_mesh_box(Vector3(24.0, 2.85, z), Vector3(5.0, 0.22, 4.8), Color(0.48, 0.20, 0.12))
        _city_mesh_box(Vector3(24.0, 3.0, z), Vector3(5.2, 0.12, 0.35), Color(0.78, 0.43, 0.19))

    # A small illuminated arch marks the entrance to the district.
    for side in [-1.0, 1.0]:
        _city_mesh_box(Vector3(15.0 + side * 2.1, 2.0, 0.0), Vector3(0.48, 4.0, 0.65), Color(0.48, 0.38, 0.30))
    _city_mesh_box(Vector3(15.0, 4.05, 0.0), Vector3(4.7, 0.55, 0.75), Color(0.55, 0.42, 0.31))
    var arch_light := _city_mesh_box(Vector3(15.0, 3.72, -0.42), Vector3(3.1, 0.08, 0.08), Color(0.05, 0.55, 0.8))
    var arch_material := _mat(Color(0.05, 0.55, 0.8), 0.25)
    arch_material.emission_enabled = true
    arch_material.emission = Color(0.02, 0.32, 0.8)
    arch_material.emission_energy_multiplier = 1.2
    arch_light.material_override = arch_material
    _make_city_street_details()

func _make_city_street_details() -> void:
    # Low-cost facade ribs and warm inset lights add depth to the first city block.
    for i in range(5):
        var x := 17.0 + float(i % 3) * 5.2
        var z := -13.0 + float(i / 3) * 11.0
        var height := 7.0 + float((i * 5) % 4) * 2.0
        for side in [-1.0, 1.0]:
            _city_mesh_box(Vector3(x + side * 1.72, height * 0.5, z - 2.16), Vector3(0.12, height * 0.88, 0.12), Color(0.52, 0.39, 0.29))
        # A restrained warm light strip contrasts with the cyan windows.
        var light_strip := _city_mesh_box(Vector3(x, 1.35, z - 2.23), Vector3(2.25, 0.09, 0.045), Color(1.0, 0.48, 0.18))
        var strip_material := _mat(Color(1.0, 0.38, 0.12), 0.25)
        strip_material.emission_enabled = true
        strip_material.emission = Color(0.8, 0.18, 0.035)
        strip_material.emission_energy_multiplier = 0.7
        light_strip.material_override = strip_material

    # Market awnings, signboards, and lanterns make the trading lane legible.
    for i in range(2):
        var z := 2.0 + float(i) * 7.0
        _city_mesh_box(Vector3(24.0, 2.45, z - 2.42), Vector3(4.8, 0.12, 0.22), Color(0.72, 0.39, 0.20))
        _city_mesh_box(Vector3(24.0, 1.95, z - 2.55), Vector3(2.6, 0.78, 0.12), Color(0.16, 0.19, 0.23))
        var sign := Label3D.new()
        sign.text = "السوق"
        sign.position = Vector3(24.0, 2.0, z - 2.64)
        sign.font_size = 30
        sign.modulate = Color(1.0, 0.72, 0.42)
        add_child(sign)
        for side in [-1.0, 1.0]:
            var lantern := MeshInstance3D.new()
            var lantern_mesh := SphereMesh.new()
            lantern_mesh.radius = 0.13
            lantern_mesh.height = 0.26
            lantern.mesh = lantern_mesh
            lantern.position = Vector3(24.0 + side * 2.45, 2.35, z - 2.52)
            var lantern_material := _mat(Color(1.0, 0.48, 0.16), 0.25)
            lantern_material.emission_enabled = true
            lantern_material.emission = Color(1.0, 0.22, 0.04)
            lantern_material.emission_energy_multiplier = 1.4
            lantern.material_override = lantern_material
            add_child(lantern)

func _city_building(pos: Vector3, size: Vector3, index: int) -> void:
    var palette := [Color(0.34, 0.32, 0.30), Color(0.27, 0.31, 0.36), Color(0.42, 0.34, 0.27)]
    _city_mesh_box(pos, size, palette[index % palette.size()])
    _city_mesh_box(pos + Vector3(0, size.y * 0.5 + 0.22, 0), Vector3(size.x + 0.45, 0.44, size.z + 0.45), Color(0.18, 0.20, 0.25))
    # Sparse cyan window bands provide a readable futuristic accent at low cost.
    for floor_index in range(1, int(size.y / 2.5)):
        var y := -size.y * 0.5 + float(floor_index) * 2.5
        var window := _city_mesh_box(pos + Vector3(0, y, -size.z * 0.5 - 0.035), Vector3(size.x * 0.68, 0.22, 0.07), Color(0.04, 0.30, 0.43))
        var window_material := _mat(Color(0.04, 0.30, 0.43), 0.25)
        window_material.emission_enabled = true
        window_material.emission = Color(0.015, 0.18, 0.35)
        window_material.emission_energy_multiplier = 0.8
        window.material_override = window_material
    # Decorative geometric band inspired by traditional Islamic patterns.
    _city_mesh_box(pos + Vector3(0, -size.y * 0.5 + 0.65, -size.z * 0.5 - 0.05), Vector3(size.x * 0.82, 0.12, 0.08), Color(0.68, 0.43, 0.23))

func _city_mesh_box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = pos
    mesh_instance.material_override = _mat(color, 0.78)
    add_child(mesh_instance)
    return mesh_instance

func _make_under_island() -> void:
    # Tapered rock masses make the floating island read clearly from below.
    for i in range(9):
        var angle := TAU * float(i) / 9.0
        var radius := 12.0 + float(i % 3) * 5.0
        var drop := 3.5 + float(i % 4) * 1.25
        var p := Vector3(cos(angle) * radius, -2.8 - drop * 0.35, sin(angle) * radius)
        _rock(p, Vector3(3.0 + float(i % 3), 3.8 + drop, 2.8 + float(i % 2)))

    # Narrow translucent water ribbons suggest waterfalls without costly particles.
    for i in range(4):
        var angle := TAU * float(i) / 4.0 + 0.35
        var radius := 36.5
        var stream := MeshInstance3D.new()
        var stream_mesh := BoxMesh.new()
        stream_mesh.size = Vector3(1.15, 13.5, 0.16)
        stream.mesh = stream_mesh
        stream.position = Vector3(cos(angle) * radius, -8.7, sin(angle) * radius)
        stream.rotation.y = -angle
        var water := _mat(Color(0.08, 0.55, 0.82, 0.42), 0.18)
        water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        water.emission_enabled = true
        water.emission = Color(0.025, 0.24, 0.48)
        water.emission_energy_multiplier = 0.7
        stream.material_override = water
        add_child(stream)


func _make_satellite_islands() -> void:
    # Three distant floating landforms extend the horizon without expanding the playable footprint.
    var island_positions := [
        Vector3(-59.0, 11.0, -31.0),
        Vector3(62.0, 15.0, 8.0),
        Vector3(-24.0, 19.0, 61.0)
    ]
    for i in range(island_positions.size()):
        var p: Vector3 = island_positions[i]
        var radius := 7.0 + float(i % 2) * 1.5

        var crown := MeshInstance3D.new()
        var crown_mesh := SphereMesh.new()
        crown_mesh.radius = 1.0
        crown_mesh.height = 2.0
        crown.mesh = crown_mesh
        crown.position = p
        crown.scale = Vector3(radius, 1.25, radius * 0.82)
        crown.material_override = _mat(Color(0.12, 0.18, 0.20), 0.96)
        add_child(crown)

        # Hanging stone masses create a tapered underside silhouette.
        for rock_index in range(3):
            var angle := TAU * float(rock_index) / 3.0 + float(i) * 0.4
            var offset := Vector3(cos(angle) * radius * 0.48, -3.0 - float(rock_index % 2), sin(angle) * radius * 0.42)
            _rock(p + offset, Vector3(2.1, 4.2 + float(rock_index % 2), 2.0))

        _tree(p + Vector3(-1.5, 1.0, 0.8), 0.62)
        _crystal(p + Vector3(2.0, 1.0, -1.6), 0.72)

        # A few small rock spurs break the otherwise smooth floating-island outline.
        for spur in range(4):
            var spur_angle := TAU * float(spur) / 4.0
            var spur_pos := p + Vector3(cos(spur_angle) * radius * 0.78, -0.35, sin(spur_angle) * radius * 0.68)
            _rock(spur_pos, Vector3(1.4, 1.1, 1.25))


func _make_ground_cover() -> void:
    # Small grass clusters soften the island floor without obscuring paths.
    for i in range(54):
        var x := float((i * 23) % 39) - 19.0
        var z := float((i * 31) % 43) - 21.0
        if absf(x) < 5.2 or (x > 14.0 and z > -18.0 and z < 13.0):
            continue
        var clump_center := Vector3(x, 0.08, z)
        for blade_index in range(3):
            var blade := MeshInstance3D.new()
            var blade_mesh := CylinderMesh.new()
            blade_mesh.top_radius = 0.012
            blade_mesh.bottom_radius = 0.045
            blade_mesh.height = 0.42 + float((i + blade_index) % 3) * 0.12
            blade.mesh = blade_mesh
            var offset := Vector3(float(blade_index - 1) * 0.13, blade_mesh.height * 0.5, float((i + blade_index) % 2) * 0.09)
            blade.position = clump_center + offset
            blade.rotation_degrees.z = float((i * 17 + blade_index * 23) % 24) - 12.0
            blade.material_override = _mat(Color(0.035 + float(blade_index) * 0.012, 0.16 + float(i % 4) * 0.018, 0.105), 0.95)
            add_child(blade)

    # Sparse bioluminescent flowers act as subtle night-time navigation accents.
    for i in range(16):
        var x := float((i * 17) % 31) - 15.0
        var z := float((i * 19) % 37) - 18.0
        if absf(x) < 6.0 or (x > 13.0 and z > -17.0 and z < 14.0):
            continue
        var stem := MeshInstance3D.new()
        var stem_mesh := CylinderMesh.new()
        stem_mesh.top_radius = 0.018
        stem_mesh.bottom_radius = 0.025
        stem_mesh.height = 0.48
        stem.mesh = stem_mesh
        stem.position = Vector3(x, 0.24, z)
        stem.material_override = _mat(Color(0.12, 0.22, 0.14), 0.9)
        add_child(stem)

        var bloom := MeshInstance3D.new()
        var bloom_mesh := SphereMesh.new()
        bloom_mesh.radius = 0.12
        bloom_mesh.height = 0.18
        bloom.mesh = bloom_mesh
        bloom.position = Vector3(x, 0.51, z)
        var bloom_color := Color(0.12, 0.55, 0.78) if i % 2 == 0 else Color(0.42, 0.24, 0.72)
        var bloom_material := _mat(bloom_color, 0.28)
        bloom_material.emission_enabled = true
        bloom_material.emission = bloom_color
        bloom_material.emission_energy_multiplier = 0.65
        bloom.material_override = bloom_material
        add_child(bloom)


func _tree(pos: Vector3, scale_value: float) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16 * scale_value
    trunk_mesh.bottom_radius = 0.24 * scale_value
    trunk_mesh.height = 2.4 * scale_value
    trunk.mesh = trunk_mesh
    trunk.position = pos + Vector3(0, 1.2 * scale_value, 0)
    trunk.material_override = _mat(Color(0.19, 0.12, 0.09), 0.95)
    add_child(trunk)

    var crown := MeshInstance3D.new()
    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 1.0
    crown_mesh.height = 2.0
    crown.mesh = crown_mesh
    crown.scale = Vector3(1.0, 1.15, 1.0) * scale_value
    crown.position = pos + Vector3(0, 2.65 * scale_value, 0)
    crown.material_override = _mat(Color(0.055, 0.19, 0.15), 0.9)
    add_child(crown)

    var highlight := MeshInstance3D.new()
    var highlight_mesh := SphereMesh.new()
    highlight_mesh.radius = 0.62
    highlight_mesh.height = 1.24
    highlight.mesh = highlight_mesh
    highlight.scale = Vector3(1.0, 0.9, 1.0) * scale_value
    highlight.position = pos + Vector3(0.55 * scale_value, 2.45 * scale_value, 0.15 * scale_value)
    highlight.material_override = _mat(Color(0.08, 0.27, 0.21), 0.88)
    add_child(highlight)

func _rock(pos: Vector3, rock_scale: Vector3) -> void:
    var rock := MeshInstance3D.new()
    var rock_mesh := SphereMesh.new()
    rock_mesh.radius = 1.0
    rock_mesh.height = 2.0
    rock.mesh = rock_mesh
    rock.position = pos
    rock.scale = rock_scale
    rock.rotation_degrees = Vector3(float(int(pos.x * 7.0) % 13), float(int(pos.z * 5.0) % 35), 0.0)
    rock.material_override = _mat(Color(0.075, 0.09, 0.13), 1.0)
    add_child(rock)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 14)
    add_child(player)

func _make_hud() -> void:
    var hud := CanvasLayer.new()
    hud.name = "MobileHUD"
    add_child(hud)

    var title := Label.new()
    title.text = "ETERNITY  •  THE FIRST AWAKENING"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
    hud.add_child(title)

    var hint := Label.new()
    hint.text = "Explore the island  •  Find the glowing gate"
    hint.position = Vector2(26, 52)
    hint.add_theme_font_size_override("font_size", 15)
    hint.add_theme_color_override("font_color", Color(0.75, 0.81, 0.9))
    hud.add_child(hint)

    var stick := Control.new()
    stick.set_script(load("res://scripts/virtual_joystick.gd"))
    stick.name = "VirtualJoystick"
    stick.position = Vector2(34, -205)
    stick.anchor_top = 1.0
    stick.anchor_bottom = 1.0
    stick.size = Vector2(170, 170)
    hud.add_child(stick)
    player.set("joystick_path", NodePath("../MobileHUD/VirtualJoystick"))

    var jump := Button.new()
    jump.text = "JUMP"
    jump.anchor_left = 1.0
    jump.anchor_right = 1.0
    jump.anchor_top = 1.0
    jump.anchor_bottom = 1.0
    jump.position = Vector2(-154, -142)
    jump.size = Vector2(112, 92)
    jump.add_theme_font_size_override("font_size", 20)
    hud.add_child(jump)
    jump.button_down.connect(func(): player.set("jump_requested", true))

func _box(n: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = _mat(color, 0.85)
    body.add_child(mesh)
    var shape := CollisionShape3D.new()
    var s := BoxShape3D.new()
    s.size = size
    shape.shape = s
    body.add_child(shape)
    add_child(body)

func _cone(n: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var m := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.0
    mesh.bottom_radius = radius
    mesh.height = height
    m.mesh = mesh
    m.position = pos
    m.material_override = _mat(color, 1.0)
    add_child(m)

func _crystal(pos: Vector3, scale_value: float) -> void:
    var m := MeshInstance3D.new()
    var mesh := PrismMesh.new()
    mesh.size = Vector3(0.8, 2.1, 0.8) * scale_value
    m.mesh = mesh
    m.position = pos
    m.rotation_degrees = Vector3(0, 25, 8)
    var material := _mat(Color(0.10, 0.65, 0.95), 0.22)
    material.emission_enabled = true
    material.emission = Color(0.04, 0.35, 0.9)
    material.emission_energy_multiplier = 1.8
    m.material_override = material
    add_child(m)

func _lamp(pos: Vector3) -> void:
    var post := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.10
    mesh.bottom_radius = 0.14
    mesh.height = 2.0
    post.mesh = mesh
    post.position = pos + Vector3(0, 1, 0)
    post.material_override = _mat(Color(0.12, 0.13, 0.18), 0.65)
    add_child(post)
    var orb := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.24
    sphere.height = 0.48
    orb.mesh = sphere
    orb.position = pos + Vector3(0, 2.12, 0)
    var glow := _mat(Color(1.0, 0.42, 0.13), 0.25)
    glow.emission_enabled = true
    glow.emission = Color(1.0, 0.2, 0.04)
    glow.emission_energy_multiplier = 2.0
    orb.material_override = glow
    add_child(orb)

func _process(delta: float) -> void:
    for shard in get_tree().get_nodes_in_group("portal_shards"):
        var phase: float = shard.get_meta("phase", 0.0)
        var base_y: float = shard.get_meta("base_y", shard.position.y)
        shard.rotation.y += delta * 0.55
        shard.position.y = base_y + sin(Time.get_ticks_msec() * 0.0018 + phase) * 0.16

func _make_portal(pos: Vector3) -> void:
    var ring := MeshInstance3D.new()
    var torus := TorusMesh.new()
    torus.inner_radius = 2.0
    torus.outer_radius = 2.25
    ring.mesh = torus
    ring.position = pos + Vector3(0, 3.0, 0)
    ring.rotation_degrees = Vector3(90, 0, 0)
    var material := _mat(Color(0.12, 0.7, 1.0), 0.18)
    material.emission_enabled = true
    material.emission = Color(0.02, 0.4, 1.0)
    material.emission_energy_multiplier = 3.0
    ring.material_override = material
    add_child(ring)

    # Ancient stone frame around the energy ring.
    for side in [-1.0, 1.0]:
        _box("GatePillar", pos + Vector3(side * 2.65, 2.8, 0.0), Vector3(0.72, 5.6, 0.9), Color(0.24, 0.22, 0.24))
        _box("GateBase", pos + Vector3(side * 2.65, 0.28, 0.0), Vector3(1.15, 0.56, 1.25), Color(0.32, 0.25, 0.22))
        _box("GateCapital", pos + Vector3(side * 2.65, 5.55, 0.0), Vector3(1.05, 0.42, 1.2), Color(0.34, 0.27, 0.23))
    _box("GateLintel", pos + Vector3(0, 5.95, 0), Vector3(6.0, 0.62, 1.0), Color(0.27, 0.23, 0.23))

    # Floating crystal fragments echo the island's cyan and violet crystal palette.
    for i in range(8):
        var angle := TAU * float(i) / 8.0
        var shard := MeshInstance3D.new()
        var shard_mesh := PrismMesh.new()
        shard_mesh.size = Vector3(0.34, 1.0 + float(i % 3) * 0.22, 0.34)
        shard.mesh = shard_mesh
        shard.position = pos + Vector3(cos(angle) * 3.15, 2.7 + sin(angle * 2.0) * 0.55, 0.25)
        shard.rotation_degrees = Vector3(0, float(i) * 31.0, 12.0)
        var shard_mat := _mat(Color(0.18, 0.55 + float(i % 2) * 0.18, 0.95), 0.2)
        shard_mat.emission_enabled = true
        shard_mat.emission = Color(0.04, 0.28, 0.9)
        shard_mat.emission_energy_multiplier = 1.5
        shard.material_override = shard_mat
        shard.add_to_group("portal_shards")
        shard.set_meta("phase", float(i) * 0.8)
        shard.set_meta("base_y", shard.position.y)
        add_child(shard)

    var core := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.7
    sphere.height = 3.4
    core.mesh = sphere
    core.position = ring.position
    var cm := _mat(Color(0.04, 0.14, 0.28, 0.55), 0.15)
    cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    cm.emission_enabled = true
    cm.emission = Color(0.02, 0.12, 0.35)
    cm.emission_energy_multiplier = 1.2
    core.material_override = cm
    add_child(core)

    var label := Label3D.new()
    label.text = "THE GATE"
    label.position = pos + Vector3(0, 6.0, 0)
    label.font_size = 48
    label.modulate = Color(0.5, 0.85, 1.0)
    add_child(label)

func _mat(color: Color, rough: float) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = rough
    return m
