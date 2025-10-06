class_name EnemyNode extends CharacterBody2D

@onready var right_platform_detection = $RightPlatformDetection
@onready var left_platform_detection = $LeftPlatformDetection
@onready var animated_sprite_2d = $AnimatedSprite2D

var movement_direction = 'right'

@export var gravity_velocity = 1000

func _ready():
	_connect_platform_detection_signals()

func _physics_process(delta):
	var movement_sign = 1 if movement_direction == 'right' else -1
	velocity.x = movement_sign * 75
	if not is_on_floor():
		velocity.y += gravity_velocity
	else:
		velocity.y = 0
	move_and_slide()

func _connect_platform_detection_signals():
	right_platform_detection.body_exited.connect(_ground_detection_body_exited.bind('right'))
	left_platform_detection.body_exited.connect(_ground_detection_body_exited.bind('left'))

func _ground_detection_body_exited(body: Node2D, direction: String):
	if movement_direction == 'right' and direction == 'right':
		change_movement_direction('left')
	elif movement_direction == 'left' and direction == 'left':
		change_movement_direction('right')

func change_movement_direction(new_movement_direction: String):
	animated_sprite_2d.flip_h = new_movement_direction == 'left'
	movement_direction = new_movement_direction
