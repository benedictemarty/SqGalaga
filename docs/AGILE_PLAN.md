# Plan agile

## Terminé, pour toute histoire

Construction sans avertissement, `make tests` réussi, documentation et journal à jour, un commit par incrément.

## Sprint 1, version 0.1.0 (2026-12-29) : terminé

| Histoire | État |
|---|---|
| US-01 Je dirige le chariot et je tire | fait |
| US-02 Trois ennemis attaquent chacun à leur façon | fait |
| US-03 Je défends un village | fait |
| US-04 Je charge et je déclenche la foudre | fait |
| US-05 Les fronts se suivent, de plus en plus vite | fait |
| US-06 Je charge le jeu par cartouche ou par cassette | fait |

## Sprint 2, version 0.2.0 (2026-12-29) : terminé

| Histoire | État |
|---|---|
| US-07 Pause et abandon au clavier | fait |
| US-08 Musique de titre | fait, composition originale |

## Sprint 3, version 0.3.0 (2026-12-29) : terminé

| Histoire | État |
|---|---|
| US-11 Les ennemis arrivent en vol, par escadrilles | fait |
| US-12 Ils décrochent en virant, seuls ou à plusieurs, et valent double en vol | fait |
| US-13 Je joue une manche bonus tous les quatre fronts | fait |

## Sprint 4, version 0.4.0 (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-14 Le chariot devient un vaisseau spatial (fighter) | fait |
| US-15 Les ennemis deviennent des aliens : Boss Galaga, papillon, abeille | fait |
| US-16 Le fond passe au vide spatial : plus de maisons ni de sol, la vie seule décide | fait |
| US-17 Les textes deviennent spatiaux : STAGE, CHALLENGING STAGE, etc. | fait |
| US-18 Compteur de vies (petits vaisseaux en bas à gauche) remplace la batterie | fait |
| US-19 Drapeaux de stage en bas à droite | fait |

## Sprint 5, version 0.5.0 (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-20 32 ennemis en grille Galaga : 4 Boss, 8 papillons, 20 abeilles | fait |
| US-21 La formation est une grille statique, plus de balancement | fait |
| US-22 Les ennemis tirent des bombes ciblées pendant les piqués | fait |
| US-23 Trajectoires d'arrivée : 8 escadrilles de 4, trajectoires avec miroir | fait |
| US-24 Le Boss emmène 2 escortes (papillons) quand il pique | fait |

## Sprint 6, version 0.6.0 (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-25 Le Boss capture le fighter avec un rayon tracteur | fait |
| US-26 Abattre un Boss capteur libère le vaisseau : double fighter | fait |
| US-27 Tirer sur son propre vaisseau capturé le détruit | fait en 0.6.1 (inopérant en 0.6.0) |
| US-28 Le double fighter est plus large : double puissance, plus vulnérable | fait en 0.6.1 (pas plus vulnérable en 0.6.0) |

## Correctifs, version 0.6.1 (2026-12-30) : terminé

| Correctif | État |
|---|---|
| Le rayon est un cône lancé de haut ; il s'efface, même si son boss est abattu | fait |
| Un rayon ne dérègle plus les autres ennemis ni leurs contacts | fait |
| Le double ne laisse plus de trace et tient dans l'écran | fait |
| Le boss part avec deux papillons, jamais avec un autre boss | fait |
| Suite de tests `capture` | fait |

## Place et cadence, version 0.6.2 (2026-12-30) : terminé

| Travail | État |
|---|---|
| Variables en page 0, données en 4000 : 3 463 octets libres pour le programme, au lieu de 185 | fait |
| Images manquées sous 10 % | fait : 5 %, au lieu de 13 % |
| Tests : mémoire sale à l'allumage, partie lancée depuis la cassette, front intact après un vol | fait |

## Sprint 7, version 0.7.0 (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-29 Challenging Stage aux stages 3, 7, 11, 15… : 40 ennemis chorégraphiés sans tirer | fait |
| US-30 Écran de résultat : NUMBER OF HITS, HIT RATIO, bonus par palier | fait |
| US-31 Scoring fidèle : abeille 50/100, papillon 80/160, Boss 150/400 | fait, et 800 ou 1600 avec escortes |
| US-32 Tableau des scores TOP 5 avec saisie d'initiales | fait |

## Sprint 8, version 0.8.0 : polish et son (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-33 Sons fidèles dans les limites de l'AY-8910 | fait : effets originaux, non comparés à la borne |
| US-34 Musique de titre dans le style Galaga | fait : composition originale |
| US-35 Étoiles défilantes en arrière-plan (ou fixes si le CPU manque) | fait ; arrêtées à partir de huit ennemis en vol |
| US-36 Écran GAME OVER puis retour au titre, insertion dans le TOP 5 | fait en 0.7.0 ; air de fin ajouté |

## Correctif, version 0.8.1 (2026-12-30) : terminé

| Correctif | État |
|---|---|
| Un sifflement descendant par piqué, plus long et plus fort, au lieu de la sirène répétée | fait ; à juger à l'oreille |

## Sprint 9, version 0.9.0 : disquette et tests finaux (2026-12-30) : terminé

| Histoire | État |
|---|---|
| US-09 Version sur disquette | fait : démarre seule, ou depuis SQDOS |
| US-37 Record et TOP 5 sauvegardés sur disquette | fait |
| US-38 Tests complets sur émulateur : toutes les mécaniques | fait : suites `limites` et `disquette`, couverture mesurée |

## Sprint 10, version 0.10.0 : titre et touches (2026-12-31) : terminé

| Histoire | État |
|---|---|
| US-40 Un écran titre illustré, avec un menu : jouer, touches, scores, aide | fait ; illustration de Gemini, relevée point par point |
| US-41 Je choisis mes touches : gauche, droite, tir, pause, abandon | fait ; gardées sur la disquette |

## Sprint 11, version 0.11.0 : déroulement d'une borne (2026-12-31) : terminé

| Histoire | État |
|---|---|
| US-42 Le titre est un écran à part, sans menu ; le menu vient ensuite | fait |
| US-43 Un écran de crédits | fait |
| US-44 Sans joueur, le jeu fait sa démonstration | fait |
| US-45 Un paquet pour le catalogue Prophet, fiche galaga-squale | fait |

## Sprint 12, version 1.0.0 : vrai Squale

| Histoire | État |
|---|---|
| US-10 Essai sur un vrai Squale | à faire |
| US-39 Ajustements de timing et de jouabilité sur matériel réel | à faire |
