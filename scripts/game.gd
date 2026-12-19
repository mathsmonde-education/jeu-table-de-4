class_name Game
extends Node2D
## Ecran de jeu : notes-planetes, 4 rangees, vies, score, difficulte.

signal exit_to_menu
signal replay_requested(difficulty: String)

var difficulty := "normal"
var config: Dictionary = ThemeMM.DIFFICULTES["normal"]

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
var lives := 3

var score_label: Label
var combo_label: Label
var banner_label: Label
var hearts: HeartsHud
var flash_rect: ColorRect
var overlay: Control
var music: AudioStreamPlayer
var music_tracks := ["res://assets/sounds/music.mp3", "res://assets/sounds/chill.mp3"]
var music_index := 0
var receptors: Array = []

var sfx_hit: AudioStreamPlayer
var sfx_perfect: AudioStreamPlayer
var sfx_bien: AudioStreamPlayer
var sfx_rate: AudioStreamPlayer
var _last_tap_time := -1.0
var _last_tap_lane := -1


func _ready() -> void:
	config = ThemeMM.DIFFICULTES[difficulty]
	lives = config["lives"]
	randomize()
	var bg := SpaceBackground.new()
	add_child(bg)
	_build_field()
	_build_hud()
	_build_audio()
	chart = TableQuatreChart.build()
	music.play()


func _build_field() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.06, 0.0, 0.1, 0.45)
	veil.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	for lane in range(4):
		var strip := ColorRect.new()
		strip.color = Color(ThemeMM.LANE_COLORS[lane].r, ThemeMM.LANE_COLORS[lane].g,
				ThemeMM.LANE_COLORS[lane].b, 0.13)
		strip.position = Vector2(ThemeMM.LANE_W * lane, 0)
		strip.size = Vector2(ThemeMM.LANE_W, ThemeMM.VIEW_H)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(strip)

	for i in range(1, 4):
		var sep := ColorRect.new()
		sep.color = Color(1, 1, 1, 0.07)
		sep.position = Vector2(ThemeMM.LANE_W * i - 1.0, 0)
		sep.size = Vector2(2.0, ThemeMM.VIEW_H)
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(sep)

	var hit_line := ColorRect.new()
	hit_line.color = Color(1, 1, 1, 0.5)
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
	score_label.position = Vector2(24, 22)
	score_label.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	score_label.add_theme_font_size_override("font_size", 42)
	score_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	add_child(score_label)

	hearts = HeartsHud.new()
	hearts.max_lives = lives
	hearts.lives = lives
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hearts)

	banner_label = Label.new()
	banner_label.position = Vector2(0, 84)
	banner_label.size = Vector2(ThemeMM.VIEW_W, 90)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	banner_label.add_theme_font_size_override("font_size", 76)
	banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	banner_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	banner_label.add_theme_constant_override("outline_size", 14)
	banner_label.pivot_offset = Vector2(ThemeMM.VIEW_W / 2.0, 45)
	banner_label.text = ""
	add_child(banner_label)

	combo_label = Label.new()
	combo_label.position = Vector2(0, 180)
	combo_label.size = Vector2(ThemeMM.VIEW_W, 44)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	combo_label.add_theme_font_size_override("font_size", 34)
	combo_label.add_theme_color_override("font_color", ThemeMM.CYAN)
	combo_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	combo_label.add_theme_constant_override("outline_size", 8)
	combo_label.text = ""
	add_child(combo_label)


func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	music.stream = load(music_tracks[music_index])
	music.volume_db = -6.0
	music.finished.connect(_next_music_track)
	add_child(music)

	sfx_hit = AudioStreamPlayer.new()
	sfx_hit.stream = load("res://assets/sounds/hit.wav")
	sfx_hit.volume_db = -10.0
	add_child(sfx_hit)

	sfx_perfect = AudioStreamPlayer.new()
	sfx_perfect.stream = load("res://assets/sounds/perfect.wav")
	sfx_perfect.volume_db = -10.0
	add_child(sfx_perfect)

	sfx_bien = AudioStreamPlayer.new()
	sfx_bien.stream = load("res://assets/sounds/bien.wav")
	sfx_bien.volume_db = -8.0
	add_child(sfx_bien)

	sfx_rate = AudioStreamPlayer.new()
	sfx_rate.stream = load("res://assets/sounds/rate.wav")
	sfx_rate.volume_db = -8.0
	add_child(sfx_rate)


func _next_music_track() -> void:
	music_index = (music_index + 1) % music_tracks.size()
	music.stream = load(music_tracks[music_index])
	if playing:
		music.play()


func _process(delta: float) -> void:
	if not playing:
		return
	song_time += delta

	while chart_index < chart.size() and chart[chart_index]["t"] <= song_time + config["fall"]:
		var item: Dictionary = chart[chart_index]
		if item["kind"] == "note":
			var note := FallingNote.create(item["t"], item["lane"], item["label"], config["fall"])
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
		if not note.hit and not note.missed and song_time - note.hit_time > config["miss_after"]:
			_register_miss(note)

	if chart_index >= chart.size() and active_notes.is_empty() and overlay == null:
		_finish(true)


func _show_banner(item: Dictionary) -> void:
	var n: int = item["n"]
	if item["kind"] == "question":
		banner_label.text = "4 x %d =" % n
		banner_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	else:
		banner_label.text = "4 x %d = %s" % [n, item["label"]]
		banner_label.add_theme_color_override("font_color", ThemeMM.CYAN)
	var tw := create_tween()
	banner_label.scale = Vector2(1.3, 1.3)
	tw.tween_property(banner_label, "scale", Vector2.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	var pressed := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		pos = event.position
	elif event is InputEventScreenDrag:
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
		if dt <= config["good"] and dt < best_dt:
			best_dt = dt
			best = note
	if best == null:
		return
	if best_dt <= config["perfect"]:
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
		sfx_bien.play()
	best_combo = maxi(best_combo, combo)
	score_label.text = str(score)
	combo_label.text = ("Combo %d" % combo) if combo >= 3 else ""
	_spawn_judge(lane, "Parfait !" if best_dt <= config["perfect"] else "Bien",
			ThemeMM.VERT if best_dt <= config["perfect"] else ThemeMM.CYAN)


func _spawn_judge(lane: int, text: String, color: Color) -> void:
	var judge := Label.new()
	judge.text = text
	judge.size = Vector2(ThemeMM.LANE_W, 46)
	judge.position = Vector2(ThemeMM.LANE_W * lane, ThemeMM.HIT_Y - 150.0)
	judge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judge.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	judge.add_theme_font_size_override("font_size", 36)
	judge.add_theme_color_override("font_color", color)
	judge.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	judge.add_theme_constant_override("outline_size", 8)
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
	sfx_rate.play()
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
	banner_label.text = ""
	combo_label.text = ""
	_show_overlay(win)


func _show_overlay(win: bool) -> void:
	overlay = Control.new()
	overlay.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	add_child(overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.0, 0.05, 0.62)
	dim.size = overlay.size
	overlay.add_child(dim)

	var rocket := Rocket.new()
	rocket.position = Vector2(ThemeMM.VIEW_W / 2.0, 380)
	rocket.scale = Vector2(1.3, 1.3)
	overlay.add_child(rocket)

	var title := Label.new()
	if win:
		title.text = "BRAVO Astronaute !\nTable de 4 maitrisee !"
	else:
		title.text = "Oh non...\nLa fusee retombe !"
	title.position = Vector2(0, 90)
	title.size = Vector2(ThemeMM.VIEW_W, 200)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", ThemeMM.FONT_TITRE)
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", ThemeMM.VERT if win else ThemeMM.ROUGE_VIE)
	title.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	title.add_theme_constant_override("outline_size", 12)
	title.pivot_offset = Vector2(ThemeMM.VIEW_W / 2.0, 100)
	title.scale = Vector2(0.2, 0.2)
	overlay.add_child(title)
	var tw_title := create_tween()
	tw_title.tween_property(title, "scale", Vector2.ONE, 0.5) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	var stats := Label.new()
	stats.text = "Score : %d\nCombo max : %d\nParfaites : %d   Bien : %d   Ratees : %d" % [
		score, best_combo, perfect_count, good_count, miss_count,
	]
	stats.position = Vector2(0, 510)
	stats.size = Vector2(ThemeMM.VIEW_W, 150)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	stats.add_theme_font_size_override("font_size", 30)
	stats.add_theme_color_override("font_color", ThemeMM.CYAN)
	stats.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	stats.add_theme_constant_override("outline_size", 8)
	overlay.add_child(stats)

	if score > 0:
		_add_score_entry(overlay)

	if win:
		_add_recap_columns(overlay)

	var replay := FancyButton.create("Rejouer", ThemeMM.ROSE,
			Vector2(110, 984), Vector2(500, 92))
	replay.pressed.connect(func() -> void:
		replay_requested.emit(difficulty)
		queue_free()
	)
	overlay.add_child(replay)

	var menu := FancyButton.create("Menu", ThemeMM.VIOLET,
			Vector2(110, 1094), Vector2(500, 92))
	menu.pressed.connect(func() -> void:
		exit_to_menu.emit()
		queue_free()
	)
	overlay.add_child(menu)

	if win:
		var tw_rocket := create_tween()
		tw_rocket.tween_interval(0.9)
		tw_rocket.tween_callback(rocket.launch)
	else:
		var tw_rocket := create_tween()
		tw_rocket.tween_interval(0.5)
		tw_rocket.tween_callback(rocket.fall)


func _add_score_entry(overlay: Control) -> void:
	var saved := {"done": false}
	var row_label := Label.new()
	row_label.text = "Ton nom pour le classement :"
	row_label.position = Vector2(0, 668)
	row_label.size = Vector2(ThemeMM.VIEW_W, 40)
	row_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row_label.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	row_label.add_theme_font_size_override("font_size", 26)
	row_label.add_theme_color_override("font_color", ThemeMM.BLANC)
	row_label.add_theme_color_override("font_outline_color", ThemeMM.FOND)
	row_label.add_theme_constant_override("outline_size", 6)
	overlay.add_child(row_label)

	var name_edit := LineEdit.new()
	name_edit.text = ScoreManager.last_pseudo()
	name_edit.placeholder_text = "Pseudo"
	name_edit.max_length = 12
	name_edit.position = Vector2(110, 712)
	name_edit.size = Vector2(330, 80)
	name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_edit.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
	name_edit.add_theme_font_size_override("font_size", 34)
	name_edit.add_theme_color_override("font_color", ThemeMM.BLANC)
	name_edit.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.35))
	overlay.add_child(name_edit)

	var ok := FancyButton.create("OK", ThemeMM.CYAN,
			Vector2(460, 712), Vector2(150, 80))

	var confirm := func() -> void:
		if saved["done"]:
			return
		saved["done"] = true
		ScoreManager.save_score(name_edit.text, score, difficulty)
		ok.text = "Enregistre !"
		ok.disabled = true
		ok.modulate = Color(0.6, 0.6, 0.6)
		name_edit.editable = false
		name_edit.release_focus()
	ok.connect("pressed", confirm)
	overlay.add_child(ok)


func _add_recap_columns(overlay: Control) -> void:
	var left := ""
	var right := ""
	for n in range(1, 11):
		var line := "4 x %d = %d\n" % [n, 4 * n]
		if n <= 5:
			left += line
		else:
			right += line
	for i in range(2):
		var col := Label.new()
		col.text = (left if i == 0 else right).strip_edges()
		col.position = Vector2(i * 360.0, 800)
		col.size = Vector2(360, 168)
		col.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_theme_font_override("font", ThemeMM.FONT_UI_BOLD)
		col.add_theme_font_size_override("font_size", 24)
		col.add_theme_color_override("font_color", ThemeMM.BLANC)
		col.add_theme_color_override("font_outline_color", ThemeMM.FOND)
		col.add_theme_constant_override("outline_size", 6)
		col.visible_ratio = 0.0
		overlay.add_child(col)
		var tw := create_tween()
		tw.tween_property(col, "visible_ratio", 1.0, 1.2).set_delay(0.4 + i * 0.3)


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
