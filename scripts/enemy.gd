extends CharacterBody2D

const SPEED = 50.0
const ATTACK_RANGE = 25.0
var HP = 10
var damage = 2
var attack_cooldown = 1.0
var can_attack = true

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var healthBar: ProgressBar = $Control/ProgressBar
@onready var health_pak_scene = preload('res://scenes/healthPak.tscn')
@onready var me: CharacterBody2D = $'.'
var player: Node2D = null

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	me.add_to_group("enemy")
	if healthBar:
		healthBar.visible = true
		healthBar.min_value = 0
		healthBar.max_value = 10
		healthBar.value = HP

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return

	var distance = global_position.distance_to(player.global_position)

	if distance > ATTACK_RANGE:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * SPEED
		_update_walk_animation(direction)
	else:
		velocity = Vector2.ZERO
		animation.play("idle")
		if can_attack:
			_attack_player()

	move_and_slide()

func _update_walk_animation(direction: Vector2) -> void:
	if abs(direction.x) > abs(direction.y):
		if direction.x < 0:
			animation.play("runleft")
		else:
			animation.play("runright")
	else:
		if direction.y < 0:
			animation.play("runup")
		else:
			animation.play("rundown")

func _attack_player() -> void:
	can_attack = false
	if is_instance_valid(player) and player.has_method("take_damage"):
		player.take_damage(damage)
	if not is_inside_tree():
		return
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true
	
func take_damage(damage_int: int) -> void:
	HP -= damage_int
	healthBar.value = HP
	Autobus.trigger_group_bounce_back(player.global_position, 400.0)
	if HP <= 0:
		Autobus._enemy_defeated.emit(10)
		die()
		queue_free()
		
func die() -> void:
	call_deferred("_do_death")

func _do_death() -> void:
	Autobus.enemiesDefeated = Autobus.XP / 10
	var roll = randi() % 100
	if roll < 10:
		spawn_health_pack()
	
	queue_free()

func spawn_health_pack() -> void:
	var pack = health_pak_scene.instantiate()
	pack.global_position = global_position
	get_tree().current_scene.add_child(pack)

func bounce_away_from(target_position: Vector2, force: float = 350.0) -> void:
	var push_dir = global_position.direction_to(target_position)
	velocity = -push_dir * force
	pass

func slide_to_random_spot() -> void:
	var random_x = randf_range(-816, 816)
	var random_y = randf_range(-304, 304)
	var target_pos = Vector2(random_x, random_y)
	
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target_pos, 0.4)
