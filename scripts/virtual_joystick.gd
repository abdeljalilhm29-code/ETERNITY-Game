extends Control

var touch_id := -1
var value := Vector2.ZERO
var knob_position := Vector2.ZERO
const RADIUS := 62.0

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func get_value() -> Vector2:
    return value

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and touch_id == -1:
            touch_id = event.index
            _update_value(event.position)
        elif not event.pressed and event.index == touch_id:
            touch_id = -1
            value = Vector2.ZERO
            knob_position = Vector2.ZERO
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == touch_id:
        _update_value(event.position)

func _update_value(pos: Vector2) -> void:
    var center := size * 0.5
    var delta := pos - center
    if delta.length() > RADIUS:
        delta = delta.normalized() * RADIUS
    knob_position = delta
    value = Vector2(delta.x / RADIUS, delta.y / RADIUS)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, RADIUS + 12.0, Color(0.05, 0.08, 0.15, 0.38))
    draw_arc(center, RADIUS, 0, TAU, 64, Color(0.45, 0.75, 1.0, 0.6), 3.0)
    draw_circle(center + knob_position, 31.0, Color(0.18, 0.62, 0.95, 0.82))
    draw_arc(center + knob_position, 31.0, 0, TAU, 48, Color(0.8, 0.94, 1.0), 2.0)
