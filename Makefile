# SPDX-License-Identifier: EUPL-1.2
# make | make run | make run-cassette | make run-disquette | make -j8 tests | make clean
# la copie réservée à Tourmente si elle existe, sinon le dossier habituel
PHOSQUALE ?= $(firstword $(wildcard ../Phosquale-tourmente) ../Phosquale)
CC ?= cc
CFLAGS ?= -O2 -g
override CFLAGS += -std=c11 -D_DEFAULT_SOURCE -Wall -Wextra -I$(PHOSQUALE)/include -MMD -MP
B := build
# coeur de l'émulateur, compilé ici
COEUR := systeme machine bootrom cpu/m6809 video/ef9365 audio/ay8910 io/pia6821 io/keyboard io/acia6850 storage/tape storage/disk storage/state io/modem io/printer io/png io/wd1770 debug/disasm debug/debug config ui/menu
COEURO := $(COEUR:%=$(B)/phosquale/%.o) $(B)/phosquale/moniteur.o
LIBS := $(B)/depart.inc $(B)/sprites.inc $(B)/outils.inc

.PHONY: all run run-cassette run-disquette tests test_regles test_capture test_defis test_ambiance test_joueur test_cassette test_limites test_menu test_disquette dist test_paquet clean
all: $(B)/tourmente.rom $(B)/tourmente.wav $(B)/tourmente.imd
$(B)/%.inc: $(PHOSQUALE)/exemples/%.inc
	@mkdir -p $(B)
	cp $< $@
$(B)/asmram: $(PHOSQUALE)/tools/asmram.c $(PHOSQUALE)/tools/asm6809.c
	@mkdir -p $(B)
	$(CC) -O2 -w -o $@ $<
$(B)/sprites: $(PHOSQUALE)/tools/sprites.c
	@mkdir -p $(B)
	$(CC) -O2 -w -o $@ $< -lm
$(B)/cassette: $(PHOSQUALE)/tools/cassette.c $(PHOSQUALE)/src/storage/tape.c
	@mkdir -p $(B)
	$(CC) $(CFLAGS) -o $@ $^ -lm
$(B)/tourmente.inc: src/tourmente.txt $(B)/sprites
	$(B)/sprites $< $@
# l'illustration : 60 lignes de 128 points doublés, complétées en noir pour l'outil, qui attend un carré
$(B)/titre: $(PHOSQUALE)/tools/titre.c
	@mkdir -p $(B)
	$(CC) -O2 -w -o $@ $<
$(B)/titre.fcb: src/titre.txt $(B)/titre
	awk '{ print } END { while (NR + n++ < 128) { s = sprintf("%128s", ""); gsub(/ /, "7", s); print s } }' $< > $(B)/titre.txt
	$(B)/titre $(B)/titre.bin $(B)/titre.inc $(B)/titre.txt
	od -An -v -tx1 $(B)/titre.bin | sed 's/ \(..\)/,$$\1/g; s/^,/        FCB /' > $@
# deux morceaux : le programme en C100, les données en 4000 ; la cartouche les met bout à bout, la cassette les range elle-même
adr = $$(( 0x$$(awk '$$1 == "$(1)" { print $$2 }' $(B)/tourmente.sym) ))
$(B)/tourmente.rom: src/tourmente.asm $(B)/tourmente.inc $(B)/titre.fcb $(LIBS) $(B)/asmram
	$(B)/asmram $< $(B)/tourmente.bin -r 0 DFFF -z programme C100 DFFF -z données 4000 BDFF -s $(B)/tourmente.sym -L $(B)/tourmente.lst
	tail -c +$$(( 0xC100 + 1 )) $(B)/tourmente.bin | head -c $$(( $(call adr,fin) - 0xC100 )) > $(B)/programme.bin
	tail -c +$$(( 0x4000 + 1 )) $(B)/tourmente.bin | head -c $$(( $(call adr,loin_fin) - 0x4000 )) > $(B)/donnees.bin
	cat $(B)/programme.bin $(B)/donnees.bin > $@
$(B)/tourmente.wav: $(B)/tourmente.rom $(B)/cassette
	$(B)/cassette creer $@ -l $$(awk '$$1 == "jeu" { print $$2 }' $(B)/tourmente.sym) $(B)/donnees.bin@4000 $(B)/programme.bin@C100

# la disquette démarre seule ; SQGALAGA.CMD se lance aussi depuis un DOS ; SQGALAGA.DAT garde les scores
$(B)/disque: $(PHOSQUALE)/tools/disque.c
	@mkdir -p $(B)
	$(CC) -O2 -w -o $@ $<
$(B)/amorce.bin: $(PHOSQUALE)/dos/amorce.asm $(PHOSQUALE)/dos/equ.inc $(B)/asmram
	$(B)/asmram $< $@ -r C100 C1FF -z amorce C100 C1FF
$(B)/SQGALAGA.CMD: src/disquette.asm $(B)/tourmente.rom
	awk '$$1 == "jeu_d" { print "lance EQU $$" $$2 }' $(B)/tourmente.sym > $(B)/disquette.equ
	for n in programme donnees; do od -An -v -tx1 $(B)/$$n.bin | sed 's/ \(..\)/,$$\1/g; s/^,/        FCB /' > $(B)/$$n.fcb; done
	$(B)/asmram $< $@ -l 1000 -z programme 1000 3FFF -z données 4000 BDFF
$(B)/vierge.dat:
	@mkdir -p $(B)
	{ printf 'SQGTOP1 '; head -c 244 /dev/zero; } > $@
disquette = $(B)/disque creer $(1) -n SQGALAGA -v 1 -s && $(B)/disque ajouter $(1) -b $(B)/SQGALAGA.CMD SQGALAGA.CMD && \
	$(B)/disque ajouter $(1) -b $(2) SQGALAGA.DAT && $(B)/disque amorce $(1) $(B)/amorce.bin SQGALAGA.CMD && $(B)/disque controler $(1)
$(B)/tourmente.imd: $(B)/SQGALAGA.CMD $(B)/vierge.dat $(B)/amorce.bin $(B)/disque
	$(call disquette,$@,$(B)/vierge.dat)
# la disquette de l'utilisateur : refaite quand le jeu change, en reprenant ses scores
disquettes/sqgalaga.imd: $(B)/tourmente.imd
	@mkdir -p disquettes
	cp $(B)/vierge.dat $(B)/scores.dat
	if [ -f $@ ]; then $(B)/disque extraire $@ SQGALAGA.DAT $(B)/scores.dat; fi
	$(call disquette,$(B)/nouvelle.imd,$(B)/scores.dat)
	mv $(B)/nouvelle.imd $@

run: $(B)/tourmente.rom
	$(PHOSQUALE)/phosquale --rom libre -c $< $(ARGS)
run-cassette: $(B)/tourmente.wav
	$(PHOSQUALE)/phosquale --rom libre -t $< --turbo-tape --type-keys e $(ARGS)
run-disquette: disquettes/sqgalaga.imd
	$(PHOSQUALE)/phosquale --rom libre --disk $< $(ARGS)

$(PHOSQUALE)/build/moniteur.c:
	$(MAKE) -C $(PHOSQUALE) build/moniteur.c
$(B)/phosquale/moniteur.o: $(PHOSQUALE)/build/moniteur.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c -o $@ $<
$(B)/phosquale/%.o: $(PHOSQUALE)/src/%.c
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c -o $@ $<
$(B)/test_tourmente: tests/test_tourmente.c $(COEURO)
	$(CC) $(CFLAGS) -I$(PHOSQUALE)/tests -o $@ $^ -lm -lpthread
# neuf parties indépendantes : make -j8 tests les lance ensemble
tests: test_regles test_capture test_defis test_ambiance test_joueur test_cassette test_limites test_menu test_disquette
test_regles test_capture test_defis test_ambiance test_joueur test_cassette test_limites test_menu test_disquette: test_%: $(B)/test_tourmente $(B)/tourmente.rom $(B)/tourmente.wav $(B)/tourmente.imd
	$< $(B)/tourmente.rom $(B)/tourmente.sym $(B)/tourmente.wav $* $(B)/tourmente.imd
# dossier pour le catalogue Prophet, build/paquet/galaga-squale, et sa jaquette
VERSION := $(shell cat VERSION)
D := $(B)/paquet/galaga-squale
dist: all
	rm -rf $(B)/paquet && mkdir -p $(D)
	for e in rom wav imd; do cp $(B)/tourmente.$$e $(D)/sqgalaga.$$e; done
	cp LICENSE $(D)/LICENSE.txt
	for f in README.txt desc.yaml; do sed 's/@VERSION@/$(VERSION)/g;s/@DATE@/'$$(date +%F)'/' paquet/$$f > $(D)/$$f; done
	python3 paquet/couverture.py $(D).png "SQ GALAGA" "Arcade shooter for the Squale" paquet/galaga.png paquet/squale.png 10 200
test_paquet: dist
	sh tests/test_paquet.sh $(PHOSQUALE)/phosquale $(D)
clean:
	rm -rf $(B)
-include $(shell find $(B) -name '*.d' 2>/dev/null)
