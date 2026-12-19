class_name FallingNote
extends Node2D
## Une note-planete qui descend vers la ligne de touche.

var hit_time := 0.0
var fall_time := ThemeMM.DIFFICULTES["normal"]["fall"]
var lane := 0
var label_text := ""
var has_ring := false
var hit := false
var missed := false

var _font: Font = ThemeMM.FONT_UI_BOLD


static func create(p_hit_time: float, p_lane: int, p_label: String, p_fall_time: float) -> FallingNote:
	var note := FallingNote.new()
	note.hit_time = p_hit_time
	note.lane = p_lane
	note.label_text = p_label
	note.fall_time = p_fall_time
	note.has_ring = randf() < 0.28
	return note


func setup_visuals() -> void:
	position = Vector2(ThemeMM.LANE_W * (lane + 0.5), ThemeMM.SPAWN_Y)


func song_time_now(song_time: float) -> void:
	var remaining := hit_time - song_time
	position.y = ThemeMM.HIT_Y - remaining * ((ThemeMM.HIT_Y - ThemeMM.SPAWN_Y) / fall_time)
	queue_redraw()


func pop_success() -> void:
	hit = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.7, 1.7), 0.18)
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)


func pop_miss() -> void:
	missed = true
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "modulate", Color(0.6, 0.6, 0.6, 0.0), 0.25)
	tw.chain().tween_callback(queue_free)


func _draw() -> void:
	if hit or missed:
		return
	var color: Color = ThemeMM.LANE_COLORS[lane]
	var alpha := modulate.a
	var r := ThemeMM.NOTE_RADIUS

	# Trainee au-dessus de la note (elle tombe : la trainee reste en haut)
	var trail_color := Color(color.r, color.g, color.b, 0.0)
	for i in range(1, 7):
		var k := 1.0 - i / 6.0
		trail_color.a = 0.16 * k * alpha
		draw_circle(Vector2(0, -r - i * r * 0.55), r * (0.72 - 0.09 * i), trail_color)

	# Ombre portee (epaisseur)
	draw_circle(Vector2(6.0, 11.0), r + 6.0, Color(0, 0, 0, 0.32 * alpha))

	# Anneau de planete, incline comme sur le logo Maths Monde
	if has_ring:
		draw_set_transform(Vector2.ZERO, -PI / 9.0, Vector2(1.0, 0.34))
		draw_arc(Vector2.ZERO, r * 1.5, 0.0, TAU, 48, Color(1, 1, 1, 0.5 * alpha), 7.0)
		draw_arc(Vector2.ZERO, r * 1.5, 0.0, TAU, 48, Color(color.r, color.g, color.b, 0.75 * alpha), 4.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Corps de la planete
	draw_circle(Vector2.ZERO, r, Color(color.r, color.g, color.b, alpha))

	# Moitie avant de l'anneau, devant la planete
	if has_ring:
		draw_set_transform(Vector2.ZERO, -PI / 9.0, Vector2(1.0, 0.34))
		draw_arc(Vector2.ZERO, r * 1.5, 0.0, PI, 48, Color(1, 1, 1, 0.55 * alpha), 7.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Reflet (lumiere en haut a gauche)
	draw_circle(Vector2(-r * 0.3, -r * 0.34), r * 0.42, Color(1, 1, 1, 0.3 * alpha))
	# Liseré lumineux
	draw_arc(Vector2.ZERO, r - 3.0, 0.0, TAU, 40, Color(1, 1, 1, 0.5 * alpha), 3.0)
	# Bord inferieur sombre (volume)
	draw_arc(Vector2(0, 2.0), r - 8.0, PI * 0.15, PI * 0.85, 24, Color(0, 0, 0, 0.18 * alpha), 8.0)

	# Chiffre (ombre puis texte)
	if label_text != "":
		var font_size := 52 if label_text.length() <= 2 else 40
		var width := ThemeMM.LANE_W
		var pos := Vector2(-width / 2.0, 18.0)
		draw_string(_font, pos + Vector2(2.0, 3.0), label_text, HORIZONTAL_ALIGNMENT_CENTER,
				width, font_size, Color(0, 0, 0, 0.45 * alpha))
		draw_string(_font, pos, label_text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size,
				Color(1, 1, 1, alpha))
