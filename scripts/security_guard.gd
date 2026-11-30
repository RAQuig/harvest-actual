extends CharacterBody2D

@onready var charBody2D: CharacterBody2D = $"."
@onready var animatedSprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var rootNode: Node2D = $".."
@onready var collisionBox: CollisionShape2D = $CollisionShape2D
var isBatonDrawed: bool = false
var runAnim: String = "run"
var target = null
const JUMP_VELOCITY: float = 400.0
@export var SPEED: float = 225.0
var distance = null
var moving: int = 0
var directionAnim
@onready var SignalBus = $"/root/SignalBroadcaster"
var damage = 2
var hasPlayerBeenDestroyed: bool = false
var HP = 15

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target = get_tree().get_first_node_in_group("player")
	Autobus._enemy_damaged.connect(_on_damaged)
	
func attack():
	if isBatonDrawed == false:
		animatedSprite.play("draw_baton")
		isBatonDrawed = true
		runAnim = "run_baton"
	
	animatedSprite.play("attack")
	SignalBus.damaged.emit(damage)
	return

func _on_damaged(damage: int):
	HP = HP - damage
	animatedSprite.play("damage")
	if HP == 0:
		charBody2D.queue_free()
	pass
	
func _physics_process(_delta: float) -> void:
	if is_instance_valid(target):
		distance = global_position.distance_to(target.global_position)
		directionAnim = global_position.direction_to(target.global_position)
	elif hasPlayerBeenDestroyed == false:
		push_warning("Player Destroyed.")
		hasPlayerBeenDestroyed = true
	else:
		push_error("Quitting.")
		get_tree().quit()
		
	if distance > 20:
		velocity = global_position.direction_to(target.global_position) * SPEED
		moving = 1
	else:
		velocity = Vector2.ZERO
		moving = 0
		attack()
		
	
	if moving > 0:
		if runAnim == "run":
			animatedSprite.play("run")
		elif runAnim == "run_baton":
			animatedSprite.play("run_baton")
		else:
			push_error("A value was found in runAnim which is not one of the following: run, run_baton. The value is ", runAnim)
	elif moving == 0:
		animatedSprite.play("idle")
	
	if directionAnim.x > 0:
		animatedSprite.flip_h = false
	elif directionAnim.x < 0:
		animatedSprite.flip_h = true
	move_and_slide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var damage = randi_range(1, 5)
	pass
