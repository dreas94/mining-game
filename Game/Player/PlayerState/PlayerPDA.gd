class_name PlayerPDA
extends PushDownAutomataStateMachine

func _init(player: iPlayer) -> void:
	owner = player


func physics_update(delta: float) -> void:
	_physics_update(delta)


func get_owner() -> iPlayer:
	if not owner is iPlayer:
		return null
	return owner as iPlayer
