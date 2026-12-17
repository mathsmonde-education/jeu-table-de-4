class_name FallingNote
extends Node2D
## Une note qui descend vers la ligne de touche.

var hit_time := 0.0
var lane := 0
var label_text := ""
var hit := false
var missed := false

var _font: Font = ThemeDB.fallback_font


static func create(p_hit_time: float, p_lane: int, p_label: String) -> FallingNote:
	var note := FallingNote.new()
	note.hit_time = p_hit_time
	note.lane = p_lane
	note.label_text = p_label
	return note


func setup_visuals() -> void:
	position = Vector2(ThemeMM.LANE_W * (lane + 0.5), ThemeMM.SPAWN_Y)


func song_time_now(song_time: float) -> void:
	var remaining := hit_time - song_time
	position.y = ThemeMM.HIT_Y - remaining * ((ThemeMM.HIT_Y - ThemeMM.SPAWN_Y) / ThemeMM.FALL_TIME)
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
	var color: Color = ThemeMM.LANE_COLORS[lane]
	var alpha := modulate.a
	if hit or missed:
		return
	draw_circle(Vector2.ZERO, ThemeMM.NOTE_RADIUS + 6.0, Color(0, 0, 0, 0.35 * alpha))
	draw_circle(Vector2.ZERO, ThemeMM.NOTE_RADIUS, Color(color.r, color.g, color.b, alpha))
	draw_arc(Vector2.ZERO, ThemeMM.NOTE_RADIUS - 6.0, 0.0, TAU, 40, Color(1, 1, 1, 0.55 * alpha), 3.0)
	if label_text != "":
		var font_size := 52 if label_text.length() <= 2 else 40
		var width := ThemeMM.LANE_W
		var pos := Vector2(-width / 2.0, 18.0)
		draw_string(_font, pos, label_text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, Color(1, 1, 1, alpha))
