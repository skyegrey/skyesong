class_name PlayerCharacter extends CharacterBody2D

# Children References
@onready var dash_state_timer = $DashStateTimer
@onready var dash_cooldown_timer = $DashCooldownTimer
@onready var animated_sprite_2d = $AnimatedSprite2D

# Properties
@export var max_horizontal_movespeed = 400
@export var movement_speed = 3500
@export var jump_velocity = 675
@export var gravity_velocity = 1000
@export var fastfall_velocity = 100

# Enums
enum State {
	IDLE,
	JUMPING,
	FALLING,
	DASHING
}

# State
@onready var dash_available: bool = true
@onready var state: State = State.IDLE

func _ready():
	_connect_timer_signals()

func _connect_timer_signals():
	dash_state_timer.timeout.connect(_set_state.bind(State.IDLE))
	dash_cooldown_timer.timeout.connect(_refresh_dash)

func _set_state(new_state: State):
	state = new_state

func _refresh_dash():
	dash_available = true

func _physics_process(delta):
	_apply_input_veloctiy(delta)

func _apply_input_veloctiy(delta):
	var result_velocity = get_velocity()
	var movement_direction = Input.get_axis("ui_left", "ui_right")
	
	result_velocity = _handle_horizontal_movement(
		delta, 
		movement_direction, 
		result_velocity
	)
	
	if Input.is_action_just_pressed("ui_dash"):
		if dash_available:
			result_velocity.x += _apply_dash(1 if result_velocity.x >= 0 else -1) * delta
			_set_dash_cooldown()
	
	if Input.is_action_just_pressed("ui_jump"):
		result_velocity.y = Vector2.UP.y * jump_velocity
	
	#if Input.is_action_pressed("ui_down"):
		#result_velocity.y += fastfall_velocity
	
	if not is_on_floor():
		result_velocity.y += gravity_velocity * delta
	
	if not state == State.DASHING:
		result_velocity = result_velocity.clamp(
			Vector2(-max_horizontal_movespeed, -INF),
			Vector2(max_horizontal_movespeed, INF)
		)
	_check_sprite_orientation(result_velocity)
	set_velocity(result_velocity)
	move_and_slide()

func _handle_horizontal_movement(delta, movement_direction, result_velocity):
	if movement_direction:
		if result_velocity.x >= 0:
			if movement_direction <= 0:
				result_velocity.x = -10000 * delta
		else:
			if movement_direction >= 0:
				result_velocity.x = 10000 * delta
	
		if result_velocity.x > max_horizontal_movespeed or result_velocity.x < -max_horizontal_movespeed:
			return result_velocity
	
		result_velocity.x += Vector2.RIGHT.x * movement_direction *\
		 delta * movement_speed
	else:
		if result_velocity.x != 0 and is_on_floor():
			result_velocity.x *= .9
			if abs(result_velocity.x) <= 5:
				result_velocity.x = 0
	return result_velocity
	
func _apply_dash(movement_direction):
	dash_available = false
	state = State.DASHING
	dash_state_timer.start()
	return movement_direction * 100000
	
func _set_dash_cooldown():
	dash_cooldown_timer.start()

func _check_sprite_orientation(velocity: Vector2):
	animated_sprite_2d.flip_h = velocity.x < 0
