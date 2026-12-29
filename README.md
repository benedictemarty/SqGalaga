# Tourmente

Jeu de tir original pour le Squale d'Apollo 7 (6809, 1984). Un chariot paratonnerre défend cinq maisons contre un orage vivant.

![Une escadrille arrive ; une accalmie](docs/ecrans.png)

**Version 0.3.0.** Essayé dans l'émulateur Phosquale, **jamais sur un vrai Squale**.

⚠️ Avertissement : ce programme est un programme généré par Claude Code sous la supervision d'un être humain : il a été utilisé pour améliorer, développer, rendre compatible ou traduire ce logiciel.

## Construire et lancer

Il faut `gcc`, `make` et le dossier [Phosquale](https://github.com/benedictemarty/Phosquale), construit, à côté de celui-ci (sinon `make PHOSQUALE=chemin`). Un clone nommé `Phosquale-tourmente` au même endroit est pris en premier.

```bash
make                # build/tourmente.rom (cartouche) et build/tourmente.wav (cassette)
make run            # par la cartouche
make run-cassette   # par la cassette
make -j3 tests
```

## Jouer

Flèches gauche et droite : rouler. Espace : tirer. Flèche haut, batterie pleine : foudre. La manette 1 marche aussi.

**P** : pause, puis P reprend. **Échap** : pause aussi, puis Échap abandonne et revient au titre ; un record est gardé.

| Ennemi | Points | Attaque |
|---|---|---|
| Grêlon | 10 | tombe sur une maison et la détruit |
| Nuage | 20 | descend et pleut sur le chariot |
| Cyclone | 50 | descend en lacets ; deux tirs pour l'abattre |

- Chaque ennemi abattu charge la batterie d'un cran ; à huit, la foudre vide toute une colonne.
- Les ennemis arrivent en vol, par escadrilles de quatre, puis décrochent du front en virant, seuls ou à plusieurs. Abattus en vol, ils rapportent le double.
- Un front sur quatre est une accalmie : seize cerfs-volants inoffensifs traversent le ciel. Dix points chacun, dix de plus à la fin, 500 pour un sans-faute.
- Une goutte ou un choc coûte une vie. La partie finit sans vie ou sans maison.
- Front dissipé : 50 points par maison debout, et une maison rebâtie. Quatre formes de front tournent, de plus en plus vite.
- Le record est perdu à l'extinction.

## Documentation

[Architecture](docs/ARCHITECTURE.md) · [Plan agile](docs/AGILE_PLAN.md) · [Décision : un jeu original](docs/adr/0001-jeu-original.md)

## Licence

EUPL-1.2, © bmarty. L'assembleur, les sous-programmes d'écran et le coeur d'émulation viennent de Phosquale ; ils sont lus dans son dossier.
