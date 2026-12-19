class_name SpaceBackground
extends Node2D
## Fond spatial : 3 couches en parallaxe qui defilent vers le haut.

const SPEEDS := [14.0, 34.0, 68.0]

var _offsets := [0.0, 0.0, 0.0]
var _layers: Array = []


func _ready() -> void:
	var paths := [
		"res://assets/background/layer_far.png",
		"res://assets/background/layer_mid.png",
		"res://assets/background/layer_near.png",
	]
	for i in range(3):
		var sprite := Sprite2D.new()
		sprite.texture = load(paths[i])
		sprite.centered = false
		sprite.region_enabled = true
		sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		sprite.region_rect = Rect2(0, 0, ThemeMM.VIEW_W, ThemeMM.VIEW_H)
		sprite.z_index = -10 + i
		add_child(sprite)
		_layers.append(sprite)


func _process(delta: float) -> void:
	for i in range(3):
		_offsets[i] = fmod(_offsets[i] + SPEEDS[i] * delta, 1280.0)
		var sprite: Sprite2D = _layers[i]
		sprite.region_rect = Rect2(0, _offsets[i], ThemeMM.VIEW_W, ThemeMM.VIEW_H)
