SQ GALAGA for the Apollo 7 Squale - version @VERSION@ (beta)

  sqgalaga.rom   cartridge image, starts by itself
  sqgalaga.wav   tape: type E at the monitor prompt "*", then play (2 minutes)
  sqgalaga.imd   floppy disk, single density, boots by itself (D at "*");
                 keeps the best scores and your keys

Emulator (Phosquale, package "phosquale" of this repository):
  ./phosquale --rom libre -c sqgalaga.rom
  ./phosquale --rom libre -t sqgalaga.wav --turbo-tape      then type E
  ./phosquale --rom libre --disk sqgalaga.imd

Menu:    up and down to choose, space to confirm. JOUER starts the game,
         TOUCHES changes the keys, AIDE is the help page.
Keys:    left and right arrows to move, space to shoot, P to pause,
         Esc twice to give up. Joystick 1 works too.
Goal:    clear each formation. Enemies shot in flight are worth double.
         A boss can capture your ship: shoot that boss to get it back and
         fight with two ships. Stages 3, 7, 11... are harmless bonus stages.

Tested in the emulator only, never on a real Squale.

Galaga is a game by Namco (1981) and remains the property of its owners. This
clone has its own code, drawings and music. Program by Benedicte Marty (2026).
Title picture drawn by Gemini (Google), then copied dot by dot.
Licence: EUPL 1.2 (LICENSE.txt).
Sources: https://github.com/benedictemarty/SqGalaga
