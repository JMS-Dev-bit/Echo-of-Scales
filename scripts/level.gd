extends Node2D

func _ready():
	var music := $AudioStreamPlayer
	music.finished.connect(music.play)
