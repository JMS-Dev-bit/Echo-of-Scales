extends CanvasLayer

@onready var label: Label = $Label

var _player: Node
var _last_health := -1.0
var _hearts: Array = []
var _last_score := -1

@onready var _heart_texture := preload("res://sprites/Backgrounds/UI/hearts.png")

func _ready():
	await get_tree().current_scene.ready
	_player = get_tree().current_scene.find_child("Player")
	if _player:
		build_hearts()

func build_hearts():
	var count := int(_player.max_health)
	for i in count:
		var heart := Sprite2D.new()
		heart.texture = _heart_texture
		heart.region_enabled = true
		heart.region_rect = Rect2(16, 0, 16, 16)
		heart.position = Vector2(i * 20 + 10, 20)
		add_child(heart)
		_hearts.append(heart)

func _process(_delta):
	if not _player:
		return
	
	if not is_equal_approx(_player.current_health, _last_health):
		_last_health = _player.current_health
		for i in _hearts.size():
			var heart_value: float = _player.current_health - i
			if heart_value >= 1.0:
				_hearts[i].region_rect = Rect2(16, 0, 16, 16)
			elif heart_value >= 0.5:
				_hearts[i].region_rect = Rect2(32, 0, 16, 16)
			else:
				_hearts[i].region_rect = Rect2(48, 0, 16, 16)
	
	if _player.score != _last_score:
		_last_score = _player.score
		label.text = str(_last_score)
