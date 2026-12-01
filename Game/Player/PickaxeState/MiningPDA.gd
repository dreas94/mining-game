class_name MiningPDA
extends PushDownAutomataStateMachine

func _init(player: iPlayer) -> void:
	owner = player


func get_owner() -> iPlayer:
	if not owner is iPlayer:
		return null
	return owner as iPlayer


func physics_update(delta: float) -> void:
	_physics_update(delta)
