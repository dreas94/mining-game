class_name MiningPDAState
extends PushDownAutomataState


func get_pda() -> MiningPDA:
	if not pda is MiningPDA:
		return null
	return pda as MiningPDA
