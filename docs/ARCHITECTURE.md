# Architecture

| Fichier | Contenu |
|---|---|
| `src/tourmente.asm` | le jeu, chargé en C100 |
| `src/tourmente.txt` | les dessins, convertis en traits par l'outil `sprites` de Phosquale |
| `tests/test_tourmente.c` | règles, écran, cadence, joueur automatique, cassette |

L'EF9365 n'a ni sprite ni double image : tout est tracé en traits, dans les 17 472 cycles d'une image.

- Le front se balance par quarts : quatre ennemis retracés par image.
- Deux ennemis au plus sont en vol ; ils bougent à chaque image.
- Le chariot, les tirs et les gouttes glissent : seuls les points qui changent sont tracés.
- Le chariot est retracé en entier toutes les quatre images, ce qui bouche les trous laissés par les croisements.

Cadence mesurée dans l'émulateur avec un joueur automatique : 155 images manquées pour 2 368 pas de jeu.
