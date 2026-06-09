extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _audio: AudioStreamPlayer = $AudioStreamPlayer

func _ready():
	animated_sprite.play("spin")

func _on_body_entered(body):
	if body.has_method("add_score"):
		body.add_score(1)
		$CollisionShape2D.set_deferred("disabled", true)
		_audio.play()
		animated_sprite.play("collect")
		await animated_sprite.animation_finished
		queue_free()
