extends Control
class_name VirtualJoystick

signal value_changed(value: Vector2)

@export var base_color := Color(0.12, 0.14, 0.18, 0.62)
@export var knob_color := Color(0.82, 0.84, 0.88, 0.88)

var value := Vector2.ZERO
var _touching := false
var _pointer_id := -1
var _knob_offset := Vector2.ZERO
var _radius := 68.0

func _ready() -> void:
    custom_minimum_size = Vector2(180, 180)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, _radius + 8.0, Color(0.0, 0.0, 0.0, 0.22))
    draw_circle(center, _radius, base_color)
    draw_arc(center, _radius, 0.0, TAU, 48, Color(1, 1, 1, 0.28), 2.0)
    draw_circle(center + _knob_offset, 31.0, knob_color)
    draw_arc(center + _knob_offset, 31.0, 0.0, TAU, 36, Color(1, 1, 1, 0.55), 2.0)

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and not _touching:
            _touching = true
            _pointer_id = event.index
            _update_from_position(event.position)
            accept_event()
        elif not event.pressed and event.index == _pointer_id:
            _release_stick()
            accept_event()
    elif event is InputEventScreenDrag and _touching and event.index == _pointer_id:
        _update_from_position(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _touching = true
            _update_from_position(event.position)
        else:
            _release_stick()
    elif event is InputEventMouseMotion and _touching:
        _update_from_position(event.position)

func _update_from_position(local_pos: Vector2) -> void:
    var center := size * 0.5
    var offset := local_pos - center
    if offset.length() > _radius:
        offset = offset.normalized() * _radius
    _knob_offset = offset
    value = Vector2(offset.x / _radius, offset.y / _radius)
    value_changed.emit(value)
    queue_redraw()

func _release_stick() -> void:
    _touching = false
    _pointer_id = -1
    _knob_offset = Vector2.ZERO
    value = Vector2.ZERO
    value_changed.emit(value)
    queue_redraw()
