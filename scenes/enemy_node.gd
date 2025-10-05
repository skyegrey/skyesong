class_name EnemyNode extends RigidBody2D

@onready var right_platform_detection = $RightPlatformDetection
@onready var left_platform_detection = $LeftPlatformDetection

var can_move_right: bool = true

func _ready():
	lock_rotation = true
	_connect_platform_detection_signals()

func _physics_process(delta):
	if can_move_right:
		set_axis_velocity(Vector2(75, 0))

func _connect_platform_detection_signals():
	right_platform_detection.area_entered.connect(_set_can_move_right.bind(true))
	right_platform_detection.area_exited.connect(_set_can_move_right.bind(false))

func _set_can_move_right(_can_move_right: bool):
	can_move_right = _can_move_right
