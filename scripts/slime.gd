extends CharacterBody2D

@export var move_speed: float = 30.0
@export var direction: int = -1
@export var detection_range: float = 50.0

var _stomped: bool = false
var _player: Node2D = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_area: Area2D = $DamageArea
@onready var stomp_area: Area2D = $StompArea
@onready var _audio: AudioStreamPlayer = $Audio
@onready var _sfx_stomp: AudioStream = preload("res://song/aplastar_slime.ogg")
@onready var _sfx_hurt: AudioStream = preload("res://song/hurt_slime.ogg")

func _ready():
	animated_sprite.play("idle")
	damage_area.body_entered.connect(_on_damage_area_entered)
	stomp_area.body_entered.connect(_on_stomp_area_entered)

func _physics_process(_delta):
	if _stomped:
		return

	if not _player:
		_player = get_tree().current_scene.find_child("Player")

	if is_instance_valid(_player) and global_position.distance_squared_to(_player.global_position) < detection_range * detection_range:
		var dy: float = abs(_player.global_position.y - global_position.y)
		if dy < 32.0:
			if _player.global_position.x > global_position.x:
				direction = 1
			elif _player.global_position.x < global_position.x:
				direction = -1

	velocity.x = direction * move_speed
	move_and_slide()

	if is_on_wall():
		direction *= -1
	animated_sprite.flip_h = direction > 0

func _on_damage_area_entered(body):
	if _stomped:
		return
	if body.has_method("take_damage"):
		body.take_damage(0.5) # Modificado a medio corazón, ¡bien pensado!

func _on_stomp_area_entered(body):
	# Evitamos repetir la muerte si ya fue aplastado
	if _stomped:
		return
		
	# Comprobamos que quien lo pisó sea el jugador (o tenga físicas)
	if body is CharacterBody2D:
		_stomped = true
		_audio.stream = _sfx_stomp
		_audio.play()
		
		# Desactivamos las áreas de colisión para que no dañe al jugador mientras muere
		damage_area.set_deferred("monitoring", false)
		stomp_area.set_deferred("monitoring", false)
		
		# Le damos el impulso al jugador hacia arriba
		body.velocity.y = -250
		
		# Comportamiento visual de muerte
		if animated_sprite.sprite_frames.has_animation("death"):
			animated_sprite.play("death")
			# Espera a que termine la animación de muerte antes de borrar el nodo
			await animated_sprite.animation_finished
		else:
			# Si no hay animación de muerte, espera un frame físico para asegurar el impulso
			await get_tree().physics_frame
			
		queue_free()

func take_damage(_amount: int = 1):
	if _stomped:
		return
	_stomped = true
	_audio.stream = _sfx_hurt
	_audio.play()
	damage_area.set_deferred("monitoring", false)
	stomp_area.set_deferred("monitoring", false)
	if animated_sprite.sprite_frames.has_animation("death"):
		animated_sprite.play("death")
		await animated_sprite.animation_finished
	queue_free()
