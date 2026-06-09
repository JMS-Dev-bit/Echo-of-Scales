extends Camera2D

@export var target: Node2D
@export var follow_speed: float = 5.0 # Lower = smoother/slower
@export var offset_y: float = -40.0
@export var look_ahead_distance: float = 50.0
@export var look_ahead_speed: float = 3.0

var _current_look_ahead: float = 0.0

func _physics_process(delta: float) -> void:
	if not target:
		return

	var target_look_ahead := 0.0
	if target.get("velocity") and abs(target.velocity.x) > 10.0:
		target_look_ahead = sign(target.velocity.x) * look_ahead_distance

	_current_look_ahead = move_toward(_current_look_ahead, target_look_ahead, look_ahead_speed * look_ahead_distance * delta)

	var target_pos = target.global_position + Vector2(_current_look_ahead, offset_y)

	global_position = global_position.lerp(target_pos, follow_speed * delta)
