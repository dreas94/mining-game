class_name MiningPDAReadyState
extends MiningPDAState
var move_toward_scale: float = 200.0

func on_state_pushed() -> void:
	move_toward_scale *= Mines.player.mining_speed


func physics_process(delta: float) -> void:
	get_pda().get_owner().body.arms.arm_right.rotation_degrees = move_toward(get_pda().get_owner().body.arms.arm_right.rotation_degrees, -25.0, 100.0 * delta)
	handle_ray_cast_collision()
	_handle_input(delta)


func _handle_input(_delta: float) -> void:
	if Input.is_action_pressed("mouse_left"):
		return
	
	pop_state_from_stack()


func handle_ray_cast_collision() -> void:
	if not get_pda().get_owner().ray_2d.is_colliding():
		return
	
	get_pda().push_state_to_stack(MiningPDASwingState.new(get_pda().get_owner().ray_2d.get_collision_point() - get_pda().get_owner().ray_2d.get_collision_normal()))
