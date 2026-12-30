# Architecture

| Fichier | Contenu |
|---|---|
| `src/tourmente.asm` | le jeu, chargé en C100 |
| `src/tourmente.txt` | les dessins, convertis en traits par l'outil `sprites` de Phosquale |
| `tests/test_tourmente.c` | trois parties indépendantes : règles et écran, joueur automatique et cadence, cassette |

L'EF9365 n'a ni sprite ni double image : tout est tracé en traits, dans les 17 472 cycles d'une image.

- La grille statique (32 ennemis) est retracée par huitièmes : quatre ennemis par image, cycle complet en huit images.
- Les ennemis en vol bougent une image sur deux, par moitiés. Les trajectoires sont des tables (`vols`, `virage`) de morceaux : nombre de pas, dx, dy ; `routes` les attribue aux huit escadrilles, avec miroir.
- Le fighter et les tirs glissent : seuls les points qui changent sont tracés.
- Le fighter est retracé en entier toutes les quatre images, ce qui bouche les trous laissés par les croisements.

Cadence mesurée dans l'émulateur avec un joueur automatique : 537 images manquées pour 3 555 pas de jeu, onze ennemis en vol au plus (à optimiser).

## Ennemis

Trente-deux ennemis en grille Galaga : quatre bosses (y=218), huit papillons (y=202), vingt abeilles (y=186 et y=170). Données dans la table `grille` (96 octets : 32 × x, y, type).

Trois types : abeille (cible le joueur en x à l'envol via E_CIB, plonge droit, lâche des bombes), papillon (suit le joueur en x, piqué jusqu'à y=100), boss (lacets, 2 tirs, emmène 2 escortes papillon). Le type 3 sert pour les défis (mêmes sprites que l'abeille, inoffensifs).

Le boss vaut 150 points en formation et 300 en vol (via `tue_boss` : appels multiples à `points` avec $50).

## Pause

Le message s'écrit entre le score et le front, sur les lignes 238 à 245, où rien ne passe : l'effacer ne troue aucun dessin.

## Musique du titre

Composition originale en ré mineur : huit mesures de huit croches, neuf images par croche, en boucle toutes les 11,5 secondes. Chant sur la voie A, arpège sur la B, basse sur la C. `musique` est appelée à chaque image du titre ; les tables `chant` et `accords` suffisent pour changer l'air.
