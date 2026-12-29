# Architecture

| Fichier | Contenu |
|---|---|
| `src/tourmente.asm` | le jeu, chargé en C100 |
| `src/tourmente.txt` | les dessins, convertis en traits par l'outil `sprites` de Phosquale |
| `tests/test_tourmente.c` | trois parties indépendantes : règles et écran, joueur automatique et cadence, cassette |

L'EF9365 n'a ni sprite ni double image : tout est tracé en traits, dans les 17 472 cycles d'une image.

- Le front se balance par quarts : quatre ennemis retracés par image.
- Les ennemis en vol bougent une image sur deux, par moitiés. Les trajectoires sont des tables (`vols`, `virage`) de morceaux : nombre de pas, dx, dy ; `routes` les attribue aux escadrilles, avec miroir.
- Le fighter et les tirs glissent : seuls les points qui changent sont tracés.
- Le fighter est retracé en entier toutes les quatre images, ce qui bouche les trous laissés par les croisements.

Cadence mesurée dans l'émulateur avec un joueur automatique : 20 images manquées pour 2 485 pas de jeu, sept ennemis en vol au plus.

## Ennemis

Trois types : abeille (plonge droit, 1 tir), papillon (suit le joueur, 1 tir), boss (lacets, 2 tirs). Le type 3 sert pour les défis (mêmes sprites que l'abeille, inoffensifs).

## Pause

Le message s'écrit entre le score et le front, sur les lignes 238 à 245, où rien ne passe : l'effacer ne troue aucun dessin.

## Musique du titre

Composition originale en ré mineur : huit mesures de huit croches, neuf images par croche, en boucle toutes les 11,5 secondes. Chant sur la voie A, arpège sur la B, basse sur la C. `musique` est appelée à chaque image du titre ; les tables `chant` et `accords` suffisent pour changer l'air.
