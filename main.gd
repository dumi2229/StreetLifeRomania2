extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")

var player: CharacterBody3D
var car: CharacterBody3D
var status_label: Label
var joystick
var drive_button: Button
var camera_button: Button
var current_mode := "walk"
var wallet := 500
var fuel := 65.0
var max_fuel := 100.0
var nearby_action := ""
var money_label: Label
var interaction_button: Button
var mission_active := false
var mission_stage := 0
var mission_reward := 180
var mission_pickup := Vector3(-10.5, 0.0, -8.0)
var mission_dropoff := Vector3(22.0, 0.0, 28.0)
# v0.8-v1.1: housing, furniture, garage and vehicle customization
var apartment_owned := false
var furniture_level := 0
var garage_owned := false
var car_paint_level := 0
var current_job := ""
var job_active := false
var inventory := {"telefon": 1, "apa": 2, "trusa_medicala": 0, "colete": 0}
var phone_open := false
var crew_name := ""
var crew_members := 1
var weather_index := 0
var world_clock := 8.0
var world_environment: WorldEnvironment
var info_panel: PanelContainer
var apartment_inside := false
var apartment_door := Vector3(-17.0, 0.0, -34.0)
var apartment_interior := Vector3(42.0, 0.0, 42.0)
var garage_position := Vector3(34.0, 0.0, -39.0)

func _ready() -> void:
    _make_district()
    _make_player()
    _make_car()
    _make_traffic()
    _make_delivery_point()
    _make_apartment_interior()
    _make_garage()
    _make_world_environment()
    _make_ui()
    _load_game()

func _material(color: Color, roughness := 0.8) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _box(parent: Node3D, pos: Vector3, box_size: Vector3, color: Color) -> MeshInstance3D:
    var mesh_node := MeshInstance3D.new()
    var box_mesh := BoxMesh.new()
    box_mesh.size = box_size
    mesh_node.mesh = box_mesh
    mesh_node.position = pos
    mesh_node.material_override = _material(color)
    parent.add_child(mesh_node)
    return mesh_node

func _make_static_box(pos: Vector3, box_size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    add_child(body)
    _box(body, Vector3.ZERO, box_size, color)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = box_size
    collision.shape = shape
    body.add_child(collision)

func _make_district() -> void:
    # Main road and sidewalks.
    _make_static_box(Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.20, 0.21, 0.22))
    _box(self, Vector3(0, 0.012, 0), Vector3(12, 0.025, 90), Color(0.12, 0.13, 0.14))
    _box(self, Vector3(0, 0.03, 0), Vector3(0.16, 0.025, 90), Color(0.96, 0.82, 0.30))
    for side in [-1.0, 1.0]:
        _box(self, Vector3(side * 8.0, 0.08, 0), Vector3(3.0, 0.16, 90), Color(0.55, 0.55, 0.53))
        _box(self, Vector3(side * 10.0, 0.12, 0), Vector3(1.0, 0.24, 90), Color(0.38, 0.39, 0.38))

    # Apartment blocks with repeated windows.
    for i in range(5):
        var z := -34.0 + float(i) * 17.0
        _make_apartment(Vector3(-17, 0, z), Color(0.67, 0.58 + float(i % 2) * 0.04, 0.48))
        _make_apartment(Vector3(17, 0, z + 6.0), Color(0.58, 0.64, 0.69))

    # Shops at street level.
    _make_shop(Vector3(-10.5, 0, -8), "MAGAZIN", Color(0.13, 0.40, 0.70))
    _make_shop(Vector3(10.5, 0, 12), "MARKET", Color(0.12, 0.53, 0.32))
    _make_gas_station(Vector3(25, 0, -23))

    # Street furniture and trees.
    for i in range(6):
        var z := -35.0 + float(i) * 14.0
        _make_lamp(Vector3(-6.8, 0, z))
        _make_lamp(Vector3(6.8, 0, z + 6))
        _make_tree(Vector3(-10.2, 0, z + 4))
        _make_tree(Vector3(10.2, 0, z - 3))

func _make_apartment(origin: Vector3, wall_color: Color) -> void:
    var root_node := Node3D.new()
    root_node.position = origin
    add_child(root_node)
    _box(root_node, Vector3(0, 4.0, 0), Vector3(8.5, 8.0, 9.0), wall_color)
    _box(root_node, Vector3(0, 8.08, 0), Vector3(8.7, 0.18, 9.2), Color(0.25, 0.27, 0.29))
    for floor_index in range(3):
        for window_index in range(3):
            var x := -2.7 + float(window_index) * 2.7
            var y := 2.0 + float(floor_index) * 2.3
            _box(root_node, Vector3(x, y, -4.56), Vector3(1.25, 1.15, 0.08), Color(0.12, 0.22, 0.28))
            _box(root_node, Vector3(x, y, 4.56), Vector3(1.25, 1.15, 0.08), Color(0.12, 0.22, 0.28))
    _box(root_node, Vector3(0, 0.9, -4.62), Vector3(1.7, 1.8, 0.12), Color(0.25, 0.18, 0.12))

func _make_shop(origin: Vector3, sign_text: String, sign_color: Color) -> void:
    var root_node := Node3D.new()
    root_node.position = origin
    add_child(root_node)
    _box(root_node, Vector3(0, 1.6, 0), Vector3(5.5, 3.2, 4.2), Color(0.72, 0.70, 0.62))
    _box(root_node, Vector3(0, 2.9, -2.14), Vector3(5.7, 0.55, 0.16), sign_color)
    _box(root_node, Vector3(0, 1.45, -2.16), Vector3(2.6, 1.7, 0.10), Color(0.13, 0.23, 0.27))
    _box(root_node, Vector3(-1.85, 1.35, -2.18), Vector3(0.9, 1.5, 0.12), Color(0.35, 0.24, 0.16))
    var label := Label3D.new()
    label.text = sign_text
    label.position = Vector3(0, 2.92, -2.28)
    label.font_size = 44
    label.pixel_size = 0.008
    label.modulate = Color.WHITE
    root_node.add_child(label)
    # Simple walk-in shop interior props, visible through the front opening.
    _box(root_node, Vector3(-1.35, 0.75, 0.45), Vector3(0.65, 1.5, 2.2), Color(0.42, 0.30, 0.18))
    _box(root_node, Vector3(1.25, 0.65, 0.55), Vector3(0.7, 1.3, 2.0), Color(0.38, 0.29, 0.20))
    _box(root_node, Vector3(0.0, 0.58, 1.25), Vector3(2.4, 1.0, 0.65), Color(0.30, 0.20, 0.13))
    _box(root_node, Vector3(0.0, 1.15, 1.25), Vector3(2.5, 0.12, 0.72), Color(0.58, 0.43, 0.25))

func _make_gas_station(origin: Vector3) -> void:
    var root_node := Node3D.new()
    root_node.position = origin
    add_child(root_node)
    _box(root_node, Vector3(0, 0.12, 0), Vector3(12, 0.24, 14), Color(0.32, 0.33, 0.32))
    _box(root_node, Vector3(0, 3.4, 0), Vector3(11, 0.45, 7), Color(0.88, 0.10, 0.06))
    for x in [-4.3, 4.3]:
        for z in [-2.4, 2.4]:
            _box(root_node, Vector3(x, 1.7, z), Vector3(0.22, 3.4, 0.22), Color(0.75, 0.76, 0.77))
    for x in [-2.5, 0.0, 2.5]:
        _box(root_node, Vector3(x, 0.8, 0), Vector3(0.8, 1.6, 0.7), Color(0.82, 0.82, 0.78))
        _box(root_node, Vector3(x, 1.2, -0.37), Vector3(0.5, 0.48, 0.06), Color(0.10, 0.20, 0.22))
    var label := Label3D.new()
    label.text = "BENZINARIE"
    label.position = Vector3(0, 3.75, -3.2)
    label.font_size = 42
    label.pixel_size = 0.009
    root_node.add_child(label)

func _make_lamp(pos: Vector3) -> void:
    _box(self, pos + Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), Color(0.18, 0.19, 0.20))
    _box(self, pos + Vector3(0.45, 4.0, 0), Vector3(1.0, 0.12, 0.12), Color(0.18, 0.19, 0.20))
    _box(self, pos + Vector3(0.88, 3.88, 0), Vector3(0.45, 0.16, 0.35), Color(1.0, 0.88, 0.56))

func _make_tree(pos: Vector3) -> void:
    _box(self, pos + Vector3(0, 0.8, 0), Vector3(0.28, 1.6, 0.28), Color(0.30, 0.18, 0.10))
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    crown.mesh = sphere
    crown.position = pos + Vector3(0, 2.0, 0)
    crown.material_override = _material(Color(0.12, 0.36, 0.17))
    add_child(crown)

func _make_traffic() -> void:
    var route: Array[Vector3] = [
        Vector3(-4.0, 0.0, 42.0),
        Vector3(-4.0, 0.0, -42.0),
        Vector3(4.0, 0.0, -42.0),
        Vector3(4.0, 0.0, 42.0)
    ]
    for i in range(3):
        var traffic = Node3D.new()
        traffic.set_script(TRAFFIC_SCRIPT)
        traffic.route = route
        traffic.speed = 4.0 + float(i) * 1.3
        traffic.position = route[0] + Vector3(0, 0, float(i) * 18.0)
        add_child(traffic)

func _make_apartment_interior() -> void:
    var room := Node3D.new()
    room.name = "ApartmentInterior"
    room.position = apartment_interior
    add_child(room)
    _box(room, Vector3(0, -0.15, 0), Vector3(12, 0.3, 10), Color(0.52, 0.48, 0.40))
    _box(room, Vector3(0, 2.2, -4.9), Vector3(12, 4.5, 0.2), Color(0.78, 0.72, 0.60))
    _box(room, Vector3(-5.9, 2.2, 0), Vector3(0.2, 4.5, 10), Color(0.70, 0.68, 0.61))
    _box(room, Vector3(5.9, 2.2, 0), Vector3(0.2, 4.5, 10), Color(0.70, 0.68, 0.61))
    _box(room, Vector3(0, 4.45, 0), Vector3(12, 0.2, 10), Color(0.86, 0.83, 0.75))
    _box(room, Vector3(-2.6, 0.55, -1.7), Vector3(3.0, 1.0, 1.5), Color(0.22, 0.30, 0.48))
    _box(room, Vector3(2.4, 0.5, 2.1), Vector3(2.0, 0.9, 1.0), Color(0.36, 0.22, 0.13))
    _box(room, Vector3(0, 0.65, -3.4), Vector3(1.6, 1.3, 0.7), Color(0.35, 0.24, 0.15))
    var label := Label3D.new()
    label.text = "APARTAMENTUL MEU"
    label.position = Vector3(0, 3.8, -4.7)
    label.font_size = 38
    label.pixel_size = 0.009
    room.add_child(label)

func _make_garage() -> void:
    var garage := Node3D.new()
    garage.position = garage_position
    add_child(garage)
    _box(garage, Vector3(0, 0.1, 0), Vector3(12, 0.2, 10), Color(0.30, 0.31, 0.32))
    _box(garage, Vector3(0, 2.0, -4.8), Vector3(12, 4.0, 0.25), Color(0.52, 0.54, 0.56))
    _box(garage, Vector3(-5.8, 2.0, 0), Vector3(0.25, 4.0, 10), Color(0.52, 0.54, 0.56))
    _box(garage, Vector3(5.8, 2.0, 0), Vector3(0.25, 4.0, 10), Color(0.52, 0.54, 0.56))
    _box(garage, Vector3(0, 4.0, 0), Vector3(12, 0.25, 10), Color(0.24, 0.26, 0.28))
    var label := Label3D.new()
    label.text = "GARAJ"
    label.position = Vector3(0, 3.2, 4.6)
    label.font_size = 52
    label.pixel_size = 0.01
    garage.add_child(label)

func _make_delivery_point() -> void:
    var marker := MeshInstance3D.new()
    var ring := CylinderMesh.new()
    ring.top_radius = 1.4
    ring.bottom_radius = 1.4
    ring.height = 0.08
    marker.mesh = ring
    marker.position = mission_dropoff + Vector3(0, 0.08, 0)
    marker.material_override = _material(Color(0.95, 0.72, 0.12, 0.75))
    add_child(marker)
    var label := Label3D.new()
    label.text = "OBIECTIV RP"
    label.position = mission_dropoff + Vector3(0, 2.2, 0)
    label.font_size = 48
    label.pixel_size = 0.009
    add_child(label)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(-2, 1, 8)
    add_child(player)

func _make_car() -> void:
    car = CharacterBody3D.new()
    car.set_script(CAR_SCRIPT)
    car.position = Vector3(2, 0.8, 3)
    add_child(car)

func _make_world_environment() -> void:
    world_environment = WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.60, 0.68)
    env.ambient_light_energy = 0.7
    world_environment.environment = env
    add_child(world_environment)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14, 14)
    panel.custom_minimum_size = Vector2(270, 58)
    layer.add_child(panel)
    var col := VBoxContainer.new()
    panel.add_child(col)
    status_label = Label.new()
    status_label.text = "STREET LIFE: ROMANIA | District 0.6"
    col.add_child(status_label)
    money_label = Label.new()
    col.add_child(money_label)
    _refresh_money()
    drive_button = Button.new()
    drive_button.text = "INTRĂ ÎN MAȘINĂ"
    drive_button.custom_minimum_size = Vector2(190, 48)
    drive_button.position = Vector2(14, 82)
    drive_button.pressed.connect(_toggle_vehicle)
    layer.add_child(drive_button)
    interaction_button = Button.new()
    interaction_button.text = "INTERACȚIONEAZĂ"
    interaction_button.custom_minimum_size = Vector2(190, 48)
    interaction_button.position = Vector2(14, 136)
    interaction_button.pressed.connect(_interact)
    interaction_button.visible = false
    layer.add_child(interaction_button)

    var mission_button := Button.new()
    mission_button.text = "JOB: LIVRARE"
    mission_button.custom_minimum_size = Vector2(150, 48)
    mission_button.position = Vector2(14, 190)
    mission_button.pressed.connect(_start_delivery)
    layer.add_child(mission_button)

    var save_button := Button.new()
    save_button.text = "SALVEAZĂ"
    save_button.custom_minimum_size = Vector2(130, 44)
    save_button.position = Vector2(14, 246)
    save_button.pressed.connect(_save_game)
    layer.add_child(save_button)

    joystick = Control.new()
    joystick.set_script(JOYSTICK_SCRIPT)
    joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    joystick.position = Vector2(24, -198)
    joystick.custom_minimum_size = Vector2(180, 180)
    joystick.value_changed.connect(_on_joystick_changed)
    layer.add_child(joystick)

    var steer_left := _make_button(layer, "◀", Vector2(-210, -110), Vector2(76, 64))
    steer_left.button_down.connect(func(): car.steer_input = -1.0)
    steer_left.button_up.connect(func(): car.steer_input = 0.0)
    var steer_right := _make_button(layer, "▶", Vector2(-124, -110), Vector2(76, 64))
    steer_right.button_down.connect(func(): car.steer_input = 1.0)
    steer_right.button_up.connect(func(): car.steer_input = 0.0)
    var accel := _make_button(layer, "ACCEL", Vector2(-112, -205), Vector2(100, 76))
    accel.button_down.connect(func(): car.throttle_input = 1.0)
    accel.button_up.connect(func(): car.throttle_input = 0.0)
    var brake := _make_button(layer, "FRÂNĂ", Vector2(-222, -205), Vector2(100, 76))
    brake.button_down.connect(func(): Input.action_press("ui_down"))
    brake.button_up.connect(func(): Input.action_release("ui_down"))
    camera_button = _make_button(layer, "CAMERĂ", Vector2(-142, -286), Vector2(130, 58))
    camera_button.pressed.connect(_toggle_camera)
    camera_button.visible = false
    var hint := Label.new()
    hint.text = "Apropie-te de mașină pentru a intra. Trafic demonstrativ."
    hint.position = Vector2(16, 145)
    layer.add_child(hint)

    # Job desk: five distinct role-play contracts.
    var job_y := 310
    var jobs := [
        ["POLIȚIE", "politie"],
        ["AMBULANȚĂ", "medic"],
        ["TAXI", "taxi"],
        ["ȘOFER TIR", "tir"],
        ["CONSTRUCȚII", "constructii"]
    ]
    for item in jobs:
        var job_button := Button.new()
        job_button.text = item[0]
        job_button.custom_minimum_size = Vector2(142, 38)
        job_button.position = Vector2(14, job_y)
        job_button.pressed.connect(_start_role_job.bind(item[1]))
        layer.add_child(job_button)
        job_y += 42

    var phone_button := Button.new()
    phone_button.text = "TELEFON"
    phone_button.custom_minimum_size = Vector2(112, 42)
    phone_button.position = Vector2(14, job_y + 4)
    phone_button.pressed.connect(_toggle_phone)
    layer.add_child(phone_button)

    var inventory_button := Button.new()
    inventory_button.text = "INVENTAR"
    inventory_button.custom_minimum_size = Vector2(112, 42)
    inventory_button.position = Vector2(134, job_y + 4)
    inventory_button.pressed.connect(_show_inventory)
    layer.add_child(inventory_button)

    var crew_button := Button.new()
    crew_button.text = "CREW"
    crew_button.custom_minimum_size = Vector2(112, 42)
    crew_button.position = Vector2(14, job_y + 52)
    crew_button.pressed.connect(_manage_crew)
    layer.add_child(crew_button)

    var weather_button := Button.new()
    weather_button.text = "VREME"
    weather_button.custom_minimum_size = Vector2(112, 42)
    weather_button.position = Vector2(134, job_y + 52)
    weather_button.pressed.connect(_cycle_weather)
    layer.add_child(weather_button)

    var profile_button := Button.new()
    profile_button.text = "PROFIL"
    profile_button.custom_minimum_size = Vector2(112, 42)
    profile_button.position = Vector2(14, job_y + 100)
    profile_button.pressed.connect(_show_profile)
    layer.add_child(profile_button)

func _make_button(parent: Node, caption: String, offset: Vector2, button_size: Vector2) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = button_size
    button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    button.position = offset
    button.add_theme_font_size_override("font_size", 20)
    parent.add_child(button)
    return button

func _process(delta: float) -> void:
    world_clock = fmod(world_clock + delta * 0.015, 24.0)
    if current_mode != "walk":
        nearby_action = ""
        interaction_button.visible = false
        return
    var p := player.global_position
    if apartment_inside and p.distance_to(apartment_interior) < 10.0:
        nearby_action = "leave_apartment"
        interaction_button.text = "MOBILIER +100 / IEȘI"
        interaction_button.visible = true
    elif p.distance_to(apartment_door) < 7.0:
        nearby_action = "apartment"
        interaction_button.text = "INTRĂ / CUMPĂRĂ APARTAMENT"
        interaction_button.visible = true
    elif p.distance_to(garage_position) < 9.0:
        nearby_action = "garage"
        interaction_button.text = "GARAJ / PARCHEAZĂ"
        interaction_button.visible = true
    elif p.distance_to(Vector3(25, 0, -23)) < 8.0:
        nearby_action = "fuel"
        interaction_button.text = "ALIMENTEAZĂ (80 lei)"
        interaction_button.visible = true
    elif p.distance_to(Vector3(-10.5, 0, -8)) < 7.0 or p.distance_to(Vector3(10.5, 0, 12)) < 7.0:
        nearby_action = "shop"
        interaction_button.text = "INTRĂ ÎN MAGAZIN"
        interaction_button.visible = true
    elif job_active and p.distance_to(mission_dropoff) < 6.0:
        nearby_action = "job_finish"
        interaction_button.text = "ÎNCHEIE CONTRACTUL"
        interaction_button.visible = true
    elif mission_active and mission_stage == 1 and p.distance_to(mission_dropoff) < 5.0:
        nearby_action = "delivery"
        interaction_button.text = "PREDĂ COMANDA"
        interaction_button.visible = true
    else:
        nearby_action = ""
        interaction_button.visible = false

func _refresh_money() -> void:
    if money_label:
        money_label.text = "Bani: " + str(wallet) + " lei | Combustibil: " + str(round(fuel)) + "%"

func _interact() -> void:
    match nearby_action:
        "fuel":
            if wallet >= 80 and fuel < max_fuel:
                wallet -= 80
                fuel = min(max_fuel, fuel + 35.0)
                status_label.text = "Ai alimentat mașina. -80 lei."
            elif fuel >= max_fuel:
                status_label.text = "Rezervorul este plin."
            else:
                status_label.text = "Nu ai suficienți bani."
        "shop":
            status_label.text = "Magazin deschis: rafturi și tejghea. Produsele vor fi adăugate ulterior."
        "apartment":
            if not apartment_owned:
                if wallet >= 300:
                    wallet -= 300
                    apartment_owned = true
                    status_label.text = "Apartament cumpărat! Ai acum locuința ta."
                else:
                    status_label.text = "Apartamentul costă 300 lei. Mai strânge bani."
            else:
                apartment_inside = true
                player.global_position = apartment_interior + Vector3(0, 1, 2.8)
                status_label.text = "Ai intrat în apartamentul tău."
        "leave_apartment":
            if furniture_level < 2 and wallet >= 100:
                wallet -= 100
                furniture_level += 1
                _upgrade_furniture()
                status_label.text = "Ai îmbunătățit mobilierul locuinței. -100 lei."
            else:
                apartment_inside = false
                player.global_position = apartment_door + Vector3(0, 1, 5.5)
                status_label.text = "Ai ieșit din apartament."
                _save_game()
        "leave_apartment_unused":
            apartment_inside = false
            player.global_position = apartment_door + Vector3(0, 1, 5.5)
            status_label.text = "Ai ieșit din apartament."
        "garage":
            if not garage_owned:
                if wallet >= 200:
                    wallet -= 200
                    garage_owned = true
                    status_label.text = "Garaj cumpărat! Acum poți parca aici."
                else:
                    status_label.text = "Garajul costă 200 lei."
            else:
                car.global_position = garage_position + Vector3(0, 1, 0)
                car.velocity = Vector3.ZERO
                status_label.text = "Mașina ta este în garaj."
                if car_paint_level == 0 and wallet >= 120:
                    wallet -= 120
                    car_paint_level = 1
                    status_label.text = "Ai cumpărat vopsea nouă pentru mașină. -120 lei."
                    _repaint_car()
                elif car_paint_level > 0:
                    status_label.text = "Mașina este parcată în garaj."
        "delivery":
            wallet += mission_reward
            mission_active = false
            mission_stage = 0
            status_label.text = "Livrare reușită! Ai câștigat " + str(mission_reward) + " lei."
        "job_finish":
            var payout := _job_payout(current_job)
            wallet += payout
            status_label.text = "Contract încheiat: +" + str(payout) + " lei."
            current_job = ""
            job_active = false
        _:
            return
    _refresh_money()
    _save_game()

func _start_delivery() -> void:
    if mission_active:
        status_label.text = "Ai deja o livrare activă. Mergi la markerul LIVRARE."
        return
    mission_active = true
    mission_stage = 1
    status_label.text = "Comandă preluată! Mergi la markerul galben pentru livrare."
    _save_game()

func _on_joystick_changed(value: Vector2) -> void:
    if current_mode == "walk":
        player.move_input = value

func _toggle_vehicle() -> void:
    if current_mode == "walk":
        if player.global_position.distance_to(car.global_position) < 5.0:
            current_mode = "drive"
            player.visible = false
            player.set_physics_process(false)
            player.camera.current = false
            car.set_physics_process(true)
            car.camera.current = true
            joystick.visible = false
            camera_button.visible = true
            drive_button.text = "IEȘI DIN MAȘINĂ"
            status_label.text = "La volan! Ai grijă la trafic."
        else:
            status_label.text = "Apropie-te de mașină."
    else:
        current_mode = "walk"
        player.global_position = car.global_position + Vector3(2, 0, 0)
        player.visible = true
        player.set_physics_process(true)
        player.camera.current = true
        car.camera.current = false
        car.set_physics_process(false)
        car.throttle_input = 0.0
        car.steer_input = 0.0
        joystick.visible = true
        camera_button.visible = false
        drive_button.text = "INTRĂ ÎN MAȘINĂ"
        status_label.text = "Ești pe jos."
        _save_game()

func _toggle_camera() -> void:
    car.toggle_camera()
    camera_button.text = "CAMERĂ: INTERIOR" if car.cockpit_view else "CAMERĂ: EXTERIOR"


func _start_role_job(role: String) -> void:
    if job_active or mission_active:
        status_label.text = "Ai deja un contract activ. Termină-l înainte."
        return
    current_job = role
    job_active = true
    status_label.text = "Contract " + _job_title(role) + " acceptat. Mergi la markerul LIVRARE."
    _save_game()

func _job_title(role: String) -> String:
    match role:
        "politie": return "Poliție — patrulare RP"
        "medic": return "Ambulanță — intervenție RP"
        "taxi": return "Taxi — cursă urbană"
        "tir": return "Șofer TIR — transport marfă"
        "constructii": return "Construcții — lucrare locală"
    return "Local"

func _job_payout(role: String) -> int:
    match role:
        "politie": return 220
        "medic": return 240
        "taxi": return 160
        "tir": return 280
        "constructii": return 200
    return 100

func _toggle_phone() -> void:
    phone_open = not phone_open
    if phone_open:
        status_label.text = "TELEFON | Contacte: 3 | GPS: markerul galben | Bancă: " + str(wallet) + " lei | Anunțuri: disponibile în viitor."
    else:
        status_label.text = "Telefon închis."

func _show_inventory() -> void:
    status_label.text = "INVENTAR | Telefon x1 | Apă x2 | Trusă medicală x" + str(inventory["trusa_medicala"]) + " | Vestă x" + str(inventory["colete"])

func _manage_crew() -> void:
    if crew_name == "":
        crew_name = "LUPII_DIN_CARTIER"
        crew_members = 1
        status_label.text = "Crew creat: " + crew_name + ". Lider: tu. Sistem local demonstrativ."
    else:
        crew_members += 1
        status_label.text = crew_name + " | membri locali: " + str(crew_members) + ". Invitațiile online vin într-o etapă multiplayer."

func _cycle_weather() -> void:
    weather_index = (weather_index + 1) % 4
    var env := world_environment.environment
    match weather_index:
        0:
            env.ambient_light_color = Color(0.62, 0.66, 0.74)
            env.ambient_light_energy = 0.8
            status_label.text = "Vreme: senin."
        1:
            env.ambient_light_color = Color(0.38, 0.43, 0.50)
            env.ambient_light_energy = 0.55
            status_label.text = "Vreme: înnorat."
        2:
            env.ambient_light_color = Color(0.28, 0.34, 0.43)
            env.ambient_light_energy = 0.42
            status_label.text = "Vreme: ploaie (efect vizual simplificat)."
        3:
            env.ambient_light_color = Color(0.72, 0.55, 0.34)
            env.ambient_light_energy = 0.45
            status_label.text = "Vreme: seară."
    _save_game()

func _show_profile() -> void:
    var rank := "Agarici"
    if wallet >= 2500:
        rank = "Romanian Final Boss"
    elif wallet >= 1500:
        rank = "Samsar"
    elif wallet >= 900:
        rank = "Vinde telefoane"
    elif wallet >= 600:
        rank = "Șmecher fără țigări"
    status_label.text = "PROFIL | Rang: " + rank + " | Bani: " + str(wallet) + " lei | Crew: " + (crew_name if crew_name != "" else "fără crew")

func _save_game() -> void:
    var save_data := {
        "wallet": wallet,
        "fuel": fuel,
        "player_position": [player.global_position.x, player.global_position.y, player.global_position.z],
        "mission_active": mission_active,
        "mission_stage": mission_stage,
        "apartment_owned": apartment_owned,
        "furniture_level": furniture_level,
        "garage_owned": garage_owned,
        "car_paint_level": car_paint_level,
        "current_job": current_job,
        "job_active": job_active,
        "crew_name": crew_name,
        "crew_members": crew_members,
        "weather_index": weather_index
    }
    var file := FileAccess.open("user://streetlife_save.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(save_data))
        status_label.text = "Progres salvat pe dispozitiv."

func _load_game() -> void:
    if not FileAccess.file_exists("user://streetlife_save.json"):
        _refresh_money()
        return
    var file := FileAccess.open("user://streetlife_save.json", FileAccess.READ)
    if not file:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    wallet = int(parsed.get("wallet", wallet))
    fuel = clampf(float(parsed.get("fuel", fuel)), 0.0, max_fuel)
    mission_active = bool(parsed.get("mission_active", false))
    mission_stage = int(parsed.get("mission_stage", 0))
    apartment_owned = bool(parsed.get("apartment_owned", false))
    furniture_level = int(parsed.get("furniture_level", 0))
    garage_owned = bool(parsed.get("garage_owned", false))
    car_paint_level = int(parsed.get("car_paint_level", 0))
    current_job = str(parsed.get("current_job", ""))
    job_active = bool(parsed.get("job_active", false))
    crew_name = str(parsed.get("crew_name", ""))
    crew_members = int(parsed.get("crew_members", 1))
    weather_index = int(parsed.get("weather_index", 0))
    if furniture_level > 0:
        _upgrade_furniture()
    if car_paint_level > 0:
        _repaint_car()
    var saved_position = parsed.get("player_position", [])
    if saved_position is Array and saved_position.size() == 3:
        player.global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
    _refresh_money()
    status_label.text = "Progres încărcat."


func _upgrade_furniture() -> void:
    var room := get_node_or_null("ApartmentInterior")
    # Furniture visuals are added as independent props inside the room.
    var sofa_color := Color(0.18, 0.38, 0.24) if furniture_level == 1 else Color(0.35, 0.22, 0.48)
    _box(self, apartment_interior + Vector3(-2.6, 0.55, -1.7), Vector3(3.1, 1.0, 1.55), sofa_color)
    _box(self, apartment_interior + Vector3(2.4, 0.5, 2.1), Vector3(2.1, 0.9, 1.1), Color(0.55, 0.38, 0.20))

func _repaint_car() -> void:
    # A visible color change for the prototype vehicle.
    var body_node := car.get_node_or_null("Body")
    if body_node is MeshInstance3D:
        body_node.material_override = _material(Color(0.08, 0.25, 0.72))
