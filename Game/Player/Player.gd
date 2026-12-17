class_name iPlayer
extends CharacterBody2D
@warning_ignore("unused_signal")
signal mine_attempt_by_local_position(damage: int, local_position: Vector2)

@export var interaction_label: Label
@export var animation_player: AnimationPlayer
@export var wisp_sprite: Sprite2D
@export var character_sprite: Node2D
@export var camera: Camera2D
@export var ray_2d: RayCast2D
@export var light: AnimatedPointLight2D
@export var speed: float = 50.0
@export var acceleration: float = 400.0
@export var deacceleration: float = acceleration
@export var gravity: float = 400.0
@export var fall_gravity: float = 600.0
@export var body: iBody

var _mining_pda: MiningPDA = MiningPDA.new(self)
var _pda: PlayerPDA = PlayerPDA.new(self)
var active: BoolAttribute = BoolAttribute.new(true)
var last_tile_grid_pos_ray_casted: Vector2i = Vector2i.MAX
var previous_move_direction: float = 0.0
var move_direction: float = 1.0
var _wisp_tween: Tween
var _wisp_destination: Vector2

## Stats
var mining_power: float:
	get():
		var mining_power_addition: float = 0.0
		var mining_power_mult: float = 0.0
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			mining_power_addition += template.mining_power
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			mining_power_mult += template.mining_power_mult
		return (25.0 + mining_power_addition) * (1.0 + mining_power_mult)
var mining_speed: float:
	get():
		var mining_speed_addition: float = 0.0
		var mining_speed_mult: float = 0.0
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			mining_speed_addition += template.mining_speed
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			mining_speed_mult += template.mining_speed_mult
		return (1.0 + mining_speed_addition) * (1.0 + mining_speed_mult)
var durability: float:
	get():
		var durability_addition: float = 0.0
		var durability_mult: float = 0.0
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			durability_addition += template.durability
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			durability_mult += template.durability_mult
		return durability_addition * (1.0 + durability_mult)
var jump_height: float:
	get():
		var jump_height_addition: float = 0.0
		var jump_height_mult: float = 0.0
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			jump_height_addition += template.jump_height
		for upgrade_id: String in UpgradeCollection.get_upgrades():
			var template: UpgradeTemplate = Content.get_upgrade_template(upgrade_id)
			jump_height_mult += template.jump_height_mult
		return -(200.0 + jump_height_addition) * (1.0 + jump_height_mult)


func _ready() -> void:
	interaction_label.visible = false
	_mining_pda.push_state_to_stack(MiningPDAIdleState.new())
	_pda.push_state_to_stack(PlayerPDAIdleState.new())
	light.base_scale = remap(Health.current, 0.0, Health.INITIAL, 0.0, 0.4)
	light.scale_range = remap(Health.current, 0.0, Health.INITIAL, 0.0, 0.1)
	
	Health.current_changed.connect(_on_current_health_changed)
	active.changed.connect(_on_active_changed)
	
	_wisp_new_destination()


func _physics_process(delta: float) -> void:
	if active.value == false:
		return
	
	if previous_move_direction != move_direction:
		previous_move_direction = move_direction
	
	move_direction = int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	_handle_ray_cast()
	_mining_pda.physics_update(delta)
	_pda.physics_update(delta)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var global_mouse_pos: Vector2 = get_global_mouse_position()
		var local_mouse_pos: Vector2 = to_local(global_mouse_pos)
		var normalized_local_mouse_pos: Vector2 = local_mouse_pos.normalized()
		var direction: Vector2 = Vector2.ZERO
		var shortest_distance: float = INF
		for vec: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT]:
			var distance: float = vec.distance_to(normalized_local_mouse_pos)
			if shortest_distance < distance:
				continue
			direction = vec
			shortest_distance = distance
		
		ray_2d.target_position = direction * 16.0


func _on_current_health_changed(_previous: float, current: float) -> void:
	light.base_scale = remap(current, 0.0, Health.INITIAL, 0.0, 0.4)
	light.scale_range = remap(Health.current, 0.0, Health.INITIAL, 0.0, 0.2)


func _on_active_changed(current: bool, _previous: bool) -> void:
	if current == true:
		_pda.push_state_to_stack(PlayerPDAIdleState.new())
		_mining_pda.push_state_to_stack(MiningPDAIdleState.new())
		return
	_pda.clear_stack()
	_mining_pda.clear_stack()


func _handle_ray_cast() -> void:
	if Game.state.active_state is GameStateCamp:
		return
	
	## FIX THIS FUTURE ANDREAS
	if _mining_pda.state_stack[-1] is MiningPDASwingState:
		return
	
	var previous_tile: Tile = Mines.tile_handler.get_tile_in_grid_position(last_tile_grid_pos_ray_casted)
	if not ray_2d.is_colliding():
		if previous_tile == null:
			return
		previous_tile.tile_attributes.is_moused.value = false
		last_tile_grid_pos_ray_casted =  Vector2i.MAX
		return
	
	var tile: Tile = Mines.tile_handler.get_tile_based_on_local_position(ray_2d.get_collision_point() - ray_2d.get_collision_normal())
	
	if tile == null:
		return
	
	if previous_tile == tile:
		return
	
	tile.tile_attributes.is_moused.value = true
	last_tile_grid_pos_ray_casted =  Mines.tile_handler.get_grid_position_of_tile(tile)
	
	if previous_tile == null:
		return
		
	previous_tile.tile_attributes.is_moused.value = false
	last_tile_grid_pos_ray_casted = Mines.tile_handler.get_grid_position_of_tile(tile)


func _wisp_new_destination() -> void:
	_wisp_destination.x = randf_range(-5, 5)
	_wisp_destination.y = randf_range(-7.5, 3.5)
	
	if _wisp_tween != null and _wisp_tween.is_running():
		_wisp_tween.kill()
		_wisp_tween = null
	
	_wisp_tween = create_tween()
	_wisp_tween.set_ease(Tween.EASE_IN_OUT)
	_wisp_tween.set_trans(Tween.TRANS_CUBIC)
	_wisp_tween.tween_property(wisp_sprite, "position", _wisp_destination, 2.0)
	_wisp_tween.tween_callback(_wisp_new_destination)
