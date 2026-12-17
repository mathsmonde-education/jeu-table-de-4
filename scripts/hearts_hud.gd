class_name HeartsHud
extends Control
## Affiche les vies sous forme de coeurs.

var lives := ThemeMM.MAX_LIVES:
	set(value):
		lives = value
		queue_redraw()


func _draw() -> void:
	var heart_size := 34.0
	var gap := 12.0
	for i in range(ThemeMM.MAX_LIVES):
		var center := Vector2(heart_size / 2.0 + i * (heart_size + gap), heart_size / 2.0)
		var color := ThemeMM.ROUGE_VIE if i < lives else Color(0.35, 0.3, 0.4, 0.5)
		_draw_heart(center, heart_size * 0.5, color)


func _draw_heart(center: Vector2, r: float, color: Color) -> void:
	var lobe := r * 0.55
	var up := center.y - lobe * 0.6
	draw_circle(Vector2(center.x - lobe, up), lobe, color)
	draw_circle(Vector2(center.x + lobe, up), lobe, color)
	var points := PackedVector2Array([
		Vector2(center.x - r * 0.95, up + lobe * 0.35),
		Vector2(center.x + r * 0.95, up + lobe * 0.35),
		Vector2(center.x, center.y + r * 1.05),
	])
	draw_colored_polygon(points, color)
