# SQ GALAGA

Clone de Galaga pour le Squale d'Apollo 7 (6809, 1984). Détruisez les escadrilles ennemies.

![Un boss lance son rayon ; le double fighter pendant un défi](docs/ecrans.png)

**Version 0.6.2.** Essayé dans l'émulateur Phosquale, **jamais sur un vrai Squale**.

⚠️ Avertissement : ce programme est un programme généré par Claude Code sous la supervision d'un être humain : il a été utilisé pour améliorer, développer, rendre compatible ou traduire ce logiciel.

## Construire et lancer

Il faut `gcc`, `make` et le dossier [Phosquale](https://github.com/benedictemarty/Phosquale), construit, à côté de celui-ci (sinon `make PHOSQUALE=chemin`). Un clone nommé `Phosquale-tourmente` au même endroit est pris en premier.

```bash
make                # build/tourmente.rom (cartouche) et build/tourmente.wav (cassette)
make run            # par la cartouche
make run-cassette   # par la cassette
make -j4 tests
```

## Jouer

Flèches gauche et droite : bouger. Espace : tirer. La manette 1 marche aussi.

**P** : pause, puis P reprend. **Échap** : pause aussi, puis Échap abandonne et revient au titre ; un record est gardé.

| Ennemi | Points | En vol | Attaque |
|---|---|---|---|
| Abeille | 50 | 100 | plonge droit |
| Papillon | 80 | 160 | vous suit en plongeant |
| Boss | 150 | 300 | descend en lacets ; deux tirs ; rayon tracteur |

- Trente-deux ennemis en grille statique : quatre bosses, huit papillons, vingt abeilles. Les ennemis arrivent en vol par huit escadrilles de quatre, puis décrochent du front. Abattus en vol, ils rapportent le double.
- Le boss emmène deux papillons escortes quand il pique.
- L'abeille cible votre position au moment du décollage et lâche des bombes en plongeant.
- **Capture** : au milieu de son piqué, un boss intact peut s'arrêter et lancer un rayon tracteur. Pris dessous, vous perdez une vie et votre vaisseau attend dans la formation, au-dessus et à droite du boss. Abattre ce boss vous le rend : **double fighter**, deux tirs à la fois, mais deux fois plus large à toucher. Un tir sur le captif, entre deux boss, le détruit. Le double ne coûte qu'une vie, mais il est perdu d'un coup.
- Un stage sur quatre est un défi : seize ennemis inoffensifs traversent le ciel. Dix points chacun, dix de plus à la fin, 500 pour un sans-faute.
- Un choc ou une bombe coûte une vie. La partie finit sans vie.
- Front dissipé : 50 points de bonus et stage suivant.
- Le record est perdu à l'extinction.

## Documentation

[Architecture](docs/ARCHITECTURE.md) · [Plan agile](docs/AGILE_PLAN.md) · Décisions : [un jeu original](docs/adr/0001-jeu-original.md), remplacée par [un clone de Galaga](docs/adr/0002-clone-de-galaga.md)

## Licence

EUPL-1.2, © bmarty. L'assembleur, les sous-programmes d'écran et le coeur d'émulation viennent de Phosquale ; ils sont lus dans son dossier.
