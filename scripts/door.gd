extends Area2D

const TOTAL_COINS := 8
var _triggered := false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if _triggered:
		return
	if not body.has_method("add_score"):
		return
	if body.score < TOTAL_COINS:
		return
	_triggered = true
	get_tree().call_deferred("change_scene_to_file", "res://scenes/win.tscn")
