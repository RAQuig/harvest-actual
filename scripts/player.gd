extends CharacterBody2D

const SPEED = 100.0
var HP = 25
var damage = 5

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitboxes: Node2D = $Hitboxes 
@onready var healthBar: ProgressBar = $Control/ProgressBar
@onready var overhealIndicator: Sprite2D = $Control/Sprite2D2

var lastDirectionPressed: String = "down"
var is_attacking: bool = false

func _ready() -> void:
	Autobus.player = self
	animation.animation_finished.connect(_on_animation_finished)
	_disable_all_hitboxes()
	Autobus._enemy_defeated.connect(_xp_add)
	Autobus._player_damaged.connect(take_damage)
	if healthBar:
		healthBar.visible = true
		healthBar.min_value = 0
		healthBar.max_value = 25
		healthBar.value = HP
	
	for hb in hitboxes.get_children():
		if hb is Area2D:
			hb.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(_delta: float) -> void:
	var directionX := Input.get_axis("left", "right")
	var directionY := Input.get_axis("up", "down")

	if directionX:
		velocity.x = directionX * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, 800.0 * _delta)
		
	if directionY:
		velocity.y = directionY * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, 800.0 * _delta)

	if Input.is_action_just_pressed("atk") and not is_attacking:
		_start_attack(directionX, directionY)

	if not is_attacking:
		if directionY < 0:
			animation.play("runup")
			lastDirectionPressed = "up"
		elif directionY > 0:
			animation.play("rundown")
			lastDirectionPressed = "down"
		elif directionX < 0:
			animation.play("runleft")
			lastDirectionPressed = "left"
		elif directionX > 0:
			animation.play("runright")
			lastDirectionPressed = "right"
		else:
			animation.play("idle")

	move_and_slide()

func _start_attack(dir_x: float, dir_y: float) -> void:
	is_attacking = true
	velocity = Vector2.ZERO
	
	if Autobus.XP <= 0:
		damage = 10
	elif Autobus.XP <= 5:
		damage = 15
	elif Autobus.XP <= 10:
		damage = 20
	elif Autobus.XP <= 20:
		damage = 30
	else:
		damage = 50
	
	if dir_y < 0:
		lastDirectionPressed = "up"
	elif dir_y > 0:
		lastDirectionPressed = "down"
	elif dir_x < 0:
		lastDirectionPressed = "left"
	elif dir_x > 0:
		lastDirectionPressed = "right"

	match lastDirectionPressed:
		"up":
			animation.play("atkUP")
			var hb = get_node_or_null("Hitboxes/HitboxUP")
			if hb: hb.monitoring = true
		"down":
			animation.play("atkDOWN")
			var hb = get_node_or_null("Hitboxes/HitboxDOWN")
			if hb: hb.monitoring = true
		"left":
			animation.play("atkL")
			var hb = get_node_or_null("Hitboxes/HitboxL")
			if hb: hb.monitoring = true
		"right":
			animation.play("atkR")
			var hb = get_node_or_null("Hitboxes/HitboxR")
			if hb: hb.monitoring = true

func _disable_all_hitboxes() -> void:
	var hb_container = get_node_or_null("Hitboxes")
	if hb_container:
		for hb in hb_container.get_children():
			hb.monitoring = false

func _on_animation_finished() -> void:
	if animation.animation.begins_with("atk"):
		is_attacking = false
		_disable_all_hitboxes()

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body != self and body.has_method("take_damage"):
		body.take_damage(damage)

func take_damage(damageint: int) -> void:
	HP -= damageint
	HP = clamp(HP, 0, 50)
	healthBar.value = HP
	
	if damageint > 0:
		Autobus.enemy_trigger_bounce_back(global_position, 400.0)
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy.has_method("slide_to_random_spot"):
				enemy.slide_to_random_spot()
	
	if HP <= 0:
		get_tree().change_scene_to_file("res://scenes/youdiedscene.tscn")
		return
	
	if HP > 25:
		overhealIndicator.visible = true
	else:
		overhealIndicator.visible = false

func _xp_add(amount: int = 10) -> void:
	Autobus.XP += amount

func bounce_away_from(target_position: Vector2, force: float = 350.0) -> void:
	var push_dir = global_position.direction_to(target_position)
	velocity = -push_dir * force
