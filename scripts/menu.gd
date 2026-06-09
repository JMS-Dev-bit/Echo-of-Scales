extends Control

@onready var _sfx: AudioStreamPlayer = $AudioSFX
@onready var _sfx_hover := preload("res://song/menu-move.ogg")
@onready var _sfx_accept := preload("res://song/menu-accept.ogg")

func _ready():
	$VBoxContainer/Jugar.pressed.connect(_on_jugar_pressed)
	$VBoxContainer/Salir.pressed.connect(_on_salir_pressed)
	var music := $AudioStreamPlayer
	music.finished.connect(music.play)
	_style_buttons()

func _style_buttons():
	for btn in [$VBoxContainer/Jugar, $VBoxContainer/Salir]:
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.25, 0.18, 0.1)
		normal.set_corner_radius_all(8)
		normal.set_content_margin_all(12)

		var hover := StyleBoxFlat.new()
		hover.bg_color = Color(0.38, 0.27, 0.15)
		hover.set_corner_radius_all(8)
		hover.set_content_margin_all(12)

		var pressed := StyleBoxFlat.new()
		pressed.bg_color = Color(0.15, 0.1, 0.05)
		pressed.set_corner_radius_all(8)
		pressed.set_content_margin_all(12)

		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("pressed", pressed)
		btn.add_theme_color_override("font_color", Color(0.98, 0.92, 0.76))
		btn.add_theme_color_override("font_hover_color", Color(1, 1, 1))
		btn.add_theme_color_override("font_pressed_color", Color(0.8, 0.7, 0.5))

func _on_jugar_pressed():
	_sfx.stream = _sfx_accept
	_sfx.play()
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file("res://scenes/level.tscn")

func _on_salir_pressed():
	_sfx.stream = _sfx_accept
	_sfx.play()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()

func _on_button_hover():
	_sfx.stream = _sfx_hover
	_sfx.play()
