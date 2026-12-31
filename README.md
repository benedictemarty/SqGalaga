# SQ GALAGA

Clone de Galaga pour le Squale d'Apollo 7 (6809, 1984). Détruisez les escadrilles ennemies.

![Le titre, le menu, les touches choisies par le joueur, la démonstration](docs/titre.png)

![Un boss lance son rayon ; le double fighter pendant un défi](docs/ecrans.png)

**Version 0.11.0.** Essayé dans l'émulateur Phosquale, **jamais sur un vrai Squale**.

⚠️ Avertissement : ce programme est un programme généré par Claude Code sous la supervision d'un être humain : il a été utilisé pour améliorer, développer, rendre compatible ou traduire ce logiciel.

Jouer dans le navigateur : [version en ligne](https://prophet.3617.fr/squale/index.html?media=%2Ffiles%2Fgalaga-squale%2F3%2Fsqgalaga.rom). En cartouche, cassette et disquette : [catalogue Prophet](https://prophet.3617.fr/), paquet `galaga-squale`.

## Construire et lancer

Il faut `gcc`, `make` et le dossier [Phosquale](https://github.com/benedictemarty/Phosquale), construit, à côté de celui-ci (sinon `make PHOSQUALE=chemin`). Un clone nommé `Phosquale-tourmente` au même endroit est pris en premier.

```bash
make                # build/tourmente.rom (cartouche), .wav (cassette) et .imd (disquette)
make run            # par la cartouche
make run-cassette   # par la cassette
make run-disquette  # par la disquette, qui garde les scores
make -j8 tests
make test_paquet     # build/paquet : dossier et jaquette pour le catalogue Prophet, essayés
```

## Jouer

Espace passe du titre au menu : jouer, touches, scores, aide ou crédits. Haut et bas choisissent, espace valide.

Sans joueur, tout s'enchaîne comme sur une borne : titre, crédits, scores, puis une démonstration où le jeu joue seul. Une touche ou la manette l'arrête et mène au menu. Ses points ne comptent pas.

Flèches gauche et droite : bouger. Espace : tirer. La manette 1 marche aussi.

**P** : pause, puis P reprend. **Échap** : pause aussi, puis Échap abandonne et revient au titre ; un bon score entre au tableau.

**Changer les touches** : menu TOUCHES. Choisissez une ligne, validez, puis appuyez sur la nouvelle touche. Si elle servait déjà, les deux s'échangent. Les menus et la saisie des initiales gardent les flèches et espace. Sur disquette, vos touches sont gardées ; par cartouche ou cassette, elles reviennent à celles d'origine à l'extinction.

| Ennemi | En place | En vol | Attaque |
|---|---|---|---|
| Abeille | 50 | 100 | plonge droit |
| Papillon | 80 | 160 | vous suit en plongeant |
| Boss | 150 | 400, 800 ou 1600 | descend en lacets ; deux tirs ; rayon tracteur |

Un boss vaut 800 ou 1600 points si une ou deux de ses escortes plongent encore avec lui.

- Trente-deux ennemis en grille statique : quatre bosses, huit papillons, vingt abeilles. Les ennemis arrivent en vol par huit escadrilles de quatre, puis décrochent du front. Abattus en vol, ils rapportent le double.
- Le boss emmène deux papillons d'escorte quand il pique.
- L'abeille cible votre position au moment du décollage et lâche des bombes en plongeant.
- **Sons** : un bruit de chute par ennemi, un sifflement descendant à chaque piqué, le rayon, la mort, la capture et la libération ; un air court au début des stages, des défis et à la fin de la partie.
- **Étoiles** : seize étoiles descendent derrière le jeu. Elles s'arrêtent quand huit ennemis ou plus sont en vol, pour garder la vitesse.
- **Capture** : au milieu de son piqué, un boss intact peut s'arrêter et lancer un rayon tracteur. Pris dessous, vous perdez une vie et votre vaisseau attend dans la formation, au-dessus et à droite du boss. Abattre ce boss vous le rend : **double fighter**, deux tirs à la fois, mais deux fois plus large à toucher. Un tir sur le captif, entre deux boss, le détruit. Le double ne coûte qu'une vie, mais il est perdu d'un coup.
- **Défis** aux stages 3, 7, 11, 15… : quarante ennemis inoffensifs traversent le ciel en cinq vagues de huit. Cent points chacun, et une prime de 1000 à 3000 points par vague entière. À la fin, cent points de plus par ennemi touché, ou 10 000 pour un sans-faute.
- Un choc ou une bombe coûte une vie. La partie finit sans vie.
- Front dissipé : stage suivant.
- À la fin : tirs, tirs au but et précision. Un des cinq meilleurs scores ? Gauche et droite choisissent vos trois initiales, espace les valide.
- Le tableau des scores est gardé sur la disquette. Par cartouche ou cassette, il est perdu à l'extinction.

## Disquette

`make run-disquette` joue avec `disquettes/sqgalaga.imd`. Elle est refaite quand le jeu change, en reprenant ses scores et ses touches ; `make clean` n'y touche pas. L'émulateur l'enregistre quand on le quitte.

La disquette démarre seule. Depuis SQDOS, copier `SQGALAGA.CMD` et `SQGALAGA.DAT` sur la disquette du système, puis taper `SQGALAGA`.

« SCORES NON GARDES », après vos initiales, ou « TOUCHES NON GARDEES » veut dire : disquette protégée, absente, ou sans `SQGALAGA.DAT` ; le jeu continue. Avec le moniteur d'origine et le lecteur vide, il reste sur « SAUVEGARDE » jusqu'à ce qu'on remette la disquette.

## Documentation

[Architecture](docs/ARCHITECTURE.md) · [Plan agile](docs/AGILE_PLAN.md) · Décisions : [un jeu original](docs/adr/0001-jeu-original.md), remplacée par [un clone de Galaga](docs/adr/0002-clone-de-galaga.md)

## Licence

EUPL-1.2, © bmarty. L'illustration du titre a été dessinée par Gemini (Google), puis relevée point par point. L'assembleur, les sous-programmes d'écran et le coeur d'émulation viennent de Phosquale ; ils sont lus dans son dossier.
