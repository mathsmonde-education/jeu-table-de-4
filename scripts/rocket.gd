class_name Rocket
extends Node2D
## Fusée dessinee : decollage (victoire) ou chute (defaite).

var _flame := 1.0
var _launched := false
var _falling := false
var _t := 0.0


func launch() -> void:
	_launched = true
	var tw := create_tween()
	tw.tween_method(_shake, 0.0, 1.0, 0.7)
	tw.tween_property(self, "position:y", position.y - 1600.0, 1.4) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "rotation", randf_range(-0.12, 0.12), 1.4)


func fall() -> void:
	_falling = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y + 1700.0, 1.6) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "rotation", randf_range(0.5, 0.9), 1.6) \
			.set_trans(Tween.TRANS_SINE)


func _shake(k: float) -> void:
	position.x = position.x + sin(k * 60.0) * (2.0 * (1.0 - k))


func _process(delta: float) -> void:
	_t += delta
	if _launched or _falling:
		_flame = 0.7 + 0.3 * sin(_t * 40.0) + 0.15 * sin(_t * 97.0)
	else:
		_flame = 0.25 + 0.2 * sin(_t * 6.0)
	queue_redraw()


func _draw() -> void:
	var body := Color(0.93, 0.95, 1.0)
	var shade := Color(0.62, 0.66, 0.82)

	# Ombre de la fusee
	draw_set_transform(Vector2(5, 8), 0.0, Vector2.ONE)
	_draw_rocket_shape(Color(0, 0, 0, 0.28), Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Flamme (derriere le corps)
	if not _falling:
		var flame_len := (46.0 + 18.0 * _flame) if _launched else (14.0 + 6.0 * _flame)
		var fw := 13.0 + 3.0 * _flame
		var outer := PackedVector2Array([
			Vector2(-fw, 30), Vector2(fw, 30), Vector2(0, 30 + flame_len),
		])
		draw_colored_polygon(outer, ThemeMM.ORANGE)
		var inner := PackedVector2Array([
			Vector2(-fw * 0.5, 30), Vector2(fw * 0.5, 30), Vector2(0, 30 + flame_len * 0.6),
		])
		draw_colored_polygon(inner, ThemeMM.ORANGE_CLAIR)

	_draw_rocket_shape(body, shade)


func _draw_rocket_shape(body: Color, shade: Color) -> void:
	# Ailerons
	var fin_l := PackedVector2Array([
		Vector2(-16, 6), Vector2(-32, 38), Vector2(-16, 32),
	])
	var fin_r := PackedVector2Array([
		Vector2(16, 6), Vector2(32, 38), Vector2(16, 32),
	])
	draw_colored_polygon(fin_l, ThemeMM.ROSE)
	draw_colored_polygon(fin_r, ThemeMM.ROSE)

	# Corps : nez + fuseau
	var hull := PackedVector2Array([
		Vector2(0, -52), Vector2(13, -18), Vector2(15, 26), Vector2(-15, 26), Vector2(-13, -18),
	])
	draw_colored_polygon(hull, body)
	# ombre laterale
	var side := PackedVector2Array([
		Vector2(0, -52), Vector2(13, -18), Vector2(15, 26), Vector2(0, 26),
	])
	draw_colored_polygon(side, shade)

	# bande et hublot
	draw_rect(Rect2(-15, 14, 30, 8), ThemeMM.VIOLET)
	draw_circle(Vector2(0, -8), 8.0, ThemeMM.CYAN)
	draw_circle(Vector2(0, -8), 8.0, Color(0, 0, 0, 0.0))
	draw_arc(Vector2(0, -8), 8.0, 0.0, TAU, 24, Color(0.1, 0.1, 0.25, 0.8), 2.5)
	draw_circle(Vector2(-3, -11), 2.5, Color(1, 1, 1, 0.8))

	# reflet du nez
	var nose := PackedVector2Array([
		Vector2(-4, -46), Vector2(-9, -26), Vector2(-2, -26),
	])
	draw_colored_polygon(nose, Color(1, 1, 1, 0.55))
