extends CharacterBody2D

@export var move_speed: float = 35.0
@export var direction: int = -1
@export var detection_range: float = 90.0

const GRAVITY: float = 980.0

var _player: Node2D = null
var _flip_cooldown: float = 0.0
const FLIP_COOLDOWN: float = 0.25

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_area: Area2D = $DamageArea
@onready var _ray_front: RayCast2D = $RayFront

func _ready():
	animated_sprite.play("walk")
	damage_area.body_entered.connect(_on_damage_area_entered)

func _physics_process(delta):
	velocity.y += GRAVITY * delta

	_ray_front.target_position = Vector2(direction * 10, 28)

	if not _player:
		_player = get_tree().current_scene.find_child("Player")

	if is_instance_valid(_player) and global_position.distance_squared_to(_player.global_position) < detection_range * detection_range:
		var dy: float = abs(_player.global_position.y - global_position.y)
		if dy < 32.0:
			if _player.global_position.x > global_position.x:
				direction = 1
			elif _player.global_position.x < global_position.x:
				direction = -1
			animated_sprite.flip_h = direction < 0

	velocity.x = direction * move_speed
	move_and_slide()

	_flip_cooldown -= delta
	if _flip_cooldown <= 0:
		var should_flip: bool = false
		if is_on_wall():
			should_flip = true
		elif is_on_floor() and not _ray_front.is_colliding():
			should_flip = true

		if should_flip:
			direction *= -1
			animated_sprite.flip_h = direction < 0
			_flip_cooldown = FLIP_COOLDOWN

func take_damage(_amount: int = 1):
	set_physics_process(false)
	damage_area.set_deferred("monitoring", false)
	await get_tree().create_timer(0.15).timeout
	queue_free()

func _on_damage_area_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(1.0)
