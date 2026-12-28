extends Node3D
class_name TrafficCar

@export var speed := 5.0
var route: Array[Vector3] = []
var target_index := 1
var body_root: Node3D

func _ready() -> void:
    _build_vehicle()

func _build_vehicle() -> void:
    var paint := StandardMaterial3D.new()
    paint.albedo_color = Color(0.12, 0.30, 0.62)
    paint.roughness = 0.35
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.07, 0.08, 0.09)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.12, 0.19, 0.22)

    var body := MeshInstance3D.new()
    var body_mesh := BoxMesh.new()
    body_mesh.size = Vector3(1.65, 0.58, 3.1)
    body.mesh = body_mesh
    body.position.y = 0.58
    body.material_override = paint
    add_child(body)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.35, 0.55, 1.45)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.08, 0.05)
    cabin.material_override = glass
    add_child(cabin)

    for x in [-0.84, 0.84]:
        for z in [-1.0, 1.0]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.29
            wheel_mesh.bottom_radius = 0.29
            wheel_mesh.height = 0.16
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            wheel.position = Vector3(x, 0.34, z)
            wheel.material_override = dark
            add_child(wheel)

func _process(delta: float) -> void:
    if route.size() < 2:
        return
    var target := route[target_index]
    var flat_target := Vector3(target.x, global_position.y, target.z)
    var offset := flat_target - global_position
    if offset.length() < 1.2:
        target_index = (target_index + 1) % route.size()
        target = route[target_index]
        flat_target = Vector3(target.x, global_position.y, target.z)
        offset = flat_target - global_position
    if offset.length() > 0.01:
        var direction := offset.normalized()
        global_position += direction * speed * delta
        look_at(global_position + direction, Vector3.UP)
