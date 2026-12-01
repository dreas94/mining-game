class_name MiningPDASwingState
extends MiningPDAState
var _tween: Tween
var _local_position: Vector2
var _tween_time: float = 0.5
var _original_color: Color = Color(1.0, 1.0, 1.0)
var _final_color: Color = Color(0.635, 0.161, 0.0)

func _init(local_position: Vector2) -> void:
	_local_position = local_position


func on_state_pushed() -> void:
	_tween_time /= Mines.player.mining_speed
	_start_tween()


func on_state_popped() -> void:
	_stop_tween()


func on_state_deactivated() -> void:
	_stop_tween()


func _stop_tween() -> void:
	if _tween == null:
		return
	if not _tween.is_running():
		return
	
	_tween.stop()
	_tween = null


func on_state_reactivated() -> void:
	get_pda().pop_state_from_stack()


func _start_tween() -> void:
	if _tween != null and _tween.is_running():
		_tween.stop()
		_tween = null
	
	_tween = get_pda().get_owner().create_tween()
	_tween.set_ease(Tween.EASE_IN_OUT)
	_tween.set_trans(Tween.TRANS_LINEAR)
	_tween.set_parallel()
	_tween.tween_property(get_pda().get_owner().body.arms.arm_right, "rotation_degrees", -120, _tween_time * 0.5).from(-25.0)
	_tween.tween_property(get_pda().get_owner().body.arms.arm_right, "rotation_degrees", -25, _tween_time * 0.5).from(-120.0).set_delay(_tween_time * 0.5)
	_tween.tween_property(get_pda().get_owner().body.arms.arm_right,"modulate", _final_color, _tween_time).from(_original_color)
	_tween.tween_callback(_attempt_to_mine_by_rid.bind(_local_position)).set_delay(_tween_time * 0.5)
	_tween.tween_callback(get_pda().push_state_to_stack.bind(MiningPDARecoveryState.new())).set_delay(_tween_time)


func _attempt_to_mine_by_rid(local_position_to_mine: Vector2) -> void:
	Health.sub_health(randf_range(1.0, 5.0))
	var damage: float = Mines.player.mining_power
	Mines.player.mine_attempt_by_local_position.emit(damage, local_position_to_mine)
	
