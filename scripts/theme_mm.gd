class_name ThemeMM
## Couleurs, polices et reglages du theme espace de la chaine Maths Monde.

const ROSE := Color("#f72585")
const VIOLET := Color("#7209b7")
const BLEU_FONCE := Color("#3a0ca3")
const BLEU := Color("#4361ee")
const CYAN := Color("#4cc9f0")
const FOND := Color("#10021b")
const FOND_CLAIR := Color("#1b0a30")
const BLANC := Color("#f4fcfe")
const VERT := Color("#2ddb8a")
const ROUGE_VIE := Color("#ff4d6d")
const ORANGE := Color("#ff9e40")
const ORANGE_CLAIR := Color("#ffbe6b")

const LANE_COLORS := [ROSE, VIOLET, BLEU, CYAN]

const FONT_TITRE: Font = preload("res://assets/fonts/orbitron_800.ttf")
const FONT_UI: Font = preload("res://assets/fonts/chakra_petch_500.ttf")
const FONT_UI_BOLD: Font = preload("res://assets/fonts/chakra_petch_700.ttf")

const YT_URL := "https://www.youtube.com/@mathsmondes"

const VIEW_W := 720.0
const VIEW_H := 1280.0
const LANE_W := VIEW_W / 4.0

const BPM := 90.0
const BEAT := 60.0 / BPM
const NOTE_RADIUS := 64.0
const HIT_Y := 1040.0
const SPAWN_Y := -90.0

const DIFFICULTES := {
	"facile": {
		"libelle": "Facile",
		"fall": 2.8,
		"perfect": 0.14,
		"good": 0.28,
		"miss_after": 0.36,
		"lives": 5,
		"couleur": CYAN,
	},
	"normal": {
		"libelle": "Normal",
		"fall": 2.0,
		"perfect": 0.09,
		"good": 0.18,
		"miss_after": 0.20,
		"lives": 3,
		"couleur": BLEU,
	},
	"difficile": {
		"libelle": "Difficile",
		"fall": 1.45,
		"perfect": 0.06,
		"good": 0.12,
		"miss_after": 0.14,
		"lives": 2,
		"couleur": ROSE,
	},
}
