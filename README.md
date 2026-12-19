# Table de 4 — Mission spatiale Maths Monde

Jeu de rythme vertical (style Guitar Hero) fait avec **Godot 4.4**, pour smartphone en portrait,
pour apprendre la **table de 4**. Theme espace avec fond parallaxe, fusées et notes-planetes.
Identité visuelle de la chaîne [Maths Monde](https://www.youtube.com/@mathsmondes).

## Gameplay

- 4 rangées colorées (rose, violet, bleu, cyan — couleurs de la chaîne).
- Des notes-planetes descendent de l'écran (traînée, reflet, ombre, certaines avec anneau) ;
  appuie sur la rangée au bon moment, quand la note atteint la ligne en bas.
- Les notes arrivent par groupes en suivant la table de 4. Pour chaque multiplication `4 x n` :
  1. **4 notes** (le « 4 » de la multiplication),
  2. **n notes** (le multiplicateur),
  3. **4 x n notes** (le résultat, affiché sur chaque note).
- Le calcul en cours s'affiche en grand en haut de l'écran : `4 x n = ?` puis la réponse.
- **3 missions (difficultés)** : Facile (5 vies, chute lente), Normal (3 vies), Difficile (2 vies, chute rapide).
- **Système de vies** : chaque note ratée retire un cœur. À zéro, la fusée retombe...
- Victoire : la fusée décolle et toute la table défile !

## Theme espace

- Fond spatial en **3 couches parallaxe** (étoiles, nébuleuses, galaxies, planètes) générées
  dans `assets/background/`, défilant vers le haut à trois vitesses.
- Polices **Orbitron** (titres, calculs) et **Chakra Petch** (interface), licence OFL.
- Couleurs complémentaires (orange `#ff9e40`, jaune `#ffd166`, vert `#2ddb8a`) en accents.
- Le **logo est cliquable** : il ouvre la chaîne YouTube de Maths Monde.
- Boutons avec reflet, liseré lumineux, ombre, son et animation de clic.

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
scripts/main.gd          Menu principal espace + lancement du jeu
scripts/game.gd          Boucle de jeu, difficultés, vies, score, entrées tactiles
scripts/table_quatre_chart.gd  Génération de la partition (groupes 4 / n / 4xn)
scripts/falling_note.gd  Note-planète (traînée, anneau, reflet, ombre)
scripts/space_background.gd  Fond spatial parallaxe (3 couches)
scripts/fancy_button.gd  Boutons avec épaisseur (reflet, liseré, ombre, son, animation)
scripts/rocket.gd        Fusée dessinée (décollage victoire / chute défaite)
scripts/hearts_hud.gd    Affichage des vies (cœurs)
scripts/theme_mm.gd      Couleurs, polices, difficultés, constantes
assets/logo.png          Logo rond de la chaîne Maths Monde
assets/background/*.png  Couches du fond spatial (générées)
assets/fonts/*.ttf       Orbitron + Chakra Petch (licence OFL)
assets/sounds/           Musiques « Rappeuse de quatre » et « Chill » + effets sonores
```

## Jouer en ligne

À chaque mise à jour de `main`, GitHub Actions compile automatiquement la version Web
(export « Web » sans threads, compatible GitHub Pages) et la publie sur GitHub Pages :

**https://mathsmonde-education.github.io/jeu-table-de-4/**

Le workflow est défini dans `.github/workflows/export-web.yml`. Pour l'activer la première
fois : **Settings → Pages → Source : GitHub Actions**.

## Exporter en APK (Android)

1. Dans Godot : **Éditeur → Gérer les modèles d'export** → télécharger les modèles.
2. **Éditeur → Paramètres de l'éditeur → Export → Android** : laisser Godot installer
   le SDK Android (Java + SDK Tools) ou pointer vers une installation existante.
3. **Projet → Exporter** : ajouter le preset **Android**, puis
   **Installer le modèle de compilation Android** quand Godot le propose.
4. Créer un keystore de débogage si besoin (Godot propose de le générer dans
   les options du preset, section *Keystore*).
5. Brancher le téléphone (USB, **Débogage USB** activé dans les options développeur)
   ou exporter un APK : **Exporter le projet** → cocher *Export avec débogage* pour tester,
   puis un keystore de release pour publier.

## Crédits

- Logo : chaîne [Maths Monde](https://www.youtube.com/@mathsmondes) (logo rond officiel).
- Musiques : « Rappeuse de quatre » et « Chill » (fournies par Maths Monde).
- Effets sonores (parfait / touche / raté) : générés pour ce projet.
