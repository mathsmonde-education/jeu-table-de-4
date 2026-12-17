# Table de 4 — Jeu de rythme Maths Monde

Jeu de rythme vertical (style Guitar Hero) fait avec **Godot 4.4**, pour smartphone en portrait,
pour apprendre la **table de 4**. Identité visuelle de la chaîne [Maths Monde](https://www.youtube.com/@mathsmondes).

## Gameplay

- 4 rangées colorées (rose, violet, bleu, cyan — couleurs de la chaîne).
- Des notes musicales descendent de l'écran ; appuie sur la rangée au bon moment,
  quand la note atteint la ligne en bas.
- Les notes arrivent par groupes en suivant la table de 4. Pour chaque multiplication `4 x n` :
  1. **4 notes** (le « 4 » de la multiplication),
  2. **n notes** (le multiplicateur),
  3. **4 x n notes** (le résultat, affiché sur chaque note).
- Avant chaque série, une bannière affiche `4 x n = ?`, puis la réponse quand le groupe du résultat arrive.
- **Système de vies** : 3 cœurs ; chaque note ratée en retire un. À zéro, c'est perdu.
- Score, combo, écran de fin avec récapitulatif de toute la table.

## Lancer le projet

1. Installer [Godot 4.4+](https://godotengine.org/download) (la version standard suffit).
2. Ouvrir Godot → **Importer** → sélectionner le dossier du projet (ou `project.godot`).
3. Lancer avec **F5**.

L'émulation tactile par la souris est activée : cliquer dans une rangée joue la note.
Sur Android, exporter depuis Godot (Android Build Templates + APK) pour tester sur smartphone.

## Structure

```
project.godot            Configuration (portrait 720x1280, rendu gl_compatibility)
scenes/main.tscn         Scène principale
scripts/main.gd          Menu principal + lancement du jeu
scripts/game.gd          Boucle de jeu, vies, score, entrées tactiles
scripts/table_quatre_chart.gd  Génération de la partition (groupes 4 / n / 4xn)
scripts/falling_note.gd  Note qui descend (dessin, animations de touche)
scripts/hearts_hud.gd    Affichage des vies (cœurs)
scripts/theme_mm.gd      Couleurs et constantes Maths Monde
assets/logo.png          Logo de la chaîne Maths Monde
assets/sounds/*.wav      Musique (boucle 90 BPM) et effets sonores (générés)
```

## Crédits

- Logo : chaîne YouTube [Maths Monde](https://www.youtube.com/@mathsmondes).
- Musique et sons : générés pour ce projet (boucle libre de droits).
