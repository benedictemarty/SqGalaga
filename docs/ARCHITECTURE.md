# Architecture

| Fichier | Contenu |
|---|---|
| `src/tourmente.asm` | le jeu : programme en C100, données en 4000 |
| `src/tourmente.txt` | les dessins, convertis en traits par l'outil `sprites` de Phosquale |
| `src/titre.txt` | l'illustration du titre : 60 lignes de 128 points doublés, un chiffre par couleur |
| `paquet/` | fiche, notice et jaquette du catalogue Prophet (`make dist`) |
| `src/disquette.asm` | le même programme en fichier de disquette, `SQGALAGA.CMD` |
| `tests/test_tourmente.c` | neuf parties indépendantes : règles et écran, capture et double, défis et scores, étoiles et sons, joueur automatique et cadence, cassette, cas limites, menu et touches, disquette |

L'EF9365 n'a ni sprite ni double image : tout est tracé en traits, dans les 17 472 cycles d'une image.

- La grille statique (32 ennemis) est retracée par huitièmes : quatre ennemis par image, cycle complet en huit images.
- Les ennemis en vol bougent une image sur deux, par moitiés. Les trajectoires sont des tables (`vols`, `virage`) de morceaux : nombre de pas, dx, dy ; `routes` les attribue aux huit escadrilles, avec miroir.
- Le fighter et les tirs glissent : seuls les points qui changent sont tracés.
- Le fighter est retracé en entier toutes les quatre images, ce qui bouche les trous laissés par les croisements.

- Un ennemi ou un éclat s'efface d'un seul pavé noir de 16 × 12 (`bloc_e`), trois fois plus vite que trait par trait. Il peut trouer un voisin, que le retracé tournant rebouche.

Cadence mesurée dans l'émulateur avec un joueur automatique : 197 images manquées pour 3 460 pas de jeu, soit 6 %, neuf ennemis en vol au plus. Presque toutes tombent pendant les arrivées. Pendant les défis : 192 pour 2 393, soit 8 %. Les tests refusent 10 %.

## Mémoire

| Adresses | Contenu |
|---|---|
| 0000-0330 | variables, en page 0 pour l'adressage court ; mises à zéro au lancement |
| 0400-05FF | disquette : secteur du répertoire, secteur des scores |
| 4000-566F | dessins, illustration du titre, textes, trajectoires, musique (30 Ko possibles, jusqu'à BDFF) |
| sous BF00 | la pile |
| C100-DE2E | le programme ; il reste 465 octets avant DFFF |

Sur cartouche, les deux morceaux se suivent : `depart.inc` copie le premier, `debut` le second. La cassette les range elle-même et commence à `jeu`. La disquette charge le programme en 1000, le recopie en C100 et commence à `jeu_d`.

## Ennemis

Trente-deux ennemis en grille Galaga : quatre bosses (y=218), huit papillons (y=202), vingt abeilles (y=186 et y=170). Données dans la table `grille` (96 octets : 32 × x, y, type).

Trois types : abeille (cible le joueur en x à l'envol via E_CIB, plonge droit, lâche des bombes), papillon (suit le joueur en x, piqué jusqu'à y=100), boss (lacets, 2 tirs, emmène 2 escortes papillon, rayon tracteur). Le type 3 sert pour les défis (mêmes sprites que l'abeille, inoffensifs).

Points : `ptsd` ajoute quatre chiffres décimaux au score. `valeurs` donne les points en place et en vol ; `val_boss` ceux du boss, selon le nombre d'escortes qui plongent encore. Chaque papillon d'escorte garde dans E_CIB l'octet bas de l'adresse de son boss, avec le bit 0 mis.

## Capture et double fighter

- **Rayon** : en passant à la hauteur `YRAY`, un boss intact s'arrête une fois sur deux, s'il n'y a ni captif, ni double, ni autre rayon, et si le cône tient dans l'écran. `ray_b` pointe ce boss, `ray_cpt` compte `TRAY` pas de deux images. Le cône a quatre tranches (`rayon0` à `rayon3`), une par pas : elles descendent, sont retracées en tournant, puis s'effacent. `ray_off` efface tout d'un coup, à la capture ou à la mort du boss.
- **Captif** : `capte` pointe le boss capteur (0 : aucun). Le captif reste dans la formation, même quand ce boss plonge. Il est décalé de 11 points à droite (`cap_pos`) : à la verticale du boss, celui-ci arrêterait tous les tirs.
- **Double** : `doublef`. Le second vaisseau est à `LDBL` points du premier. Contacts, bombes et bord droit en tiennent compte.

## Défis

Quand `front` modulo 4 vaut 2, `nenn` passe de 32 à 40 et toutes les boucles suivent. La table `defis` décrit quatre défis de cinq vagues : trajectoire, miroir ou file, allure. Les types 3 à 5 sont les ennemis de défi, dessinés en abeille, papillon ou boss. `vague` compte les survivants de chaque vague, pour les primes de `paliers`. Les trajectoires finissent toutes à un bord.

## Bilan et tableau des scores

`tires` et `buts` comptent les tirs sur seize bits. `rapport` calcule la précision après avoir ramené les deux nombres sous 512 : l'erreur reste sous un point. `record` est le tableau : cinq fois le score sur trois octets, puis trois initiales. `classe` y range le score et lance la saisie.

## Titre, menu et touches

`page` dit quel écran attend le joueur : 1 menu, 2 scores, 3 mode d'emploi, 4 touches, 5 titre, 6 crédits ; 0 pendant un tracé ou une partie. `navig` fait avancer d'une image et rend les touches qui viennent d'être enfoncées. `liste` affiche des lignes à choisir, décrites par une table (`l_menu`, `l_touche`) ; `monte` déplace le choix.

- **Enchaînement** : tant que `auto` est mis, chaque écran passe au suivant : titre (12 s), crédits (10 s), scores (10 s), démonstration, puis titre. Le menu rejoint les crédits après 15 s. Un écran demandé au menu reste affiché.
- **Démonstration** : une partie ordinaire avec `demo_f`. `pilote` répond à la place de `manie` : il fuit une bombe ou un ennemi proche, sinon se place sous l'ennemi le plus proche en largeur, et tire toujours. Elle finit après trois vies ou 2 250 tours de jeu, ou dès une touche (`veut`). Elle ne passe ni par le bilan, ni par le tableau.
- **Illustration** : l'outil `titre` de Phosquale range `src/titre.txt` en suites de points de même couleur, 1 726 octets. `illustre` en trace quatre lignes par image, pour ne pas ralentir la musique.
- **Touches** : `tch` garde cinq touches de deux octets, la ligne à mettre dans CLAVA et le bit à lire dans CLAVB. `manie` et `commande` les lisent en jeu, `cherche` trouve celle qui est enfoncée, `nom` donne son nom d'après la table `clv_n`. Une touche déjà prise s'échange : deux actions n'ont jamais la même.
- Les menus et les initiales lisent toujours les flèches, espace et la manette (`touches`) : aucun réglage ne peut bloquer le joueur.

## Scores sur disquette

`SQGALAGA.DAT` est un fichier FLEX d'un secteur : lien et numéro (4 octets), marque `SQGTOP1 `, le tableau `record` (30 octets), une somme, les touches `tch` (10 octets), une somme. Un fichier de la version 0.9.0, sans touches, reste bon. `charge` le lit au lancement ; `sauve` l'écrit après les initiales, ou au retour du menu des touches si elles ont changé, puis le relit. Seule l'entrée `jeu_d` met `surdisk` : par cartouche ou cassette, la disquette n'est jamais touchée.

- Le fichier est cherché par son nom avant chaque écriture (`dis_ou`), et sa marque est vérifiée : une autre disquette ne peut pas être abîmée.
- Un secteur illisible, après une coupure par exemple, est ignoré au lancement et récrit à la sauvegarde suivante.
- Les lectures et écritures passent par le moniteur (SWI 11, 14, 15, 16), avec celui d'origine comme avec le libre. Sans disquette, le libre abandonne après trois secondes ; celui d'origine attend.

## Étoiles

`etoiles` déplace quatre des seize étoiles par image, d'un à trois points. Leurs colonnes (`eto_x`) tombent entre celles du front : elles ne trouent pas un ennemi en place. À partir de huit ennemis en vol (`npique`), elles s'arrêtent ; sans cela, les défis dépassaient 10 % d'images manquées.

`tirs` compare d'abord la colonne, quatre ennemis par tour de boucle, et n'appelle `cogne` que si elle convient.

## Sons en jeu

La troisième voie joue l'effet `s_eff` : une liste de périodes et de volumes, deux images chacun, finie par 0. Sans effet, elle joue le rayon, sinon le sifflement du dernier piqué, sinon rien. À chaque décollage, `attaque` met `s_piq` à `DPIQ` (64 images) : une seule descente, de la période 70 à 322, volume 10 puis en baisse. Le compteur s'écoule même couvert par un autre son, et s'annule quand plus personne ne plonge. Les airs courts (`air`, `air_d`, `air_f`, `air_s`, `air_p`) passent par `ann_n` sur la première voie ; le jeu attend leur fin.

## Pause

Le message s'écrit entre le score et le front, sur les lignes 238 à 245, où rien ne passe : l'effacer ne troue aucun dessin.

## Musique du titre

Composition originale en fa majeur : huit mesures de huit croches, sept images par croche, en boucle toutes les 9 secondes. Chant sur la voie A, arpège sur la B, basse sur la C. `musique` est appelée à chaque image du titre ; les tables `chant` et `accords` suffisent pour changer l'air.
