extends CharacterBody2D

@export var speed: float = 150.0
@export var jump_velocity: float = -350.0
@export var max_health: float = 5.0

var gravity: float = 980.0

enum State { IDLE, RUN, JUMP, FALL, HURT }
var current_state: State = State.IDLE
var _jump_held := false

var current_health: float
var score: int = 0
var invincible := false
var _stunned := false
var _attacking := false
const INVINCIBILITY_TIME := 1.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _attack_area: Area2D = $AreaAtaque
@onready var _audio: AudioStreamPlayer = $Audio

@onready var _sfx_jump := preload("res://song/jump_cat.ogg")
@onready var _sfx_hurt := preload("res://song/daño-recibido.ogg")
@onready var _sfx_attack := preload("res://song/cat.ogg")

func _ready():
	current_health = max_health

func take_damage(amount: float = 1.0):
	if invincible or current_health <= 0:
		return
	current_health -= amount
	invincible = true
	_stunned = true
	velocity = Vector2.ZERO
	_audio.stream = _sfx_hurt
	_audio.play()
	animated_sprite.play("hurt")
	await animated_sprite.animation_finished
	_stunned = false
	if current_health <= 0:
		die()
		return
	current_state = State.IDLE
	_update_animation()

	var blink := create_tween()
	blink.tween_property(animated_sprite, "modulate", Color(1, 1, 1, 0.3), 0.08)
	blink.tween_property(animated_sprite, "modulate", Color(1, 1, 1, 1.0), 0.08)
	blink.set_loops()

	await get_tree().create_timer(INVINCIBILITY_TIME).timeout
	blink.kill()
	animated_sprite.modulate = Color(1, 1, 1, 1.0)
	invincible = false

func die():
	set_physics_process(false)
	animated_sprite.play("hurt")
	await animated_sprite.animation_finished
	get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	if _stunned:
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		return

	if _attacking:
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		return

	# Gravedad
	if not is_on_floor():
		velocity.y += gravity * delta

	# Movimiento Horizontal
	var direction := _get_input_dir()
	if direction != 0:
		velocity.x = direction * speed
		animated_sprite.flip_h = direction > 0
	else:
		velocity.x = move_toward(velocity.x, 0, speed * 15 * delta)

	# Lógica del Salto
	if _jump_just_pressed() and is_on_floor():
		velocity.y = jump_velocity
		_audio.stream = _sfx_jump
		_audio.play()

	move_and_slide()
	_update_animation()

func _get_input_dir() -> float:
	var d := Input.get_axis("move_left", "move_right")
	if d != 0:
		return d
	
	var raw := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		raw -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		raw += 1
	return raw

func _jump_just_pressed() -> bool:
	if Input.is_action_just_pressed("jump"):
		return true
		
	var held := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	var just_pressed := held and not _jump_held
	
	_jump_held = held # Se actualiza SIEMPRE, sin importar si entró al IF o no
	return just_pressed

func add_score(amount: int):
	score += amount

func _unhandled_input(event):
	if event is InputEventKey and event.keycode == KEY_F and event.pressed and not event.echo:
		_attack()

func _attack():
	if _attacking or _stunned or current_health <= 0:
		return
	_attacking = true
	if is_on_floor():
		velocity.x = 0
	var dir := 1 if animated_sprite.flip_h else -1
	_attack_area.position = Vector2(dir * 22, -5)
	_attack_area.monitoring = true
	_audio.stream = _sfx_attack
	_audio.play()
	animated_sprite.play("attack")
	await animated_sprite.animation_finished
	_attack_area.monitoring = false
	_attacking = false
	_update_animation(true)

func _on_attack_hit(body):
	if body.has_method("take_damage"):
		body.take_damage(1)

func _update_animation(force := false):
	var new_state := current_state
	if not is_on_floor():
		new_state = State.JUMP if velocity.y < 0 else State.FALL
	elif abs(velocity.x) > 10:
		new_state = State.RUN
	else:
		new_state = State.IDLE
		
	if new_state == current_state and not force:
		return
		
	current_state = new_state
	match current_state:
		State.IDLE:
			animated_sprite.play("idle")
		State.RUN:
			animated_sprite.play("run")
		State.JUMP:
			animated_sprite.play("jump")
		State.FALL:
			animated_sprite.play("fall")
