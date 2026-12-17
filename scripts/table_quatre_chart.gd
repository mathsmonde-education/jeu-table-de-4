class_name TableQuatreChart
## Genere la partition de la table de 4.
## Pour chaque multiplication 4 x n, les notes arrivent en 3 groupes :
##   - 4 notes (le "4" de la multiplication)
##   - n notes (le multiplicateur)
##   - 4 x n notes (le resultat)
## Entre les groupes, des evenements affichent "4 x n = ?" puis la reponse.

static func build() -> Array:
	var chart: Array = []
	var t := ThemeMM.BEAT * 4.0
	var last_lane := -1
	var same_count := 0

	for n in range(1, 11):
		var produit := 4 * n
		chart.append({"t": t, "lane": -1, "label": "", "kind": "question", "n": n})

		# Groupe A : 4 notes "4", une par rangee dans l'ordre.
		for i in range(4):
			chart.append({"t": t, "lane": i, "label": "4", "kind": "note", "n": n})
			t += ThemeMM.BEAT
		t += ThemeMM.BEAT * 0.5

		# Groupe B : n notes "n".
		for i in range(n):
			var lane := _pick_lane(last_lane, same_count)
			same_count = same_count + 1 if lane == last_lane else 1
			last_lane = lane
			chart.append({"t": t, "lane": lane, "label": str(n), "kind": "note", "n": n})
			t += ThemeMM.BEAT
		t += ThemeMM.BEAT * 0.5

		# Groupe C : 4 x n notes avec le resultat, en doubles-croches.
		chart.append({"t": t, "lane": -1, "label": str(produit), "kind": "answer", "n": n})
		for i in range(produit):
			var lane2 := _pick_lane(last_lane, same_count)
			same_count = same_count + 1 if lane2 == last_lane else 1
			last_lane = lane2
			chart.append({"t": t, "lane": lane2, "label": str(produit), "kind": "note", "n": n})
			t += ThemeMM.BEAT * 0.5
		t += ThemeMM.BEAT * 2.0

	return chart


static func _pick_lane(last_lane: int, same_count: int) -> int:
	var lane := randi() % 4
	var tries := 0
	while lane == last_lane and same_count >= 2 and tries < 8:
		lane = randi() % 4
		tries += 1
	return lane
