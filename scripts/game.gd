class_name Game
extends Node2D
## Ecran de jeu : notes qui descendent, 4 rangees, vies et score.

signal exit_to_menu
signal replay_requested

var chart: Array = []
var chart_index := 0
var active_notes: Array = []
var song_time := 0.0
var playing := true

var score := 0
var combo := 0
var best_combo := 0
var perfect_count := 0
var good_count := 0
var miss_count := 0
var lives := ThemeMM.MAX_LIVES

var score_label: Label
var combo_label: Label
var banner_label: Label
var hearts: HeartsHud
var flash_rect: ColorRect
var overlay: Control
var music: AudioStreamPlayer
var receptors: Array = []

var sfx_hit: AudioStreamPlayer
var sfx_perfect: AudioStreamPlayer
var sfx_miss: AudioStreamPlayer
var _last_tap_time := -1.0
var _last_tap_lane := -1


func _ready() -> void:
	randomize()
	_build_field()
	_build_hud()
	_build_audio()
	chart = TableQuatreChart.build()
	music.play()


func _build_field() -> void:
	var bg := ColorRect.new()
	bg.color = ThemeMM.FOND
	bg.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	for lane in range(4):
		var strip := ColorRect.new()
		strip.color = ThemeMM.LANE_COLORS[lane].darkened(0.78)
		strip.position = Vector2(ThemeMM.LANE_W * lane, 0)
		strip.size = Vector2(ThemeMM.LANE_W, ThemeMM.VIEW_H)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(strip)

	for i in range(1, 4):
		var sep := ColorRect.new()
		sep.color = Color(1, 1, 1, 0.08)
		sep.position = Vector2(ThemeMM.LANE_W * i - 1.0, 0)
		sep.size = Vector2(2.0, ThemeMM.VIEW_H)
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(sep)

	var hit_line := ColorRect.new()
	hit_line.color = Color(1, 1, 1, 0.55)
	hit_line.position = Vector2(0, ThemeMM.HIT_Y - 2.0)
	hit_line.size = Vector2(ThemeMM.VIEW_W, 4.0)
	hit_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hit_line)

	for lane in range(4):
		var receptor := ReceptorCircle.new()
		receptor.lane = lane
		receptor.position = Vector2(ThemeMM.LANE_W * (lane + 0.5), ThemeMM.HIT_Y)
		add_child(receptor)
		receptors.append(receptor)

	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 0.2, 0.3, 0.0)
	flash_rect.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)


func _build_hud() -> void:
	score_label = Label.new()
	score_label.position = Vector2(24, 24)
	score_label.add_theme_font_size_override("font_size", 40)
	score_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	score_label.text = "0"
	add_child(score_label)

	hearts = HeartsHud.new()
	hearts.position = Vector2(ThemeMM.VIEW_W - 3 * 46.0 - 24.0, 28)
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hearts)

	banner_label = Label.new()
	banner_label.position = Vector2(0, 96)
	banner_label.size = Vector2(ThemeMM.VIEW_W, 70)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_font_size_override("font_size", 58)
	banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	banner_label.text = ""
	add_child(banner_label)

	combo_label = Label.new()
	combo_label.position = Vector2(0, 168)
	combo_label.size = Vector2(ThemeMM.VIEW_W, 40)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.add_theme_font_size_override("font_size", 32)
	combo_label.add_theme_color_override("font_color", ThemeMM.CYAN)
	combo_label.text = ""
	add_child(combo_label)


func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/sounds/music.wav")
	music.volume_db = -8.0
	music.finished.connect(func() -> void: music.play())
	add_child(music)

	sfx_hit = AudioStreamPlayer.new()
	sfx_hit.stream = load("res://assets/sounds/hit.wav")
	add_child(sfx_hit)

	sfx_perfect = AudioStreamPlayer.new()
	sfx_perfect.stream = load("res://assets/sounds/perfect.wav")
	add_child(sfx_perfect)

	sfx_miss = AudioStreamPlayer.new()
	sfx_miss.stream = load("res://assets/sounds/miss.wav")
	add_child(sfx_miss)


func _process(delta: float) -> void:
	if not playing:
		return
	song_time += delta

	while chart_index < chart.size() and chart[chart_index]["t"] <= song_time + ThemeMM.FALL_TIME:
		var item: Dictionary = chart[chart_index]
		if item["kind"] == "note":
			var note := FallingNote.create(item["t"], item["lane"], item["label"])
			note.setup_visuals()
			add_child(note)
			active_notes.append(note)
		else:
			_show_banner(item)
		chart_index += 1

	for note in active_notes.duplicate():
		if not is_instance_valid(note):
			active_notes.erase(note)
			continue
		note.song_time_now(song_time)
		if not note.hit and not note.missed and song_time - note.hit_time > ThemeMM.MISS_AFTER:
			_register_miss(note)

	if chart_index >= chart.size() and active_notes.is_empty() and overlay == null:
		_finish(true)


func _show_banner(item: Dictionary) -> void:
	var n: int = item["n"]
	if item["kind"] == "question":
		banner_label.text = "4 x %d = ?" % n
		banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	else:
		banner_label.text = "4 x %d = %s" % [n, item["label"]]
		banner_label.add_theme_color_override("font_color", ThemeMM.CYAN)


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	var pressed := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		pos = event.position
	elif event is InputEventScreenDrag and event.dragging:
		pressed = true
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		pressed = true
		pos = event.position
	if pressed:
		var lane := int(pos.x / ThemeMM.LANE_W)
		lane = clampi(lane, 0, 3)
		if lane == _last_tap_lane and song_time - _last_tap_time < 0.05:
			return
		_last_tap_lane = lane
		_last_tap_time = song_time
		if receptors.size() == 4:
			receptors[lane].pulse()
		_try_hit(lane)


func _try_hit(lane: int) -> void:
	var best: FallingNote = null
	var best_dt := 999.0
	for note in active_notes:
		if not is_instance_valid(note) or note.hit or note.missed or note.lane != lane:
			continue
		var dt: float = absf(song_time - note.hit_time)
		if dt <= ThemeMM.GOOD_WINDOW and dt < best_dt:
			best_dt = dt
			best = note
	if best == null:
		return
	if best_dt <= ThemeMM.PERFECT_WINDOW:
		score += 100
		combo += 1
		perfect_count += 1
		best.pop_success()
		sfx_perfect.play()
	else:
		score += 50
		combo += 1
		good_count += 1
		best.pop_success()
		sfx_hit.play()
	best_combo = maxi(best_combo, combo)
	score_label.text = str(score)
	combo_label.text = ("Combo %d" % combo) if combo >= 3 else ""
	_spawn_judge(lane, "Parfait !" if best_dt <= ThemeMM.PERFECT_WINDOW else "Bien",
			ThemeMM.VERT if best_dt <= ThemeMM.PERFECT_WINDOW else ThemeMM.CYAN)


func _spawn_judge(lane: int, text: String, color: Color) -> void:
	var judge := Label.new()
	judge.text = text
	judge.size = Vector2(ThemeMM.LANE_W, 46)
	judge.position = Vector2(ThemeMM.LANE_W * lane, ThemeMM.HIT_Y - 150.0)
	judge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judge.add_theme_font_size_override("font_size", 36)
	judge.add_theme_color_override("font_color", color)
	judge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(judge)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(judge, "position:y", judge.position.y - 70.0, 0.5)
	tw.tween_property(judge, "modulate:a", 0.0, 0.5).set_delay(0.15)
	tw.chain().tween_callback(judge.queue_free)


func _register_miss(note: FallingNote) -> void:
	miss_count += 1
	combo = 0
	combo_label.text = ""
	note.pop_miss()
	sfx_miss.play()
	_spawn_judge(note.lane, "Raté", ThemeMM.ROUGE_VIE)
	lives -= 1
	hearts.lives = lives
	flash_rect.color.a = 0.25
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, 0.3)
	if lives <= 0:
		_finish(false)


func _finish(win: bool) -> void:
	playing = false
	music.stop()
	_show_overlay(win)


func _show_overlay(win: bool) -> void:
	overlay = Control.new()
	overlay.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.0, 0.05, 0.88)
	dim.size = overlay.size
	overlay.add_child(dim)

	var title := Label.new()
	title.text = "Bravo !" if win else "Perdu..."
	title.position = Vector2(0, 140)
	title.size = Vector2(ThemeMM.VIEW_W, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 84)
	title.add_theme_color_override("font_color", ThemeMM.VERT if win else ThemeMM.ROSE)
	overlay.add_child(title)

	if win:
		var recap := Label.new()
		var lines := ""
		for n in range(1, 11):
			lines += "4 x %d = %d\n" % [n, 4 * n]
		recap.text = lines.strip_edges()
		recap.position = Vector2(0, 280)
		recap.size = Vector2(ThemeMM.VIEW_W, 440)
		recap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		recap.add_theme_font_size_override("font_size", 36)
		recap.add_theme_color_override("font_color", ThemeMM.BLANC)
		overlay.add_child(recap)

	var stats := Label.new()
	stats.text = "Score : %d\nCombo max : %d\nParfaites : %d   Bien : %d   Ratees : %d" % [
		score, best_combo, perfect_count, good_count, miss_count,
	]
	stats.position = Vector2(0, 740)
	stats.size = Vector2(ThemeMM.VIEW_W, 160)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 34)
	stats.add_theme_color_override("font_color", ThemeMM.CYAN)
	overlay.add_child(stats)

	var replay := _make_button("Rejouer", ThemeMM.ROSE, Vector2(110, 950))
	replay.pressed.connect(func() -> void:
		replay_requested.emit()
		queue_free()
	)
	overlay.add_child(replay)

	var menu := _make_button("Menu", ThemeMM.VIOLET, Vector2(110, 1080))
	menu.pressed.connect(func() -> void:
		exit_to_menu.emit()
		queue_free()
	)
	overlay.add_child(menu)


func _make_button(text: String, color: Color, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(500, 96)
	b.add_theme_font_size_override("font_size", 44)
	b.add_theme_color_override("font_color", ThemeMM.BLANC)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(24)
	b.add_theme_stylebox_override("normal", style)
	var style_hover := style.duplicate()
	style_hover.bg_color = color.lightened(0.15)
	b.add_theme_stylebox_override("hover", style_hover)
	b.add_theme_stylebox_override("pressed", style_hover)
	return b


class ReceptorCircle:
	extends Node2D

	var lane := 0
	var _press := 0.0

	func _draw() -> void:
		var color: Color = ThemeMM.LANE_COLORS[lane]
		draw_arc(Vector2.ZERO, ThemeMM.NOTE_RADIUS, 0.0, TAU, 48, Color(color.r, color.g, color.b, 0.9), 6.0)
		draw_arc(Vector2.ZERO, ThemeMM.NOTE_RADIUS + 10.0, 0.0, TAU, 48, Color(1, 1, 1, 0.25), 2.0)
		if _press > 0.0:
			draw_circle(Vector2.ZERO, ThemeMM.NOTE_RADIUS, Color(color.r, color.g, color.b, 0.4 * _press))
			draw_arc(Vector2.ZERO, ThemeMM.NOTE_RADIUS + (1.0 - _press) * 46.0, 0.0, TAU, 48,
					Color(1, 1, 1, 0.7 * _press), 4.0)

	func pulse() -> void:
		_press = 1.0
		queue_redraw()
		var tw := create_tween()
		tw.tween_method(_set_press, 1.0, 0.0, 0.25)

	func _set_press(value: float) -> void:
		_press = value
		queue_redraw()
