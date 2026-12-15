class_name PlayerPDAWalkState
extends PlayerPDAState
var tween: Tween

func on_state_pushed() -> void:
	_start_walk_animation()


func on_state_reactivated() -> void:
	_start_walk_animation()


func on_state_deactivated() -> void:
	_stop_walk_animation()


func pop_state_from_stack() -> void:
	_stop_walk_animation()
	super()


func physics_process(delta: float) -> void:
	var move_direction: float = pda.owner.move_direction
	if move_direction > 0.0:
		pda.owner.body.scale.x = 1.0
	elif move_direction < 0.0:
		pda.owner.body.scale.x = -1.0
	
	
	if Game.state.active_state is GameStateMines:
		Health.sub_health(1.0 * delta)
	
	if Input.is_action_pressed("jump") and pda.owner.is_on_floor():
		pda.push_state_to_stack(PlayerPDAJumpState.new())
	
	if move_direction == 0:
		pop_state_from_stack()
	
	var velocity_x: float = pda.owner.velocity.x
	var acceleration: float = pda.owner.acceleration
	var speed: float = pda.owner.speed
	
	if Input.is_action_pressed("run"):
		pda.owner.velocity.x = move_toward(velocity_x, 2.0 * speed * move_direction, 2.0 * acceleration * delta)
	else:
		pda.owner.velocity.x = move_toward(velocity_x, speed * move_direction, acceleration * delta)
	
	super(delta)


func _start_walk_animation() -> void:
	tween = get_pda().get_owner().create_tween()
	tween.set_speed_scale(2.0)
	tween.set_parallel()
	tween.set_loops()
	tween.tween_property(get_pda().get_owner().body, "position:y", -2.0, 0.5).from(0.0)
	tween.tween_property(get_pda().get_owner().body,"rotation_degrees", 15, 1.0).from(-15)
	tween.tween_property(get_pda().get_owner().body, "position:y", 0.0, 0.5).set_delay(0.5)
	tween.tween_callback(_play_footstep).set_delay(0.5)
	tween.tween_property(get_pda().get_owner().body, "position:y", -2.0, 0.5).set_delay(1.0).from(0.0)
	tween.tween_property(get_pda().get_owner().body,"rotation_degrees", -15, 0.5).set_delay(1.0).from(15)
	tween.tween_property(get_pda().get_owner().body, "position:y", 0.0, 0.5).set_delay(1.5)
	tween.tween_callback(_play_footstep).set_delay(1.5)


func _stop_walk_animation() -> void:
	if tween == null:
		return
	if not tween.is_running():
		return
	
	var percentage: float = get_pda().get_owner().body.rotation_degrees * (1.0 / 15.0)
	tween.kill()
	tween = get_pda().get_owner().create_tween()
	tween.set_speed_scale(4.0)
	tween.set_parallel()
	tween.tween_property(get_pda().get_owner().body,"rotation_degrees", 0, 1.0 * percentage)
	tween.tween_property(get_pda().get_owner().body, "position:y", 0.0, 0.5 * percentage)


func _play_footstep() -> void:
	if pda.owner.is_on_floor():
		App.sfx.play(DefaultSoundEffects.GRAVEL)
