extends CharacterBody3D

var speed := 5.0
var gravity := 18.0
var move_input := Vector2.ZERO
var camera: Camera3D

func _ready() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    body_mesh.mesh = capsule
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.15, 0.35, 0.85)
    body_mesh.material_override = mat
    body_mesh.position.y = 0.85
    add_child(body_mesh)

    var shape_node := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.38
    shape.height = 1.7
    shape_node.shape = shape
    shape_node.position.y = 0.85
    add_child(shape_node)

    camera = Camera3D.new()
    camera.position = Vector3(0, 3.2, 5.5)
    camera.look_at(Vector3(0, 0.9, 0))
    camera.current = true
    add_child(camera)

func _physics_process(delta: float) -> void:
    var keyboard := Vector2(
        Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
        Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    )
    var input_vector := move_input if move_input.length() > 0.05 else keyboard
    var dir := Vector3(input_vector.x, 0, input_vector.y).normalized()
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
