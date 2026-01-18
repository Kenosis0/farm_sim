extends CharacterBody2D
class_name Player

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@export var max_speed: float = 100
@export var walk_speed: float = 50
@export var acceleration: int = 5
@export var friction: int = 8

var input_dir: Vector2
var cardinal_code: String = "_SE"
var anim_speed: float = 0.0
var is_sprinting: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_pressed("sprint"):
		is_sprinting = true
	else:
		is_sprinting = false


func _process(delta: float) -> void:
	update_animation()


func _physics_process(delta: float) -> void:
	update_movement(delta)


func update_movement(delta) -> void:
	var speed: float = max_speed if is_sprinting else walk_speed
	input_dir = Input.get_vector("a", "d", "w", "s")
	
	# Convert input to isometric world direction
	var iso_dir := Vector2(
		input_dir.x - input_dir.y,
		(input_dir.x + input_dir.y) * 0.5
	)

	var direction = iso_dir.normalized() if iso_dir != Vector2.ZERO else Vector2.ZERO

	var lerp_weight = delta * (acceleration if direction != Vector2.ZERO else friction)

	velocity = velocity.lerp(direction * speed, lerp_weight)
	
	if input_dir:
		anim_speed = (velocity / speed).distance_to(Vector2.ZERO) + 0.5 * 2
	else:
		anim_speed = 0.75
	
	move_and_slide()



func update_animation() -> void:
	var cardinal_direction: String = get_cardinal_directions(input_dir)
	var state: String = "idle"
	
	if input_dir:
		if is_sprinting:
			state = "run"
		else:
			state = "walk"
	else:
		state = "idle"
	
	match cardinal_direction:
		"right":
			cardinal_code = "_E"
		"down_right":
			cardinal_code = "_SE"
		"down":
			cardinal_code = "_S"
		"down_left":
			cardinal_code = "_SW"
		"left":
			cardinal_code = "_W"
		"up_left":
			cardinal_code = "_NW"
		"up":
			cardinal_code = "_N"
		"up_right":
			cardinal_code = "_NE"
	
	var anim_name: String = state + cardinal_code
	
	anim.play(anim_name, anim_speed)


func get_cardinal_directions(vec: Vector2) -> String:
	if vec == Vector2.ZERO:
		return "none"

	var angle := rad_to_deg(vec.angle())
	# Normalize angle to 0–360
	angle = fposmod(angle + 360.0, 360.0)

	# 8 directions, each 45 degrees
	if angle >= 337.5 or angle < 22.5:
		return "right"
	elif angle < 67.5:
		return "down_right"
	elif angle < 112.5:
		return "down"
	elif angle < 157.5:
		return "down_left"
	elif angle < 202.5:
		return "left"
	elif angle < 247.5:
		return "up_left"
	elif angle < 292.5:
		return "up"
	else:
		return "up_right"
