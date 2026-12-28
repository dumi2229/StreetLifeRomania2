extends CharacterBody3D

# STREET LIFE: ROMANIA — Dacia-inspired classic sedan prototype.
# Original placeholder geometry; replace with licensed/original art later.

var speed := 0.0
var max_speed := 22.0
var acceleration := 13.0
var braking := 20.0
var throttle_input := 0.0
var steer_input := 0.0
var camera: Camera3D
var cockpit_view := false
var front_wheels: Array[Node3D] = []
var wheel_meshes: Array[MeshInstance3D] = []

func _ready() -> void:
    _build_car()
    set_physics_process(false)

func _mat(color: Color, metallic := 0.0, roughness := 0.65) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metallic
    material.roughness = roughness
    return material

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    return node

func _build_car() -> void:
    var paint := _mat(Color(0.68, 0.055, 0.035), 0.42, 0.28)
    var chrome := _mat(Color(0.72, 0.76, 0.78), 0.8, 0.22)
    var rubber := _mat(Color(0.035, 0.04, 0.045), 0.0, 0.92)
    var glass := _mat(Color(0.10, 0.19, 0.23, 0.82), 0.15, 0.18)
    var dark := _mat(Color(0.075, 0.08, 0.085), 0.0, 0.8)
    var lamp := _mat(Color(1.0, 0.91, 0.68), 0.1, 0.2)
    var tail := _mat(Color(0.65, 0.025, 0.02), 0.1, 0.25)

    # Main body, hood, trunk and cabin.
    _add_box(self, Vector3(1.88, 0.58, 3.75), Vector3(0, 0.72, 0), paint)
    _add_box(self, Vector3(1.82, 0.22, 1.0), Vector3(0, 1.05, -1.32), paint)
    _add_box(self, Vector3(1.82, 0.22, 0.82), Vector3(0, 1.05, 1.42), paint)
    _add_box(self, Vector3(1.52, 0.68, 1.85), Vector3(0, 1.30, -0.10), paint)

    # Windows as dark inset panels.
    _add_box(self, Vector3(1.54, 0.48, 0.045), Vector3(0, 1.34, -1.045), glass)
    _add_box(self, Vector3(1.54, 0.48, 0.045), Vector3(0, 1.34, 0.845), glass)
    _add_box(self, Vector3(0.045, 0.45, 0.78), Vector3(-0.765, 1.34, -0.12), glass)
    _add_box(self, Vector3(0.045, 0.45, 0.78), Vector3(0.765, 1.34, -0.12), glass)

    # Front and rear chrome bumpers.
    _add_box(self, Vector3(1.98, 0.16, 0.12), Vector3(0, 0.58, -1.91), chrome)
    _add_box(self, Vector3(1.98, 0.16, 0.12), Vector3(0, 0.58, 1.91), chrome)
    _add_box(self, Vector3(1.15, 0.12, 0.06), Vector3(0, 0.72, -1.99), dark)

    # Headlights and rear lamps.
    for side in [-1.0, 1.0]:
        _add_box(self, Vector3(0.34, 0.22, 0.055), Vector3(side * 0.66, 0.82, -1.91), lamp)
        _add_box(self, Vector3(0.30, 0.25, 0.06), Vector3(side * 0.68, 0.82, 1.91), tail)
        _add_box(self, Vector3(0.055, 0.055, 0.20), Vector3(side * 0.94, 1.00, -0.25), chrome)

    # Wheels: black tires and simple metallic hubs.
    for x in [-0.98, 0.98]:
        for z in [-1.22, 1.22]:
            var wheel_root := Node3D.new()
            wheel_root.position = Vector3(x, 0.48, z)
            add_child(wheel_root)
            var tire := MeshInstance3D.new()
            var tire_mesh := CylinderMesh.new()
            tire_mesh.top_radius = 0.39
            tire_mesh.bottom_radius = 0.39
            tire_mesh.height = 0.22
            tire.mesh = tire_mesh
            tire.rotation_degrees.z = 90
            tire.material_override = rubber
            wheel_root.add_child(tire)
            var hub := MeshInstance3D.new()
            var hub_mesh := CylinderMesh.new()
            hub_mesh.top_radius = 0.19
            hub_mesh.bottom_radius = 0.19
            hub_mesh.height = 0.235
            hub.mesh = hub_mesh
            hub.rotation_degrees.z = 90
            hub.material_override = chrome
            wheel_root.add_child(hub)
            wheel_meshes.append(tire)
            if z < 0:
                front_wheels.append(wheel_root)

    # Simple interior visible in first-person mode.
    _add_box(self, Vector3(1.34, 0.12, 1.38), Vector3(0, 1.05, -0.05), dark)
    _add_box(self, Vector3(1.35, 0.18, 0.28), Vector3(0, 1.32, -0.72), dark)
    _add_box(self, Vector3(0.13, 0.52, 0.13), Vector3(-0.48, 1.35, -0.64), dark)
    _add_box(self, Vector3(0.13, 0.52, 0.13), Vector3(0.48, 1.35, -0.64), dark)

    # Dashboard and instrument cluster.
    _add_box(self, Vector3(1.40, 0.22, 0.32), Vector3(0, 1.48, -0.84), dark)
    _add_box(self, Vector3(0.44, 0.17, 0.035), Vector3(-0.37, 1.56, -0.665), chrome)
    _add_box(self, Vector3(0.22, 0.10, 0.04), Vector3(0.30, 1.55, -0.66), chrome)

    # Steering column and steering wheel (torus).
    var steering_column := MeshInstance3D.new()
    var column_mesh := CylinderMesh.new()
    column_mesh.top_radius = 0.045
    column_mesh.bottom_radius = 0.045
    column_mesh.height = 0.42
    steering_column.mesh = column_mesh
    steering_column.position = Vector3(-0.43, 1.44, -0.48)
    steering_column.rotation_degrees.x = 68
    steering_column.material_override = chrome
    add_child(steering_column)

    var steering_wheel := MeshInstance3D.new()
    var wheel_ring := TorusMesh.new()
    wheel_ring.inner_radius = 0.16
    wheel_ring.outer_radius = 0.205
    steering_wheel.mesh = wheel_ring
    steering_wheel.position = Vector3(-0.43, 1.57, -0.38)
    steering_wheel.rotation_degrees.x = 68
    steering_wheel.material_override = dark
    add_child(steering_wheel)

    # Seats.
    for x in [-0.43, 0.43]:
        _add_box(self, Vector3(0.52, 0.18, 0.55), Vector3(x, 1.05, 0.10), dark)
        _add_box(self, Vector3(0.52, 0.62, 0.16), Vector3(x, 1.36, 0.38), dark)

    # Collision body.
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.9, 1.45, 3.85)
    collision.shape = shape
    collision.position.y = 0.78
    add_child(collision)

    camera = Camera3D.new()
    add_child(camera)
    set_camera_view(false)

func set_camera_view(first_person: bool) -> void:
    cockpit_view = first_person
    if cockpit_view:
        camera.position = Vector3(-0.30, 1.72, -0.28)
        camera.rotation = Vector3(0.0, 0.0, 0.0)
        camera.fov = 78.0
    else:
        camera.position = Vector3(0.0, 3.0, 6.5)
        camera.look_at(Vector3(0.0, 0.8, 0.0))
        camera.fov = 70.0

func toggle_camera() -> void:
    set_camera_view(not cockpit_view)

func _physics_process(delta: float) -> void:
    var keyboard_throttle := Input.get_action_strength("ui_up")
    var keyboard_reverse := Input.get_action_strength("ui_down")
    var keyboard_steer := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    var throttle := max(throttle_input, keyboard_throttle)
    var reverse := keyboard_reverse

    if throttle > 0.0:
        speed = move_toward(speed, max_speed * throttle, acceleration * delta)
    elif reverse > 0.0:
        speed = move_toward(speed, -max_speed * 0.35 * reverse, braking * delta)
    else:
        speed = move_toward(speed, 0.0, braking * 0.35 * delta)

    var steer := steer_input if abs(steer_input) > 0.05 else keyboard_steer
    if abs(speed) > 0.3:
        rotation.y -= steer * delta * 1.5 * sign(speed)
    for wheel_root in front_wheels:
        wheel_root.rotation.y = -steer * 0.35
    for wheel in wheel_meshes:
        wheel.rotate_x(-speed * delta / 0.39)

    velocity = -global_transform.basis.z * speed
    move_and_slide()
