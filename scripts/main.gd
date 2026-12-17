extends Node
## Point d'entree : menu principal et lancement du jeu.

const LOGO := preload("res://assets/logo.png")

var menu: Control


func _ready() -> void:
	_show_menu()


func _show_menu() -> void:
	if is_instance_valid(menu):
		menu.queue_free()
	menu = Control.new()
	menu.size = Vector2(ThemeMM.VIEW_W, ThemeMM.VIEW_H)
	add_child(menu)

	var bg := ColorRect.new()
	bg.color = ThemeMM.FOND
	bg.size = menu.size
	menu.add_child(bg)

	var glow := ColorRect.new()
	glow.color = Color(ThemeMM.VIOLET.r, ThemeMM.VIOLET.g, ThemeMM.VIOLET.b, 0.18)
	glow.position = Vector2(0, 0)
	glow.size = Vector2(ThemeMM.VIEW_W, 560)
	menu.add_child(glow)

	var logo := TextureRect.new()
	logo.texture = LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2((ThemeMM.VIEW_W - 320.0) / 2.0, 70)
	logo.size = Vector2(320, 320)
	menu.add_child(logo)

	var title := Label.new()
	title.text = "La table de 4"
	title.position = Vector2(0, 420)
	title.size = Vector2(ThemeMM.VIEW_W, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", ThemeMM.BLANC)
	menu.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Jeu de rythme - Maths Monde"
	subtitle.position = Vector2(0, 510)
	subtitle.size = Vector2(ThemeMM.VIEW_W, 44)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 32)
	subtitle.add_theme_color_override("font_color", ThemeMM.CYAN)
	menu.add_child(subtitle)

	var rules := Label.new()
	rules.text = "Les notes descendent en 3 groupes :\n4 notes, puis n notes, puis le resultat.\nTouche la note quand elle atteint la ligne !\n3 coeurs : chaque note ratee en coute un."
	rules.position = Vector2(0, 610)
	rules.size = Vector2(ThemeMM.VIEW_W, 200)
	rules.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rules.add_theme_font_size_override("font_size", 30)
	rules.add_theme_color_override("font_color", ThemeMM.BLANC)
	menu.add_child(rules)

	var play := _make_button("Jouer", ThemeMM.ROSE, Vector2(110, 880))
	play.pressed.connect(_start_game)
	menu.add_child(play)

	var lanes := Label.new()
	lanes.text = "*  *  *  *"
	lanes.position = Vector2(0, 1050)
	lanes.size = Vector2(ThemeMM.VIEW_W, 60)
	lanes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lanes.add_theme_font_size_override("font_size", 56)
	menu.add_child(lanes)
	lanes.add_theme_color_override("font_color", ThemeMM.ROSE)


func _start_game() -> void:
	if is_instance_valid(menu):
		menu.queue_free()
	var game := Game.new()
	game.exit_to_menu.connect(_show_menu)
	game.replay_requested.connect(_start_game)
	add_child(game)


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
