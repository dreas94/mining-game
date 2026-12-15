class_name PlayerPDAJumpState
extends PlayerPDAState

var _head_position_y: float
var _right_arm_rotation: float
var _left_arm_rotation: float


func on_state_pushed() -> void:
	pda.owner.velocity.y = pda.owner.jump_height
	App.sfx.play(DefaultSoundEffects.JUMP)
	
	_head_position_y = get_pda().get_owner().body.head.torso_connection.y
	_right_arm_rotation = get_pda().get_owner().body.arms.arm_right.rotation_degrees
	_left_arm_rotation = get_pda().get_owner().body.arms.arm_left.rotation_degrees
	
	var tween: Tween = get_pda().get_owner().create_tween()
	tween.set_parallel()
	tween.tween_property(get_pda().get_owner().body.head, "torso_connection:y", _head_position_y - 1.0, 0.25)
	tween.tween_property(get_pda().get_owner().body.arms.arm_right, "rotation_degrees", _right_arm_rotation - 180, 0.25)
	tween.tween_property(get_pda().get_owner().body.arms.arm_left, "rotation_degrees", _left_arm_rotation + 180, 0.25)
	tween.tween_property(get_pda().get_owner().body.head, "torso_connection:y", _head_position_y, 0.25).set_delay(0.75)
	tween.tween_property(get_pda().get_owner().body.arms.arm_right, "rotation_degrees", _right_arm_rotation, 0.25).set_delay(0.75)
	tween.tween_property(get_pda().get_owner().body.arms.arm_left, "rotation_degrees", _left_arm_rotation, 0.25).set_delay(0.75)


func physics_process(delta: float) -> void:
	if Game.state.active_state is GameStateMines:
		Health.sub_health(1.0 * delta)
	
	if pda.owner.is_on_floor():
		pop_state_from_stack()
	
	var move_direction: float = pda.owner.move_direction
	var velocity_x: float = pda.owner.velocity.x
	var acceleration: float = pda.owner.acceleration
	var speed: float = pda.owner.speed
	
	if Input.is_action_pressed("run"):
		pda.owner.velocity.x = move_toward(velocity_x, 2.0 * speed * move_direction, 2.0 * acceleration * delta)
	else:
		pda.owner.velocity.x = move_toward(velocity_x, speed * move_direction, acceleration * delta)
	
	super(delta)
