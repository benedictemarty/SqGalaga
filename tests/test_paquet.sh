#!/bin/sh
# Paquet du catalogue (make dist) : fiche remplie, et la cartouche, la cassette et la disquette du paquet lancent le jeu
P=$1; D=$2; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; F=0
rate() { echo "ÉCHEC paquet : $1"; F=1; }
grep -l '@' "$D/desc.yaml" "$D/README.txt" && rate "champ non rempli"
grep -q '^platform: squale$' "$D/desc.yaml" || rate "plateforme"
for f in LICENSE.txt README.txt desc.yaml sqgalaga.rom sqgalaga.wav sqgalaga.imd; do [ -s "$D/$f" ] || rate "$f absent"; done
"$P" --no-config -n -f 10500 --rom libre -t "$D/sqgalaga.wav" --type-keys E --screenshot "$T/titre.ppm" >/dev/null 2>&1
cp "$D/sqgalaga.imd" "$T/"
"$P" --no-config -n -f 2700 --rom libre --disk "$T/sqgalaga.imd" --screenshot "$T/disque.ppm" >/dev/null 2>&1
"$P" --no-config -n -f 200 --rom libre -c "$D/sqgalaga.rom" --screenshot "$T/cartouche.ppm" >/dev/null 2>&1
"$P" --no-config -n -f 400 --rom libre --screenshot "$T/vide.ppm" >/dev/null 2>&1
for f in titre disque cartouche; do python3 -I -c "
import sys
b, v = (open(f, 'rb').read()[-196608:] for f in sys.argv[1:])
sys.exit(0 if b != v and len({b[i:i+3] for i in range(0, len(b), 3)}) >= 5 else 1)" "$T/$f.ppm" "$T/vide.ppm" || rate "le jeu ne démarre pas ($f)"; done
[ $F = 0 ] && cp "$T/titre.ppm" "$T/disque.ppm" "$T/cartouche.ppm" "$D/../" && echo "paquet : OK"
exit $F
