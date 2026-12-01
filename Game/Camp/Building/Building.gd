@tool
class_name iBuilding
extends Node2D
signal toggle_building

@export var info: String
@export var sprite_texture: Texture2D:
	set(new_texture):
		_sprite_texture = new_texture
	get:
		return _sprite_texture
@export var polygon: PackedVector2Array = []:
	set(value):
		polygon = value.duplicate()
		if _collision_polygon == null:
			return
		_collision_polygon.polygon = polygon
@export var area_2d: Area2D
@export var _collision_polygon: CollisionPolygon2D
@export var _sprite: Sprite2D

var player_in_area: bool = false


var _sprite_texture: Texture2D:
	set(new_texture):
		_sprite_texture = new_texture
		_sprite.texture = new_texture

func _ready() -> void:
	area_2d.body_entered.connect(_on_body_entered_area_2d)
	area_2d.body_exited.connect(_on_body_exited_area_2d)
	_sprite.texture = sprite_texture


func _input(event: InputEvent) -> void:
	if not player_in_area:
		return
	if not event.is_action_pressed("interact"):
		return
	
	toggle_building.emit()
	


func _on_body_entered_area_2d(body: Node2D) -> void:
	if not body is iPlayer:
		return
	
	body.interaction_label.visible = true
	player_in_area = true


func _on_body_exited_area_2d(body: Node2D) -> void:
	if not body is iPlayer:
		return
	
	body.interaction_label.visible = false
	player_in_area = false
