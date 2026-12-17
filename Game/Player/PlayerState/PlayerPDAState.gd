class_name PlayerPDAState
extends PushDownAutomataState

func get_pda() -> PlayerPDA:
	if not pda is PlayerPDA:
		return null
	return pda as PlayerPDA


func physics_process(delta: float) -> void:
	_update_movement(delta)
	pda.owner.move_and_slide()


func _update_movement(delta: float) -> void:
	#Gravity
	if pda.owner.is_on_floor():
		return
	
	if get_pda().get_owner().velocity.y < 0:
		pda.owner.velocity.y += pda.owner.gravity * delta
	else:
		pda.owner.velocity.y += pda.owner.gravity * delta
