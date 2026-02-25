extends CharacterBody2D
@export var sprite_2d: Sprite2D
@export var timer: Timer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var gravity = 1000.0
@export var walk_speed = 200
@export var jump_speed = -10
var double_jump_enabled
var dash_enabled_right
var dash_enabled_left
var is_facing_right
var is_crouching
var is_jumping

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	double_jump_enabled = false
	dash_enabled_right = false
	dash_enabled_left = false
	is_facing_right = true
	is_crouching = false
	is_jumping = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	velocity.y += delta * gravity
	
	# Flip sprite
	if is_facing_right and velocity.x < 0:
		sprite_2d.scale.x *= -1
		is_facing_right = false
	elif is_facing_right == false and velocity.x > 0:
		sprite_2d.scale.x *= -1
		is_facing_right = true
	
	if is_on_floor():
		if velocity.x == 0:
			animation_player.play("idle")
		double_jump_enabled=false
		is_jumping = false
	
	# Crouch
	if Input.is_action_pressed("ui_down") and is_on_floor():
		animation_player.play("crouch")
		walk_speed = 100
		is_crouching = true
	if Input.is_action_just_released("ui_down"):
		walk_speed = 200
		is_crouching = false
	
	# Jump & Double Jump
	if is_on_floor() and Input.is_action_just_pressed("ui_up"):
		double_jump_enabled = true
		velocity.y = jump_speed
	elif double_jump_enabled == true and Input.is_action_just_pressed("ui_up"):
		velocity.y = jump_speed
		double_jump_enabled = false
	if !is_on_floor():
		animation_player.play("jump")
		is_jumping = true
	
	# Movement
	if Input.is_action_pressed("ui_left"):
		velocity.x = -walk_speed
	elif Input.is_action_pressed("ui_right"):
		velocity.x = walk_speed
	else:
		velocity.x = 0
	# Walk Animation
	if is_crouching == false and velocity.x != 0 and is_jumping==false:
		animation_player.play("walk")
	
	# Dash
	if Input.is_action_just_pressed("ui_right") and dash_enabled_right == false:
		timer.start(0.2)
		dash_enabled_right = true
	elif Input.is_action_just_pressed("ui_right") and dash_enabled_right:
		velocity.x = walk_speed * 25	
	if Input.is_action_just_pressed("ui_left") and dash_enabled_left == false:
		timer.start(0.2)
		dash_enabled_left = true
	elif Input.is_action_just_pressed("ui_left") and dash_enabled_left:
		velocity.x = -walk_speed * 25
	
	move_and_slide()

# Dash timeout
func _on_timer_timeout() -> void:
	dash_enabled_right = false
	dash_enabled_left = false
