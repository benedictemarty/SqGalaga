; SPDX-License-Identifier: EUPL-1.2
; SQ GALAGA, clone de Galaga pour le Squale d'Apollo 7 (6809, 1984).
; ---------- réglages ----------
NENN    EQU 32                  ; ennemis d'un front : 4 boss, 8 papillons, 20 abeilles
NDEF    EQU 40                  ; ennemis d'un défi : cinq vagues de huit
NTOP    EQU 5
NETO    EQU 16                  ; étoiles
NTIR    EQU 2
NGOU    EQU 4
NECL    EQU 3
YJOU    EQU 36                  ; haut du fighter
YRAY    EQU 100                 ; haut du boss qui lance son rayon
TRAY    EQU 40                  ; durée du rayon, en pas de deux images
DREP    EQU $0400               ; disquette : secteur du répertoire, puis secteur des scores
DSEC    EQU $0500
DTOU    EQU DSEC+4+8+NTOP*6+1    ; les touches, après le tableau et sa somme
DPIQ    EQU 64                  ; durée du sifflement d'un piqué, en images
LDBL    EQU 16                  ; écart entre les deux vaisseaux du double

; un ennemi : état (0 mort, 1 attend, 2 en place, 3 attaque, 4 revient, 5 suit une trajectoire), sorte, place, place tracée (y nul : pas tracé), place dans le front, minuterie, cible, coups à prendre
E_ETAT  EQU 0
E_TYPE  EQU 1
E_X     EQU 2
E_Y     EQU 3
E_OX    EQU 4
E_OY    EQU 5
E_HX    EQU 6
E_HY    EQU 7
E_T     EQU 8
E_CIB   EQU 9
E_V     EQU 10
E_N     EQU 11                  ; trajectoire : pas restants, morceau en cours, miroir, état ensuite
E_P     EQU 12
E_M     EQU 14
E_S     EQU 15
E_L     EQU 16

; ---------- variables : en page 0, l'adressage court les rend plus rapides ----------
        ORG 0
record  RMB NTOP*6              ; tableau : score sur trois octets, initiales ; le premier est le record
hasard  RMB 1
vies    RMB 1
mus_n   RMB 1
mus_t   RMB 1
mus_v   RMB 3
score   RMB 3
front   RMB 1
vivants RMB 1
touche_j RMB 1
jx      RMB 1
appui   RMB 1
tic     RMB 1
cadence RMB 1
delai   RMB 1
delai_g RMB 1
npique  RMB 1
arrivent RMB 1
escorte RMB 1
abattus RMB 1
nenn    RMB 1                   ; NENN, ou NDEF pendant un défi
vague   RMB 5                   ; défi : ennemis encore à abattre dans chaque vague
tires   RMB 2                   ; tirs partis, tirs au but
buts    RMB 2
nbv     RMB 2
nesc    RMB 1
tir_x   RMB 1
page    RMB 1                   ; écran du titre qui attend : 1 menu, 2 scores, 3 mode d'emploi, 4 touches, 5 titre, 6 crédits ; 0 : aucun
auto    RMB 1                   ; non nul : personne n'a rien demandé, les écrans s'enchaînent
demo_f  RMB 1                   ; non nul : démonstration
dem_x   RMB 1
dem_d   RMB 1
dem_e   RMB 1
voir    RMB 1                   ; non nul : le titre montre d'abord les scores
att     RMB 2                   ; images depuis la dernière action
tou_p   RMB 1                   ; touches tenues à l'image d'avant
men_c   RMB 1
lis_d   RMB 2                   ; liste affichée, ligne choisie, hauteur de la ligne écrite
lis_c   RMB 1
lis_y   RMB 1
ill_x   RMB 1
ill_n   RMB 1
tch     RMB 10                  ; touches choisies : gauche, droite, tir, pause, abandon
chg     RMB 1                   ; elles ont changé
nom_k   RMB 1
nom_c   RMB 2                   ; nom d'une lettre, fini par 0
sau_m   RMB 2
sa_p    RMB 2                   ; saisie : place dans le tableau, lettre, répétition
sa_n    RMB 1
sa_t    RMB 1
ligne   RMB 17
reste   RMB 1
change  RMB 1
taille  RMB 1
s_tir   RMB 1
s_bruit RMB 1
s_eff   RMB 2                   ; effet en cours sur la troisième voie, 0 : aucun
s_pas   RMB 1
s_piq   RMB 1                   ; images de sifflement restantes
eto_y   RMB NETO
capte   RMB 2
doublef RMB 1
ray_cpt RMB 1
pris    RMB 1                   ; le fighter vient d'être capturé
ray_b   RMB 2
tir_t   RMB NTIR*2
gou_t   RMB NGOU*2
ecl_t   RMB NECL*3
ennemis RMB NDEF*E_L
surdisk  RMB 1                   ; non nul : lancé d'une disquette, les scores s'y gardent
dis_ps   RMB 2                   ; piste et secteur des scores
var_fin

        INCLUDE "../build/depart.inc"

; la cartouche commence ici et recopie le second morceau, qui suit le premier
debut   LDX #loin
deb_l   LDA CARTE
        STA ,X+
        CMPX #loin_fin
        BNE deb_l
; la cassette, qui range elle-même les deux morceaux, commence ici
jeu     CLRB
        BRA jeu_0
; et la disquette ici
jeu_d   LDB #1
jeu_0   ORCC #$50
        CLRA
        TFR A,DP
        LDS #$BF00
        LDX #0
jeu_v   CLR ,X+
        CMPX #var_fin
        BNE jeu_v
        STB surdisk
        LDX #top_def
        LDY #record
jeu_t   LDA ,X+
        STA ,Y+
        CMPY #record+NTOP*6
        BNE jeu_t
        JSR tch_def
        JSR charge
        LDX #eto_y
        LDA #44
jeu_e   STA ,X+
        ADDA #11
        CMPX #eto_y+NETO
        BNE jeu_e
        LDA #73
        STA hasard
        JSR prepare

; ---------- titre, menu, démonstration ----------
; sans joueur, tout s'enchaîne : titre, crédits, scores, démonstration ; une touche mène au menu
titre   JSR silence
        JSR mus_deb
        CLR men_c
        LDA #1
        STA auto
        TST voir                ; un score vient d'entrer au tableau : on le montre d'abord
        LBNE scores
        JSR neuf
        BSR enseigne
        JSR illustre
        LDA #$11
        STA taille
        LDA #BLANC
        STA couleur
        LDX #t_r
        LDA #84
        LDB #24
        JSR texte
        LDX #record
        LDA #126
        LDB #24
        JSR nombre
        LDA #$21
        STA taille
        LDA #5
        JSR pret
tit_l   JSR navig
        INC hasard
        BITA #T_TIR
        BNE menu
        LDA att+1
        ANDA #31
        BNE tit_1
        LDA #JAUNE              ; l'invitation clignote
        LDB att+1
        BITB #32
        BNE tit_c
        LDA #NOIR
tit_c   STA couleur
        LDX #t_invit
        LDA #20
        LDB #62
        JSR texte
tit_1   LDD att
        CMPD #600
        BNE tit_l
        LBRA credits
enseigne LDA #$33
        STA taille
        LDX #t_titre
        LDA #48
        LDB #229
        JMP texte
menu    JSR neuf
        BSR enseigne
        LDY #men_d              ; une escadrille sous le titre
men_e   LDD ,Y++
        LDX ,Y++
        JSR sprite
        CMPY #men_df
        BNE men_e
        LDA #$11
        STA taille
        LDA #VERT
        STA couleur
        LDX #t_choix
        LDA #17
        LDB #16
        JSR texte
        LDX #l_menu
        LDA men_c
        JSR liste
        LDA #1
        JSR pret
men_l   JSR navig
        INC hasard
        BITA #T_TIR
        BNE men_v
        JSR monte
        LDA #1
        STA auto
        LDD att
        CMPD #750               ; quinze secondes sans rien
        BNE men_l
        LBRA credits
men_v   CLR auto                ; un écran demandé reste affiché
        LDA lis_c
        STA men_c
        BEQ partie
        DECA
        LBEQ config
        DECA
        LBEQ scores
        DECA
        LBEQ aide
        LBRA credits

; la démonstration : une partie que « pilote » joue, trois vies ou quarante-cinq secondes
demo    JSR partie_0
        LDA #1
        STA demo_f
        LDD #0
        STD att
        BRA nouveau
; une touche pendant la démonstration : BNE ensuite
veut    TST demo_f
        BEQ veu_r
        JSR cherche
        BNE veu_r
        LDA #14
        STA AYREG
        LDA AYVAL
        COMA
        ANDA #$8F
veu_r   RTS
dem_f   JSR silence
        JSR mus_deb
        CLR men_c
        LBRA menu

; ---------- partie ----------
partie  BSR partie_0
        BRA nouveau
partie_0 CLR page
        CLR demo_f
        CLR score
        CLR score+1
        CLR score+2
        CLR front
        CLR capte
        CLR capte+1
        CLR doublef
        CLR tires
        CLR tires+1
        CLR buts
        CLR buts+1
        LDA #3
        STA vies
        RTS

nouveau JSR forme
        TST demo_f
        BNE reprend
        JSR annonce
reprend JSR decor
        TST demo_f
        BEQ rep_1
        LDA #JAUNE
        STA couleur
        LDX #t_demo
        LDA #29
        LDB #238
        JSR texte
rep_1
        LDA #$2A
        TFR A,B
        LDA #7
        JSR son

boucle  JSR trame
        INC tic
        JSR etoiles
        JSR joueur
        JSR tirs
        JSR rang
        JSR piques
        JSR gouttes
        JSR eclats
        JSR attaque
        JSR affiche
        JSR bruits
        TST demo_f
        BEQ bou_1
        JSR veut
        LBNE dem_f
        LDD att
        ADDD #1
        STD att
        CMPD #2250
        LBEQ titre
        BRA bou_2
bou_1   JSR commande
        TSTA
        LBNE pause
bou_2
        LDA touche_j
        LBNE blesse
        LDA vivants
        LBNE boucle
        LDA front
        ANDA #3
        CMPA #2
        LBEQ prime

; front dissipé : stage suivant
        INC front
        LBNE nouveau
        DEC front
        LBRA nouveau

; fin d'un défi : cent points de plus par ennemi touché, ou 10 000 pour un sans-faute
prime   JSR silence
        LDA #$22
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_prime
        LDA #62
        LDB #150
        JSR texte
        LDB abattus
        JSR bcd
        LDU #ligne
        JSR deux_c
        LDD #$3000              ; « 00 » viendra après, pour le bonus en centaines
        STD 1,U
        CLR ,U
        LDX #ligne
        LDA #170
        LDB #150
        JSR texte
        LDA #JAUNE
        STA couleur
        LDA abattus
        CMPA #NDEF
        BEQ pri_s
        LDB abattus
        BEQ pri_f
        JSR bcd
        CLRB
        JSR ptsd
        LDA #'0
        STA ligne+2
        LDX #t_bonus
        LDA #62
        LDB #115
        JSR texte
        LDX #ligne
        LDA #158
        LDB #115
        JSR texte
        BRA pri_f
pri_s   LDD #$5000
        JSR ptsd
        LDD #$5000
        JSR ptsd
        LDX #t_sans
        LDA #20
        LDB #115
        JSR texte
pri_f   LDA #$11
        STA taille
        JSR affiche
        LDY #air_f
        LDA abattus
        CMPA #NDEF
        BNE pri_a
        LDY #air_s
pri_a   JSR ann_n
        LDB #66
pri_t   JSR trame
        DECB
        BNE pri_t
        INC front
        LBNE nouveau
        DEC front
        LBRA nouveau

blesse  CLR touche_j
        CLR npique
        CLR arrivent
        CLR ray_cpt
        CLR s_pas
        CLR s_piq
        LDX #eff_mort
        TST pris
        BEQ blesse2
        CLR pris
        LDX #eff_pris
blesse2 STX s_eff
        LDX #eclat
        LDA jx
        LDB #YJOU
        JSR sprite
        TST doublef
        BEQ blesse0
        CLR doublef
        ADDA #LDBL
        JSR sprite
blesse0
        LDA #15
        STA s_bruit
        LDB #40
blesse1 JSR trame
        PSHS B
        JSR bruits
        JSR veut
        PULS B
        LBNE dem_f
        DECB
        BNE blesse1
        DEC vies
        BEQ perdu
        JSR rappel
        LBRA reprend

perdu   TST demo_f
        LBNE titre
        JSR silence
        JSR efface
        LDA #$22
        STA taille
        LDA #ROUGE
        STA couleur
        LDX #t_perdu
        LDA #74
        LDB #170
        JSR texte
        LDA #$11
        STA taille
        LDA #BLANC
        STA couleur
        LDX #t_bilan
        LDA #74
        LDB #130
        JSR texte
        LDX #t_buts
        LDA #74
        LDB #110
        JSR texte
        LDX #t_prec
        LDA #74
        LDB #90
        JSR texte
        LDX #t_scor
        LDA #74
        LDB #60
        JSR texte
        LDD tires
        BSR bilan
        LDB #130
        JSR texte
        LDD buts
        BSR bilan
        LDB #110
        JSR texte
        BSR rapport
        BSR bilan
        LDB #90
        JSR texte
        LDX #score
        LDA #146
        LDB #60
        JSR nombre
        LDY #air_p
        JSR ann_n
        LDB #137
perdu_p JSR trame
        DECB
        BNE perdu_p
        JSR classe
        LBRA titre

; D en quatre chiffres dans « ligne » ; rend le texte dans X et sa colonne dans A
bilan   CMPD #9999
        BLS bil_1
        LDD #9999
bil_1   STD nbv
        LDX #ligne
        LDY #dix
bil_c   LDB #'0
        STB ,X
bil_s   LDD nbv
        SUBD ,Y
        BLO bil_n
        STD nbv
        INC ,X
        BRA bil_s
bil_n   LEAX 1,X
        LEAY 2,Y
        CMPY #dix+8
        BNE bil_c
        CLR ,X
        LDX #ligne-1
        LDB #3                  ; pas de zéros devant
bil_z   LEAX 1,X
        LDA ,X
        CMPA #'0
        BNE bil_f
        LDA #32
        STA ,X
        DECB
        BNE bil_z
bil_f   LDX #ligne
        LDA #158
        RTS

; tirs au but pour cent tirs, dans D ; les deux nombres sont d'abord ramenés sous 512
rapport LDD tires
        BEQ rap_r
rap_1   CMPD #512
        BLO rap_2
        LSR tires
        ROR tires+1
        LSR buts
        ROR buts+1
        LDD tires
        BRA rap_1
rap_2   LDA buts+1
        LDB #100
        MUL
        TST buts
        BEQ rap_3
        ADDA #100
rap_3   LDX #0
rap_4   SUBD tires
        BLO rap_5
        LEAX 1,X
        BRA rap_4
rap_5   TFR X,D
rap_r   RTS

; ---------- meilleurs scores ----------
; si le score entre au tableau : il s'y range et le joueur signe
classe  LDY #record
        LDB #NTOP
cla_l   LDX score
        CMPX ,Y
        BHI cla_i
        BLO cla_n
        LDA score+2
        CMPA 2,Y
        BHI cla_i
cla_n   LEAY 6,Y
        DECB
        BNE cla_l
        RTS
cla_i   STY sa_p
        LDX #record+NTOP*6-6
cla_d   CMPX sa_p
        BEQ cla_p
        LDD -6,X
        STD ,X
        LDD -4,X
        STD 2,X
        LDD -2,X
        STD 4,X
        LEAX -6,X
        BRA cla_d
cla_p   LDD score
        STD ,Y
        LDA score+2
        LDB #'A
        STD 2,Y
        LDA #'A
        STD 4,Y
        LDA #1                  ; le titre montrera d'abord le tableau
        STA voir
; trois initiales : gauche et droite changent la lettre, tir la valide
        JSR efface
        LDA #$22
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_ini
        LDA #50
        LDB #190
        JSR texte
        LDA #$11
        STA taille
        LDA #VERT
        STA couleur
        LDX #t_inh
        LDA #23
        LDB #50
        JSR texte
        CLR sa_n
sai_b   LDA #JAUNE
        BSR lettre
sai_r   JSR trame
        JSR touches
        BITA #T_TIR
        BNE sai_r
sai_l   JSR trame
        JSR touches
        BITA #T_TIR
        BNE sai_v
        ANDA #T_GAUCHE+T_DROITE
        BNE sai_t
        CLR sa_t
        BRA sai_l
sai_t   TST sa_t
        BEQ sai_c
        DEC sa_t
        BRA sai_l
sai_c   LDB #8
        STB sa_t
        BSR sai_x
        LDB ,X
        BITA #T_GAUCHE
        BNE sai_g
        INCB
        CMPB #'Z
        BLS sai_o
        LDB #'A
        BRA sai_o
sai_g   DECB
        CMPB #'A
        BHS sai_o
        LDB #'Z
sai_o   STB ,X
        LDA #JAUNE
        BSR lettre
        BRA sai_l
sai_v   LDA #BLANC
        BSR lettre
        INC sa_n
        LDA sa_n
        CMPA #3
        BNE sai_b
        JMP sauve
sai_x   LDX sa_p
        LEAX 3,X
        LDB sa_n
        ABX
        RTS
; la lettre en cours, couleur A, sur un pavé noir
lettre  STA couleur
        BSR sai_x
        LDA sa_n
        LDB #40
        MUL
        ADDB #78
        JSR attente
        CLR XH
        STB XL
        LDA #110
        STA YL
        LDA #$44
        STA CSIZE
        LDA #NOIR
        STA REG1
        LDA #$0A
        STA EF
        JSR attente
        CLR XH
        STB XL
        LDA couleur
        STA REG1
        LDA ,X
        STA EF
        RTS

; ---------- scores sur disquette ----------
; Le fichier SQGALAGA.DAT tient en un secteur : lien et numéro (4 octets), dis_sig, le tableau, une somme, les touches, une somme.
; Appels du moniteur, A = piste, B = secteur, X = mémoire : SWI 14 lit, 15 écrit, 16 relit ; 11 change de densité. BEQ ensuite : réussi.

; au lancement : le tableau de la disquette, s'il est bon ; sinon celui du programme reste
charge  TST surdisk
        BEQ cha_r
        JSR dis_ou
        BNE cha_r
        JSR dis_lit
        BNE cha_r
        JSR dis_bon
        BNE cha_r
        JSR somme
        CMPA ,X
        BNE cha_r
        LDX #DSEC+4+8
        LDU #record
cha_l   LDA ,X+
        STA ,U+
        CMPU #record+NTOP*6
        BNE cha_l
        JSR som_c               ; les touches aussi, si elles y sont : un fichier d'avant 0.10.0 n'en a pas
        CMPA ,X
        BNE cha_r
        LDX #DTOU
        LDU #tch
cha_t   LDA ,X+
        STA ,U+
        CMPU #tch+10
        BNE cha_t
cha_r   RTS

; après la saisie des initiales. Le fichier est cherché à chaque fois : la disquette a pu changer
sauve   LDX #t_rate
; au retour des touches, X = le message d'échec
sauve_x STX sau_m
        TST surdisk
        BEQ cha_r
        LDA #$11
        STA taille
        LDA #VERT
        STA couleur
        LDX #t_sauve
        LDA #98
        LDB #30
        JSR texte
        JSR dis_ou
        BNE sau_e
        JSR dis_lit
        BNE sau_n               ; secteur abîmé, par une coupure par exemple : récrit
        JSR dis_bon
        BNE sau_e               ; le fichier d'un autre programme : on n'y touche pas
sau_n   LDX #DSEC
        LDD #0
sau_z   STD ,X++
        CMPX #DSEC+256
        BNE sau_z
        LDD #1
        STD DSEC+2
        LDX #DSEC+4
        LDU #dis_sig
sau_s   LDA ,U+
        STA ,X+
        CMPX #DSEC+4+8
        BNE sau_s
        LDU #record
sau_c   LDA ,U+
        STA ,X+
        CMPU #record+NTOP*6
        BNE sau_c
        BSR somme
        STA ,X
        LDX #DTOU
        LDU #tch
sau_k   LDA ,U+
        STA ,X+
        CMPU #tch+10
        BNE sau_k
        BSR som_c
        STA ,X
        LDD dis_ps
        LDX #DSEC
        SWI
        FCB $15
        BNE sau_e
        SWI
        FCB $16
        LBEQ cha_r
sau_e   LDA #ROUGE
        STA couleur
        LDX sau_m
        LDA #68
        LDB #14
        JSR texte
        LDB #120
sau_t   JSR trame
        DECB
        BNE sau_t
        RTS

; A = somme du tableau rangé dans DSEC, X = l'octet qui la suit ; jamais juste sur un secteur de zéros
somme   LDX #DSEC+4+8
        LDA #$A5
som_l   ADDA ,X+
        CMPX #DSEC+4+8+NTOP*6
        BNE som_l
        RTS

; la même pour les touches
som_c   LDX #DTOU
        LDA #$5A
som_d   ADDA ,X+
        CMPX #DTOU+10
        BNE som_d
        RTS

; BEQ ensuite : DSEC porte bien la marque du jeu
dis_bon LDX #DSEC+4
        LDU #dis_sig
bon_l   LDA ,U+
        CMPA ,X+
        BNE bon_r
        CMPX #DSEC+4+8
        BNE bon_l
bon_r   RTS

; lit les scores dans DSEC, dans une densité puis dans l'autre ; après deux échecs, la densité est celle d'avant
dis_lit BSR lit_1
        BEQ bon_r
        BSR densite
        BSR lit_1
        BEQ bon_r
        BSR densite
        LDA #1
        RTS
lit_1   LDD dis_ps
        LDX #DSEC
        SWI
        FCB $14
        RTS
densite CLRA
        CLRB
        SWI
        FCB $11
        RTS

; cherche SQGALAGA.DAT au répertoire ; BEQ ensuite : trouvé, dis_ps = sa place
dis_ou  LDD #5                  ; piste 0, secteur 5
        LDY #64                 ; secteurs au plus : un répertoire abîmé peut boucler
ou_s    LDX #DREP
        SWI
        FCB $14
        BNE ou_r
        LDX #DREP+16
ou_f    LDA ,X
        BEQ ou_n
        PSHS X
        LDU #dis_nom
ou_c    LDA ,U+
        CMPA ,X+
        BNE ou_a
        CMPU #dis_nom+11
        BNE ou_c
        PULS X
        LDD 17,X
        CMPD #1                 ; un seul secteur, sinon ce n'est pas le nôtre
        BNE ou_r
        LDD 13,X
        STD dis_ps
        CLRA
ou_r    RTS
ou_a    PULS X
        LEAX 24,X
        CMPX #DREP+256
        BNE ou_f
        LEAY -1,Y
        BEQ ou_n
        LDD DREP
        BNE ou_s
ou_n    LDA #1
        RTS

; ---------- écrans du titre ----------
; « page » dit lequel attend le joueur : 1 menu, 2 scores, 3 mode d'emploi, 4 touches, 5 titre, 6 crédits ; 0 : tracé en cours, ou partie
neuf    CLR page
        LDA #CYAN
        STA couleur
        JMP efface
pret    STA page
        LDA #$FF                ; les touches déjà tenues ne comptent pas
        STA tou_p
        LDD #0
        STD att
        RTS
; une image de menu ; rend dans A les touches qui viennent d'être enfoncées : flèches, espace et manette, quels que soient les réglages
navig   JSR trame
        JSR musique
        LDD att
        ADDD #1
        STD att
        JSR touches
        TFR A,B
        COM tou_p
        ANDA tou_p
        STB tou_p
        RTS

; l'illustration, quatre lignes doubles par image pour ne pas gêner la musique. Suites de points : couleur, longueur - 1 ; 15 : elle est dans l'octet suivant
illustre LDU #image+2
        LDB #225
ill_t   PSHS B,U
        JSR trame
        JSR musique
        PULS B,U
        LDA #4
        STA reste
ill_r   CLR ill_x
ill_p   LDA ,U+
        PSHS A
        ANDA #15
        CMPA #15
        BNE ill_1
        LDA ,U+
ill_1   STA ill_n
        PULS A
        LSRA
        LSRA
        LSRA
        LSRA
        CMPA #7
        BEQ ill_s
        ORA #$40
        BSR ill_l
        DECB
        BSR ill_l
        INCB
ill_s   LDA ill_x
        ADDA ill_n
        INCA
        STA ill_x
        BNE ill_p
        SUBB #2
        CMPU #image_f
        BEQ ill_f
        DEC reste
        BNE ill_r
        BRA ill_t
ill_f   RTS
ill_l   JSR attente
        STA REG1
        CLR XH
        CLR DELTAY
        PSHS A
        LDA ill_x
        STA XL
        STB YL
        LDA ill_n
        STA DELTAX
        LDA #$18
        STA EF
        PULS A,PC

; liste à choisir : X = nombre de lignes, x, y de la première, écart, taille, puis les textes ; A = ligne choisie
liste   STX lis_d
        STA lis_c
        LDB ,X
lis_t   DECB
        PSHS B
        LDA #BLANC
        BSR lis_1
        PULS B
        TSTB
        BNE lis_t
lis_j   LDB lis_c
        LDA #JAUNE
        BSR lis_1
        LDA #JAUNE
; la flèche devant la dernière ligne écrite, couleur A
fleche  STA couleur
        LDX #t_fle
        LDU lis_d
        LDA 1,U
        SUBA #16
        LDB lis_y
        JMP texte
; ligne B, couleur A
lis_1   STA couleur
        BSR lis_h
        LDU lis_d
        LDA 4,U
        STA taille
        ASLB
        ADDB #5
        LDX B,U
        LDA 1,U
        LDB lis_y
        JMP texte
; lis_y = hauteur de la ligne B ; garde B
lis_h   PSHS B
        LDX lis_d
        LDA 3,X
        MUL
        NEGB
        ADDB 2,X
        STB lis_y
        PULS B,PC
; haut et bas, lus dans A, changent la ligne choisie, en boucle
monte   LDX lis_d
        LDB lis_c
        BITA #T_HAUT
        BNE mon_h
        BITA #T_BAS
        BEQ mon_r
        INCB
        CMPB ,X
        BNE mon_c
        CLRB
        BRA mon_c
mon_h   TSTB
        BNE mon_1
        LDB ,X
mon_1   DECB
mon_c   PSHS B
        LDB lis_c
        LDA #BLANC
        BSR lis_1
        LDA #NOIR
        BSR fleche
        PULS B
        STB lis_c
        BSR lis_j
        LDD #0
        STD att
mon_r   RTS

; meilleurs scores : retour au menu par tir, ou après dix secondes
scores  JSR neuf
        CLR voir
        LDA #$22
        STA taille
        LDX #t_top
        LDA #32
        LDB #215
        JSR texte
        LDA #$11
        STA taille
        LDB #1
sco_l   PSHS B
        LDA #24
        MUL
        NEGB
        ADDB #195
        STB nesc
        LDB ,S
        BSR sco_1
        PULS B
        INCB
        CMPB #NTOP+1
        BNE sco_l
        BSR retit
        LDA #2
        BSR attends
        LBNE menu
        LBRA demo
; écran A affiché : attend tir (BNE ensuite) ou, si tout s'enchaîne, dix secondes (BEQ)
attends JSR pret
ate_l   JSR navig
        INC hasard
        BITA #T_TIR
        BNE ate_r
        TST auto
        BEQ ate_l
        LDD att
        CMPD #500
        BNE ate_l
        CLRA
ate_r   RTS
retit   LDA #VERT
        STA couleur
        LDX #t_ret
        LDA #83
        LDB #24
        JMP texte
sco_1   LDA #BLANC
        CMPB #1
        BNE feu_b
        LDA #JAUNE
feu_b   STA couleur
        LDU #ligne
        TFR B,A
        ADDA #'0
        STA ,U+
        DECB
        LDA #6
        MUL
        LDX #record
        ABX
        LDA #32
        STA ,U+
        STA ,U+
        LDA 3,X
        STA ,U+
        LDD 4,X
        STD ,U++
        LDA #32
        STA ,U+
        STA ,U+
        LDA ,X
        BSR deux_c
        LDA 1,X
        BSR deux_c
        LDA 2,X
        BSR deux_c
        CLR ,U
        LDX #ligne
        LDA #80
        LDB nesc
        JMP texte
; les deux chiffres de A vers U
deux_c  PSHS A
        LSRA
        LSRA
        LSRA
        LSRA
        ADDA #'0
        STA ,U+
        PULS A
        ANDA #15
        ADDA #'0
        STA ,U+
        RTS
; B, moins de cent, en décimal dans A
bcd     CLRA
        TSTB
        BEQ bcd_r
bcd_l   ADDA #1
        DAA
        DECB
        BNE bcd_l
bcd_r   RTS

; mode d'emploi, crédits
aide    JSR neuf
        LDX #t_aide
        LDA #50
        LDY #aid_t
        BSR feuille
        LDA #3
        JSR attends
        LBRA menu
credits JSR neuf
        LDX #t_cred
        LDA #86
        LDY #cre_t
        BSR feuille
        LDA #6
        JSR attends
        LBNE menu
        LBRA scores
; titre X à la colonne A, puis les lignes de la table Y, finie par une couleur nulle
feuille LDB #$22
        STB taille
        LDB #215
        JSR texte
        LDA #$11
        STA taille
        TFR Y,X
aid_l   LDA ,X
        STA couleur
        PSHS X
        LDD 1,X
        LDX 3,X
        JSR texte
        LDX ,S
        LDB 2,X
        LDX 5,X
        BEQ aid_n
        ADDB #10
        LDA #60
        JSR sprite
aid_n   PULS X
        LEAX 7,X
        TST ,X
        BNE aid_l
        JMP retit

; ---------- configuration des touches ----------
; tch : cinq touches de deux octets, la ligne à mettre dans CLAVA et le bit à lire dans CLAVB
config  JSR neuf
        CLR chg
        LDA #$22
        STA taille
        LDX #t_prime
        LDA #86
        LDB #215
        JSR texte
        LDA #$11
        STA taille
        LDA #VERT
        STA couleur
        LDX #t_con1
        LDA #17
        LDB #64
        JSR texte
        LDX #t_con2
        LDA #38
        LDB #50
        JSR texte
        LDX #l_touche
        CLRA
        JSR liste
        LDA #BLANC
        JSR noms
        LDA #4
        JSR pret
con_l   JSR navig
        BITA #T_TIR
        BNE con_v
        JSR monte
        BRA con_l
con_v   LDB lis_c
        CMPB #5
        BLO changer
        BEQ con_d
        TST chg                 ; retour : sur disquette, les touches sont gardées
        LBEQ menu
        CLR page
        JSR silence
        LDX #t_ratt
        JSR sauve_x
        LBRA menu
con_d   LDA #NOIR
        JSR noms
        BSR tch_def
        LDA #1
        STA chg
        LDA #BLANC
        JSR noms
        BRA con_l
; les touches d'origine
tch_def LDX #def_t
        LDU #tch
def_l   LDD ,X++
        STD ,U++
        CMPU #tch+10
        BNE def_l
        RTS
; attend une touche pour la ligne choisie ; si elle servait ailleurs, les deux s'échangent. Tir de la manette : rien ne change
changer LDB lis_c
        LDA #NOIR
        STA nom_k
        JSR nom_1
        LDA #ROUGE
        BSR appuyez
cha_1   JSR trame
        JSR musique
        BSR cherche
        BNE cha_1
        JSR touches
        TSTA
        BNE cha_1
cha_2   JSR trame
        JSR musique
        BSR cherche
        BNE cha_3
        LDA #14
        STA AYREG
        LDA AYVAL
        BMI cha_2
        BRA cha_f
cha_3   STD nbv
        BSR nom
        BEQ cha_2               ; place sans touche connue
        LDA #NOIR
        JSR noms
        LDX #tch
        LDB lis_c
        ASLB
        ABX
        LDU ,X
        LDY #tch
cha_e   LDD ,Y
        CMPD nbv
        BNE cha_n
        STU ,Y
cha_n   LEAY 2,Y
        CMPY #tch+10
        BNE cha_e
        LDD nbv
        STD ,X
        LDA #1
        STA chg
cha_f   LDA #NOIR
        BSR appuyez
        LDA #BLANC
        BSR noms
        LDA #$FF
        STA tou_p
        LBRA con_l
appuyez STA couleur
        LDB lis_c
        JSR lis_h
        LDX #t_appu
        LDA #164
        LDB lis_y
        JMP texte

; une touche enfoncée, en deux octets dans D ; BEQ ensuite : aucune
cherche LDA #$FD
che_l   STA CLAVA
        LDB CLAVB
        COMB
        BNE che_t
        ORCC #1
        ROLA
        BCS che_l
        CLRB
        RTS
che_t   PSHS B
        NEGB
        ANDB ,S+                ; une seule, s'il y en a plusieurs
        RTS

; X = nom de la touche D ; BEQ ensuite : elle n'en a pas
nom     LDX #clv_n-8
        COMA
nom_a   LEAX 8,X
        LSRA
        BCC nom_a
        LEAX -1,X
nom_b   LEAX 1,X
        LSRB
        BCC nom_b
        LDB ,X
        CMPB #9
        BHS nom_s
        TSTB
        BEQ nom_r
        DECB
        LDA #7
        MUL
        LDX #clv_l
        ABX
        BRA nom_o
nom_s   LDX #nom_c
        STB ,X
nom_o   LDA #1
nom_r   RTS

; les cinq noms, couleur A
noms    STA nom_k
        LDB #4
nom_l   PSHS B
        BSR nom_1
        PULS B
        DECB
        BPL nom_l
        RTS
nom_1   JSR lis_h
        ASLB
        LDX #tch
        ABX
        LDD ,X
        BSR nom
        LDA nom_k
        STA couleur
        LDA #$21
        STA taille
        LDA #164
        LDB lis_y
        JMP texte

; la démonstration : mêmes réponses que « manie ». Fuir une bombe ou un ennemi proche, sinon viser le plus proche en largeur ; tirer toujours
pilote  LDA jx
        ADDA #8
        STA dem_x
        LDX #gou_t
pil_b   LDB 1,X
        BEQ pil_n
        CMPB #100
        BHI pil_n
        LDA ,X
        SUBA dem_x
        ADDA #13
        CMPA #26
        BHS pil_n
        SUBA #13
        BRA pil_f
pil_n   LEAX 2,X
        CMPX #gou_t+NGOU*2
        BNE pil_b
        LDA tic                 ; les ennemis, une image sur quatre
        ANDA #3
        BNE pil_r
        CLR dem_d
        LDA #255
        STA dem_e
        LDX #ennemis
pil_l   LDA ,X
        CMPA #2
        BLO pil_s
        BEQ pil_v
        LDB E_Y,X
        CMPB #95
        BHI pil_v
        LDA E_X,X
        ADDA #8
        SUBA dem_x
        ADDA #28
        CMPA #56
        BHS pil_v
        SUBA #28
        BRA pil_f
pil_v   LDA E_X,X
        ADDA #8
        LDB #T_DROITE
        SUBA dem_x
        BHS pil_1
        NEGA
        LDB #T_GAUCHE
pil_1   CMPA dem_e
        BHS pil_s
        STA dem_e
        CMPA #3
        BHI pil_2
        CLRB
pil_2   STB dem_d
pil_s   LEAX E_L,X
        CMPX #ennemis+NENN*E_L
        BNE pil_l
pil_r   LDA dem_d
        ORA #T_TIR
        RTS
; danger à A points : on s'en écarte, sauf contre un bord
pil_f   LDB #T_GAUCHE
        TSTA
        BPL pil_3
        LDB #T_DROITE
pil_3   LDA jx
        CMPA #8
        BHS pil_4
        LDB #T_DROITE
pil_4   CMPA #230
        BLO pil_5
        LDB #T_GAUCHE
pil_5   STB dem_d
        BRA pil_r

; en jeu : gauche, droite et tir dans A, d'après les touches choisies ou la manette 1
manie   TST demo_f
        LBNE pilote
        CLRB
        LDA tch
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA tch+1
        BEQ man_1
        LDB #T_GAUCHE
man_1   LDA tch+2
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA tch+3
        BEQ man_2
        ORB #T_DROITE
man_2   LDA tch+4
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA tch+5
        BEQ man_3
        ORB #T_TIR
man_3   LDA #14
        STA AYREG
        LDA AYVAL
        COMA
        BITA #2
        BEQ man_4
        ORB #T_GAUCHE
man_4   BITA #1
        BEQ man_5
        ORB #T_DROITE
man_5   TSTA
        BPL man_6
        ORB #T_TIR
man_6   TFR B,A
        RTS

; ---------- pause et abandon ----------
pause   JSR silence
        LDA #JAUNE
        BSR pau_m
        BSR lache
pau_l   JSR trame
        BSR commande
        TSTA
        BEQ pau_l
        BITA #2
        BNE abandon
        BSR lache
        LDA #NOIR
        BSR pau_m
        LDD #$072A
        JSR son
        LBRA boucle
abandon BSR lache
        JSR classe
        LBRA titre
pau_m   STA couleur
        LDX #t_pause
        LDA #4
        LDB #238
        JSR texte
        LDD tch+6
        JSR nom
        JSR ecris1
        LDX #t_pau2
        JSR ecris1
        LDD tch+8
        JSR nom
        JSR ecris1
        LDX #t_pau3
        JMP ecris1
lache   JSR trame
        BSR commande
        TSTA
        BNE lache
        RTS
; touches de pause (1) et d'abandon (2), dans A
commande LDA tch+6
        STA CLAVA
        LDB CLAVB
        COMB
        ANDB tch+7
        BEQ com_1
        LDB #1
com_1   LDA tch+8
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA tch+9
        BEQ com_2
        LDA #2
com_2   PSHS B
        ORA ,S+
        RTS

; ---------- mise en place ----------
; grille fixe de 32 ennemis, types lus dans la table
forme   LDA #NENN
        LDB front
        ANDB #3
        CMPB #2
        BNE forme_n
        LDA #NDEF
forme_n STA nenn
        LDD #$0808
        STD vague
        STD vague+2
        STB vague+4
        LDY #ennemis
        LDU #grille
        CLRB
        STB vivants
forme_l LDA #1
        STA E_ETAT,Y
        CLR E_OY,Y
        CLR E_CIB,Y
        JSR route
        LDA ,U+
        STA E_HX,Y
        LDA ,U+
        STA E_HY,Y
        LDA E_TYPE,Y            ; défi : allure donnée par « route »
        LDB nenn
        CMPB #NDEF
        BEQ forme_3
        LDA ,U
forme_3 LEAU 1,U
        STA E_TYPE,Y
        CMPA #2
        BEQ forme_2
        LDA #1
forme_2 STA E_V,Y
        LEAY E_L,Y
        INC vivants
        LDB vivants
        CMPB nenn
        BNE forme_l
        CLR abattus
        CLR touche_j
        LDA #117
        STA jx
        RTS

; trajectoire d'arrivée de l'ennemi numéro B, par escadrilles de quatre
route   PSHS B,X
        LDA nenn
        CMPA #NDEF
        BEQ defi
        ANDB #3
        LDA #5
        MUL
        STB E_T,Y
        LDB ,S
        LSRB
        LSRB
        PSHS B
        LDA #30
        MUL
        ADDB E_T,Y
        STB E_T,Y
        LDB front
        ANDB #3
        ASLB
        ASLB
        ASLB
        ADDB ,S+
        LDX #routes
        ABX
        LDB ,X
        CLR E_M,Y
        LSRB
        BCC rou_1
        INC E_M,Y
        BRA rou_1
; défi : la vague donne la trajectoire et l'allure ; sa seconde moitié vole en miroir, ou à la suite si le bit 7 est mis
defi    ANDB #3
        LDA #5
        MUL
        STB E_T,Y
        LDA ,S
        LSRA
        LSRA
        LSRA
        PSHS A
        LDB #55
        MUL
        ADDB E_T,Y
        STB E_T,Y
        LDA front
        LSRA
        LSRA
        ANDA #3
        LDB #10
        MUL
        ADDB ,S
        ADDB ,S+
        LDX #defis
        ABX
        LDA 1,X
        STA E_TYPE,Y
        LDB ,X
        LDA ,S
        BITA #4
        BEQ def_1
        TSTB
        BMI def_s
        EORB #1
        BRA def_1
def_s   LDA E_T,Y
        ADDA #20
        STA E_T,Y
def_1   ANDB #$7F
        CLR E_M,Y
        LSRB
        BCC rou_1
        INC E_M,Y
rou_1   ASLB
        ASLB
        LDX #vols
        ABX
        LDD ,X
        TST E_M,Y
        BEQ rou_2
        NEGA
        ADDA #240
rou_2   STD E_X,Y
        LDD 2,X
        STD E_P,Y
        CLR E_N,Y
        LDB nenn
        LDA #4
        CMPB #NDEF
        BNE rou_3
        CLRA
rou_3   STA E_S,Y
        PULS B,X,PC

rappel  LDY #ennemis
        LDB nenn
rappel1 LDA E_ETAT,Y
        CMPA #3
        BLO rappel2
        LDA #2
        STA E_ETAT,Y
rappel2 LEAY E_L,Y
        DECB
        BNE rappel1
        RTS

annonce JSR silence
        JSR efface
        LDA front
        INCA
        BNE ann_d0
        DECA                    ; stage 256 : reste à 99
ann_d0  LDB #'0
ann_d   CMPA #10
        BLO ann_u
        SUBA #10
        INCB
        CMPB #'9
        BLO ann_d
ann_u   CMPA #9
        BLS ann_v
        LDA #9
ann_v   ADDA #'0
        STB t_stage+6
        STA t_stage+7
        LDA #$22
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_stage
        LDA front
        ANDA #3
        CMPA #2
        BNE ann_x
        LDX #t_calme
ann_x   LDA #80
        LDB #130
        JSR texte
        LDA #$11
        STA taille
        LDY #air
        LDA nenn
        CMPA #NDEF
        BNE ann_n
        LDY #air_d
; joue l'air Y sur la première voie, neuf images par note
ann_n   LDX ,Y++
        BEQ ann_f
        LDB #11
        JSR note
        LDB #9
ann_t   JSR trame
        DECB
        BNE ann_t
        BRA ann_n
ann_f   JMP silence

decor   JSR efface
        LDA #$11
        STA taille
        CLRA
        LDX #tir_t
        LDB #NTIR*2+NGOU*2+NECL*3
decor_v STA ,X+
        DECB
        BNE decor_v
        STA cadence
        STA s_tir
        STA s_bruit
        STA s_eff
        STA s_eff+1
        STA s_pas
        STA s_piq
        STA ray_cpt
        STA ray_b
        STA ray_b+1
        LDY #ennemis
        LDB nenn
decor_e CLR E_OY,Y
        LEAY E_L,Y
        DECB
        BNE decor_e
        LDA #90
        STA delai
        STA delai_g
        LDX #fighter
        LDA jx
        LDB #YJOU
        JSR sprite
        JSR aff_vies
        JSR aff_draps
        LDA #BLANC
        STA couleur
        LDX #t_haut
        LDA #4
        LDB #246
        JSR texte
        LDX #record
        LDA #122
        LDB #246
        JSR nombre
        LDA #1
        STA change
        RTS

; ---------- étoiles ----------
; quatre par image, chacune descend dans un couloir vide entre deux colonnes du front, sans troubler ses dessins
etoiles LDA npique              ; ciel chargé : elles s'arrêtent, les ennemis passent d'abord
        CMPA #8
        BHS eto_r
        LDA tic
        ANDA #3
        ASLA
        ASLA
        LDX #eto_y
        LEAX A,X
        LDY #eto_x
        LEAY A,Y
        LDA #4
        STA reste
eto_l   LDB ,X
        LDA #NOIR
        BSR point
        SUBB NETO,Y
        CMPB #40
        BHS eto_1
        LDB #232
eto_1   STB ,X+
        LDA 2*NETO,Y
        BSR point
        LEAY 1,Y
        DEC reste
        BNE eto_l
eto_r   RTS
point   JSR attente
        STA REG1
        CLR XH
        LDA ,Y
        STA XL
        STB YL
        LDA #$80
        STA EF
        RTS

; ---------- fighter ----------
joueur  LDA touche_j
        LBNE jou_r
        JSR manie
        STA appui
        LDB #YJOU
        BITA #T_GAUCHE
        BEQ jou_d
        LDA jx
        CMPA #3
        BLS jou_t
        SUBA #3
        STA jx
        LDX #fighter_g1
        JSR sprite
        TST doublef
        BEQ jou_t
        ADDA #LDBL
        JSR sprite
        BRA jou_t
jou_d   BITA #T_DROITE
        BEQ jou_t
        LDA jx
        TST doublef
        BEQ jou_d1
        ADDA #LDBL
jou_d1  CMPA #237
        BHS jou_t
        LDA jx
        ADDA #3
        STA jx
        LDX #fighter_g0
        TST doublef
        BEQ jou_d3
        ADDA #LDBL              ; celui de droite d'abord : son effacement déborde sur l'autre
        JSR sprite
        LDA jx
jou_d3  JSR sprite
jou_t   LDA tic
        ANDA #3
        BNE jou_f
        LDA jx
        LDB #YJOU
        LDX #fighter
        JSR sprite
        TST doublef
        BEQ jou_f
        ADDA #LDBL
        JSR sprite
jou_f   LDA cadence
        BEQ jou_p
        DEC cadence
        BRA jou_e
jou_p   LDA appui
        BITA #T_TIR
        BEQ jou_e
        LDX #tir_t
        LDB #NTIR
jou_c   TST 1,X
        BEQ jou_n
        LEAX 2,X
        DECB
        BNE jou_c
        BRA jou_e
jou_n   BSR jou_x
        LDA jx
        ADDA #7
        LDB #YJOU+7
        STD ,X
        LDX #tir
        JSR sprite
        LDA #9
        STA cadence
        STA s_tir
        LDA doublef
        BEQ jou_e
        LDX #tir_t
        LDB #NTIR
jou_d2  TST 1,X
        BEQ jou_n2
        LEAX 2,X
        DECB
        BNE jou_d2
        BRA jou_e
jou_n2  BSR jou_x
        LDA jx
        ADDA #LDBL+7
        LDB #YJOU+7
        STD ,X
        LDX #tir
        JSR sprite
jou_e   RTS
jou_r   RTS
jou_x   PSHS X
        LDX tires
        LEAX 1,X
        STX tires
        PULS X,PC

; ---------- tirs du fighter ----------
tirs    LDU #tir_t
        LDB #NTIR
tirs_l  PSHS B
        LDB 1,U
        LBEQ tirs_s
        ADDB #6
        CMPB #238
        LBHS tirs_f
        STB 1,U
        LDA ,U
        LDX #tir_g0
        JSR sprite
        INCA
        STA tir_x
        LDY #ennemis
        LDB nenn                ; quatre ennemis par tour : la colonne d'abord, qui en écarte presque tous
        LSRB
        LSRB
        STB reste
tirs_e  LDA tir_x
        SUBA E_X+0,Y
        CMPA #17
        BHS tir_c1
        JSR cogne
        LBCS tirs_s
tir_c1  LDA tir_x
        SUBA E_X+16,Y
        CMPA #17
        BHS tir_c2
        LEAY 16,Y
        JSR cogne
        LBCS tirs_s
        LEAY -16,Y
tir_c2  LDA tir_x
        SUBA E_X+32,Y
        CMPA #17
        BHS tir_c3
        LEAY 32,Y
        JSR cogne
        LBCS tirs_s
        LEAY -32,Y
tir_c3  LDA tir_x
        SUBA E_X+48,Y
        CMPA #17
        BHS tir_c4
        LEAY 48,Y
        JSR cogne
        LBCS tirs_s
        LEAY -48,Y
tir_c4  LEAY 4*E_L,Y
        DEC reste
        BNE tirs_e
        LDD capte
        BEQ tirs_s
        TFR D,Y
        BSR cap_pos
        PSHS D
        LDA ,U
        INCA
        SUBA ,S+
        PULS B
        CMPA #17
        BHS tirs_s
        ADDB #6
        SUBB 1,U
        CMPB #24
        BHS tirs_s
        LDD ,U
        CLR 1,U
        LDX #tir_e
        JSR sprite
        BSR cap_e
        BSR cap_pos
        JSR boum
        LDX #eff_perd
        JSR effet
        LDA #11
        STA s_bruit
        BRA tirs_s
tirs_f  LDD ,U
        CLR 1,U
        LDX #tir_e
        JSR sprite
tirs_s  PULS B
        LEAU 2,U
        DECB
        LBNE tirs_l
        RTS

; place du captif : au-dessus et à droite du boss Y, pour qu'un tir puisse passer entre deux boss
cap_pos LDD E_HX,Y
        ADDA #11
        ADDB #14
        RTS
; le captif du boss Y disparaît
cap_e   BSR cap_pos
        LDX #captif_e
        CLR capte
        CLR capte+1
        JMP sprite

; le tir U est dans la colonne de l'ennemi Y ; retenue mise s'il le touche
cogne   LDA E_ETAT,Y
        CMPA #2
        BLO cog_n
        LDA E_Y,Y
        ADDA #6
        SUBA 1,U
        CMPA #24
        BHS cog_n
        LDD ,U
        CLR 1,U
        LDX #tir_e
        JSR sprite
        LDX buts
        LEAX 1,X
        STX buts
        DEC E_V,Y
        BNE cog_b
        BSR tue
        BRA cog_o
cog_b   LDX #eff_boss
        BSR effet
cog_o   ORCC #1
        RTS
cog_n   ANDCC #$FE
        RTS

; lance l'effet X
effet   STX s_eff
        CLR s_pas
        RTS

; l'ennemi Y disparaît : points, éclat
tue     LDA E_ETAT,Y
        CLR E_ETAT,Y
        DEC vivants
        INC abattus
        CLRB
        CMPA #3
        BLO tue_p
        LDB #2                  ; en vol
tue_p   PSHS B
        LDB E_TYPE,Y
        ASLB
        LDX #eff_tue
        ABX
        LDX ,X
        BSR effet
        PULS B
        LDA E_TYPE,Y
        CMPA #2
        BEQ tue_boss
        BHI tue_d
        ASLA
        ASLA
        PSHS A
        ADDB ,S+
        LDX #valeurs
tue_a   ABX
        LDD ,X
        JSR ptsd
        LBRA tue_v
; défi : cent points, et une prime si toute la vague est abattue
tue_d   TFR Y,D
        SUBD #ennemis
        ASLB
        ROLA
        LDX #vague
        TFR A,B
        ABX
        DEC ,X
        BNE tue_d1
        LDB front
        LSRB
        LSRB
        CMPB #6
        BLS tue_d2
        LDB #6
tue_d2  LDX #eff_lib
        JSR effet
        LDX #paliers
        ABX
        LDA ,X
        CLRB
        JSR ptsd
tue_d1  LDD #$0100
        JSR ptsd
        BRA tue_v
tue_boss PSHS B
        CMPY capte
        BNE tue_bn
        JSR cap_e
        LDX #eff_lib
        JSR effet
        LDA #1
        STA doublef
        LDA jx
        CMPA #237-LDBL
        BLS tue_bn
        LDB #YJOU
        LDX #fighter_e
        JSR sprite
        LDA #237-LDBL
        STA jx
tue_bn  PULS B
        LDX #val_boss
        TSTB
        BEQ tue_a
        CLR nesc                ; en vol, il vaut plus si ses escortes plongent encore
        TFR Y,D
        ORB #1
        LDX #ennemis+4*E_L      ; les huit papillons
        LDA #8
        STA reste
tue_x   LDA E_ETAT,X
        CMPA #3
        BEQ tue_y
        CMPA #5
        BNE tue_z
tue_y   CMPB E_CIB,X
        BNE tue_z
        INC nesc
tue_z   LEAX E_L,X
        DEC reste
        BNE tue_x
        LDB nesc
        INCB
        ASLB
        LDX #val_boss
        LBRA tue_a
tue_v   LDA #11
        STA s_bruit
        CMPY ray_b
        BNE tue_r
        JSR ray_off
tue_r   JSR efface_e
        LDD E_X,Y
; éclat en D
boum    PSHS D
        LDX #ecl_t
        LDB #NECL
tue_l   TST 2,X
        BEQ tue_e
        LEAX 3,X
        DECB
        BNE tue_l
        PULS D,PC
tue_e   LDA #9
        STA 2,X
        PULS D
        STD ,X
        LDX #eclat
        JMP sprite

eclats  LDU #ecl_t
        LDB #NECL
        STB reste
ecls_l  LDA 2,U
        BEQ ecls_s
        DEC 2,U
        BNE ecls_s
        LDD ,U
        LDX #bloc_e
        JSR sprite
ecls_s  LEAU 3,U
        DEC reste
        BNE ecls_l
        RTS

; ---------- ennemis ----------
trace_e LDD E_OX,Y
        TSTB
        BEQ tra_n
        CMPD E_X,Y
        BEQ tra_n
        BSR efface_e
tra_n   LDB E_TYPE,Y
        ASLB
        LDX #dessins
        LDX B,X
        LDD E_X,Y
        STD E_OX,Y
        JMP sprite
efface_e LDB E_OY,Y
        BEQ eff_r
        LDX #bloc_e
        LDD E_OX,Y
        CLR E_OY,Y
        JMP sprite
eff_r   RTS

; le front : grille fixe, huit groupes de quatre retracés en tournant
rang    LDA tic
        ANDA #7
        LDB #4*E_L
        MUL
        LDY #ennemis
        LEAY D,Y
        LDB #4
rang_l  PSHS B
        LDA E_ETAT,Y
        CMPA #2
        BNE rang_s
        LDD E_HX,Y
        STD E_X,Y
        BSR trace_e
rang_s  PULS B
        LEAY E_L,Y
        DECB
        BNE rang_l
        LDA tic
        ANDA #7
        BNE rang_r
        LDD capte
        BEQ rang_r
        TFR D,Y
        JSR cap_pos
        LDX #captif
        JSR sprite
rang_r  RTS

; ceux qui volent : une image sur deux, par moitiés
piques  CLR npique
        CLR arrivent
        LDY #ennemis
        LDB nenn
piq_l   PSHS B
        LDA E_ETAT,Y
        BEQ piq_s
        CMPA #2
        BEQ piq_s
        CMPA #1
        BEQ piq_a
        INC npique
        CMPA #5
        BNE piq_p
        LDA E_S,Y
        CMPA #3
        BEQ piq_p
piq_a   INC arrivent
piq_p   LDA tic
        EORA ,S
        ANDA #1
        BNE piq_s
        BSR pas
piq_s   PULS B
        LEAY E_L,Y
        DECB
        BNE piq_l
        RTS

pas     LDA E_ETAT,Y
        CMPA #1
        BNE pas_4
        LDA E_T,Y
        BEQ pas_d
        DEC E_T,Y
        RTS
pas_d   LDA #5
        STA E_ETAT,Y
        RTS
pas_4   CMPA #4
        LBNE pas_5
        JSR retour
        LDA E_ETAT,Y
        CMPA #4
        BNE pas_t
        JSR retour
pas_t   JMP trace_e
pas_5   CMPA #5
        BNE pas_3
        JSR suit
        LDA E_ETAT,Y
        BNE pas_t
        RTS
pas_3   INC E_T,Y
        LDB E_TYPE,Y
        ASLB
        LDX #allures
        JSR [B,X]
        LDA E_ETAT,Y
        CMPA #3
        BNE pas_r
        LDA E_T,Y
        CMPA #3
        BNE pas_c
        JSR pleut
pas_c   JSR trace_e
        LDA E_Y,Y
        CMPA #YJOU+11
        BHI pas_r
        LDA E_X,Y
        SUBA jx
        BHS pas_b
        NEGA
        BRA pas_d1
pas_b   TST doublef
        BEQ pas_d1
        SUBA #LDBL
        BLO pas_x
pas_d1  CMPA #12
        BHS pas_r
pas_x   INC touche_j
pas_r   RTS

suit    LDX E_P,Y
        LDA E_N,Y
        BNE sui_1
        LDA ,X
        BEQ sui_f
        STA E_N,Y
sui_1   LDA 1,X
        TST E_M,Y
        BEQ sui_2
        NEGA
sui_2   ADDA E_X,Y
        STA E_X,Y
        LDA 2,X
        ADDA E_Y,Y
        STA E_Y,Y
        DEC E_N,Y
        BNE sui_r
        LEAX 3,X
        STX E_P,Y
sui_r   RTS
sui_f   CLR E_T,Y
        LDA E_S,Y
        STA E_ETAT,Y
        BNE sui_r
        DEC vivants
        JMP efface_e

; retour vers la place dans le front, par pas de deux
retour  LDA E_HX,Y
        LDB E_X,Y
        BSR vers
        STB E_X,Y
        STA reste
        LDA E_HY,Y
        LDB E_Y,Y
        BSR vers
        STB E_Y,Y
        ORA reste
        BNE ret_r
        LDA #2
        STA E_ETAT,Y
ret_r   RTS
vers    PSHS A
        CMPB ,S
        BEQ vers_o
        BLO vers_p
        SUBB #2
        CMPB ,S
        BHS vers_n
        BRA vers_a
vers_p  ADDB #2
        CMPB ,S
        BLS vers_n
vers_a  LDB ,S
vers_n  LDA #1
        STA ,S
        PULS A,PC
vers_o  CLR ,S
        PULS A,PC

; abeille : vise le joueur en plongeant
v_abeille LDA E_CIB,Y
        LDB E_X,Y
        JSR vers
        STB E_X,Y
        LDA E_Y,Y
        SUBA #4
        STA E_Y,Y
        CMPA #YJOU
        BHS v_r
        JSR efface_e
        LDA #236
        STA E_Y,Y
        INC E_ETAT,Y
        RTS

; papillon : suit le fighter en plongeant
v_papillon LDA jx
        LDB E_X,Y
        JSR vers
        LDA jx
        JSR vers
        STB E_X,Y
        LDA E_Y,Y
        SUBA #2
        STA E_Y,Y
        LDA E_T,Y
        ANDA #15
        CMPA #10
        BNE v_1
        JSR pleut
v_1     LDA E_Y,Y
        CMPA #100
        BHI v_r
        INC E_ETAT,Y
v_r     RTS

; boss : descend en larges lacets, rayon tracteur
v_boss  CMPY ray_b
        BEQ v_ray
        LDA E_T,Y
        BITA #8
        BNE v_bg
        LDA E_X,Y
        CMPA #234
        BHS v_bd
        ADDA #6
        BRA v_bx
v_bg    LDA E_X,Y
        CMPA #6
        BLO v_bd
        SUBA #6
v_bx    STA E_X,Y
v_bd    LDA E_Y,Y
        SUBA #4
        STA E_Y,Y
        CMPA #YJOU
        BLO v_bw
        LDA #YRAY               ; à cette hauteur, une fois sur deux : rayon
        SUBA E_Y,Y
        CMPA #4
        BHS v_rr
        LDD capte
        BNE v_rr
        LDD ray_b
        BNE v_rr
        LDA doublef
        BNE v_rr
        LDA E_V,Y
        CMPA #2
        BNE v_rr
        LDA E_X,Y               ; le bas du rayon tient dans l'écran
        SUBA #8
        CMPA #217
        BHS v_rr
        JSR alea
        LSRA
        BCS v_rr
        STY ray_b
        LDA #YRAY
        STA E_Y,Y
        LDA #TRAY
        STA ray_cpt
v_rr    RTS
v_bw    JSR efface_e
        LDA #236
        STA E_Y,Y
        INC E_ETAT,Y
        RTS

; rayon : quatre tranches qui descendent, sont retracées en tournant, puis remontent
v_ray   LDX #rayons
        LDA ray_cpt
        DEC ray_cpt
        CMPA #5
        BLO v_rf
        TFR A,B
        COMB                    ; TRAY multiple de quatre : 0, 1, 2, 3 en commençant
        INCB
        ANDB #3
        BSR ray_tr
        LDA ray_cpt
        CMPA #TRAY-4
        BHS v_rr
        LDA E_X,Y
        SUBA jx
        BHS v_ra
        NEGA
v_ra    CMPA #12
        BHS v_rr
        STY capte
        INC pris
        INC touche_j
        INC E_ETAT,Y
        BRA ray_off
v_rf    LDX #rayons_e
        DECA
        TFR A,B
        BSR ray_tr
        TST ray_cpt
        BNE v_rr
        INC E_ETAT,Y
        BRA ray_n
; le rayon du boss Y s'efface d'un coup
ray_off LDX #rayons_e
        LDB #3
ray_o   PSHS B,X
        BSR ray_tr
        PULS B,X
        DECB
        BPL ray_o
ray_n   CLR ray_cpt
        CLR ray_b
        CLR ray_b+1
        RTS
; tranche B du rayon du boss Y, dessins en X
ray_tr  PSHS B
        ASLB
        LDX B,X
        PULS B
        LDA #12
        MUL
        NEGB
        ADDB #YRAY-12
        LDA E_X,Y
        SUBA #8
        JMP sprite
rayons  FDB rayon0,rayon1,rayon2,rayon3
rayons_e FDB rayon0_e,rayon1_e,rayon2_e,rayon3_e

; ---------- qui attaque, et quand ----------
attaque LDA arrivent
        BNE att_r
        DEC delai_g
        BNE att_a
        JSR alea
        ANDA #31
        ADDA #40
        STA delai_g
        LBSR choisit
        BEQ att_a
        LBSR pleut
att_a   DEC delai
        BNE att_r
        LDA front
        CMPA #8
        BLS att_b
        LDA #8
att_b   LDB #7
        MUL
        STB reste
        LDA #80
        SUBA reste
        STA delai
        LDA npique
        CMPA #3
        BHS att_r
        BSR choisit
        BEQ att_r
        BSR lance
        LDA #DPIQ
        STA s_piq
        CLR escorte
        LDA E_TYPE,Y
        CMPA #2
        BNE att_1
        TFR Y,D                 ; ce qui désigne ce boss dans E_CIB de ses papillons, jamais nul
        ORB #1
        STB escorte
        BSR escort
        BSR escort
        BRA att_r
att_1   CMPA #1
        BNE att_2
        CLR E_CIB,Y
att_2   LDA front
        BEQ att_r
        BSR escort
att_r   RTS

; l'ennemi Y décroche : il vire vers le milieu, puis plonge
lance   LDA #5
        STA E_ETAT,Y
        LDA #3
        STA E_S,Y
        CLR E_N,Y
        LDX #virage
        STX E_P,Y
        CLR E_M,Y
        LDA E_X,Y
        CMPA #120
        BLO lan_1
        INC E_M,Y
lan_1   CLR E_T,Y
        LDA jx
        STA E_CIB,Y
        RTS

; l'ennemi en place suivant dans la table rejoint l'attaque ; « escorte » non nul : un papillon seulement
escort  PSHS Y
esc_l   LEAY E_L,Y
        CMPY #ennemis+NENN*E_L
        BHS esc_n
        LDA E_ETAT,Y
        CMPA #2
        BNE esc_l
        TST escorte
        BEQ esc_o
        LDA E_TYPE,Y
        CMPA #1
        BNE esc_l
esc_o   BSR lance
        LDA E_TYPE,Y
        BEQ esc_n
        LDA escorte
        STA E_CIB,Y
esc_n   PULS Y
        RTS

; un ennemi en place, au hasard, dans Y ; BEQ ensuite : aucun
choisit JSR alea
        ANDA #NENN-1
        LDB #NENN
        STB reste
cho_l   PSHS A
        LDB #E_L
        MUL
        LDY #ennemis
        LEAY D,Y
        PULS A
        LDB E_ETAT,Y
        CMPB #2
        BEQ cho_o
        INCA
        ANDA #NENN-1
        DEC reste
        BNE cho_l
        RTS
cho_o   LDB #1
        RTS

pleut   LDX #gou_t
        LDB #NGOU
ple_l   TST 1,X
        BEQ ple_o
        LEAX 2,X
        DECB
        BNE ple_l
        RTS
ple_o   LDD E_X,Y
        ADDA #7
        SUBB #13
        STD ,X
        LDX #bombe
        JMP sprite

gouttes LDU #gou_t
        LDB #NGOU
        STB reste
gou_l   LDB 1,U
        BEQ gou_s
        LDA ,U
        SUBB #3
        CMPB #12
        BLO gou_f
        STB 1,U
        LDX #bombe_g0
        JSR sprite
        CMPB #YJOU
        BHI gou_s
        INCA
        SUBA jx
        LDB #17
        TST doublef
        BEQ gou_d
        LDB #17+LDBL
gou_d   PSHS B
        CMPA ,S+
        BHS gou_s
        INC touche_j
        BRA gou_s
gou_f   ADDB #3
        CLR 1,U
        LDX #bombe_e
        JSR sprite
gou_s   LEAU 2,U
        DEC reste
        BNE gou_l
        RTS

alea    LDA hasard
        LDB #5
        MUL
        ADDB #57
        STB hasard
        TFR B,A
        LSRA
        LSRA
        ADDA tic
        RTS

; ---------- points et affichage ----------
; ajoute D, quatre chiffres décimaux, au score
ptsd    PSHS A
        TFR B,A
        ADDA score+2
        DAA
        STA score+2
        PULS A
        ADCA score+1
        DAA
        STA score+1
        LDA score
        ADCA #0
        DAA
        STA score
        INC change
        RTS

affiche LDA change
        BEQ aff_r
        CLR change
        LDA #BLANC
        STA couleur
        LDX #score
        LDA #40
        LDB #246
        JSR nombre
aff_r   RTS

aff_vies LDA #NOIR
        STA REG1
        JSR attente
        CLR XH
        LDA #4
        STA XL
        LDA #12
        STA YL
        LDA #$11
        STA CSIZE
        LDA #$0A
        STA EF
        JSR attente
        LDA #16
        STA XL
        STA EF
        JSR attente
        LDA #28
        STA XL
        STA EF
        LDA vies
        DECA
        BLE aff_vr
        LDX #vie
        LDA #4
        LDB #12
        JSR sprite
        LDA vies
        CMPA #3
        BLO aff_vr
        LDX #vie
        LDA #16
        LDB #12
        JSR sprite
aff_vr  RTS

aff_draps LDA #NOIR
        STA REG1
        JSR attente
        CLR XH
        LDA #220
        STA XL
        LDA #12
        STA YL
        LDA #$33
        STA CSIZE
        LDA #$0A
        STA EF
        LDA front
        BEQ aff_dr
        LDA #JAUNE
        STA couleur
        LDA #$11
        STA taille
        LDA front
        INCA
        BNE aff_dd0
        DECA                    ; stage 256 : reste à 99
aff_dd0 LDB #'0
aff_dd  CMPA #10
        BLO aff_du
        SUBA #10
        INCB
        CMPB #'9
        BLO aff_dd
aff_du  CMPA #9
        BLS aff_dv
        LDA #9
aff_dv  ADDA #'0
        STA t_drp+1
        STB t_drp
        LDX #t_drp
        LDA #220
        LDB #12
        JSR texte
aff_dr  RTS

nombre  JSR deux
        ADDA #12
        JSR deux
        ADDA #12
deux    PSHS D
        LDA ,X
        LSRA
        LSRA
        LSRA
        LSRA
        BSR chiffre
        LDD ,S
        ADDA #6
        STA ,S
        LDA ,X+
        ANDA #15
        BSR chiffre
        PULS D
        SUBA #6
        RTS
chiffre ADDA #'0
        PSHS A
        JSR attente
        LDA #$11
        STA CSIZE
        CLR XH
        LDD 3,S
        STA XL
        STB YL
        LDA #NOIR
        STA REG1
        LDA #$0A
        STA EF
        JSR attente
        CLR XH
        LDA 3,S
        STA XL
        LDA #BLANC
        STA REG1
        PULS A
        STA EF
        RTS

texte   JSR attente
        CLR XH
        STA XL
        STB YL
        LDA taille
        STA CSIZE
        LDA couleur
        STA REG1
        JMP ecris1

; ---------- sons ----------
bruits  LDA s_tir
        BEQ bru_a
        DEC s_tir
        LDB #10
        SUBB s_tir
        ASLB
        ASLB
        ASLB
        ASLB
        CLRA
        JSR son
        LDB s_tir
bru_v   LDA #8
        JSR son
bru_a   LDA s_bruit
        BEQ bru_z
        DEC s_bruit
        LDA #6
        LDB #28
        SUBB s_bruit
        JSR son
        LDB s_bruit
bru_z   LDA #9
        LDB s_bruit
        JSR son
; troisième voie : l'effet en cours, sinon le rayon, sinon le sifflement du dernier piqué
        LDA s_piq               ; il s'écoule même couvert par un autre son
        BEQ bru_x
        DEC s_piq
bru_x   LDX s_eff
        BEQ bru_c
        LDD ,X
        BNE bru_j
        CLR s_eff
        CLR s_eff+1
        BRA bru_c
bru_j   LDA #4
        JSR son
        INCA
        LDB ,X
        JSR son
        LDA #10
        LDB 2,X
        JSR son
        COM s_pas
        BNE bru_r
        LEAX 3,X
        STX s_eff
bru_r   RTS
bru_c   LDA ray_cpt
        BEQ bru_p
        LDB tic
        ANDB #7
        ASLB
        ASLB
        ASLB
        ASLB
        ADDB #110
        LDA #10
        BRA bru_t
; période de 70 à 322, volume 10 puis en baisse ; plus personne en piqué : silence
bru_p   LDB s_piq
        BEQ bru_s
        CMPB #DPIQ-1            ; il vient de partir : npique ne le compte pas encore
        BEQ bru_q
        LDA npique
        CMPA arrivent
        BNE bru_q
        CLR s_piq
        BRA bru_m
bru_q   LDA #DPIQ-1
        SUBA s_piq
        LDB #4
        MUL
        ADDD #70
        PSHS A
        LDA #4
        JSR son
        INCA
        PULS B
        JSR son
        LDB s_piq
        LSRB
        CMPB #10
        BLS bru_s
        LDB #10
        BRA bru_s
bru_t   PSHS A
        LDA #4
        JSR son
        INCA
        CLRB
        JSR son
        PULS B
        BRA bru_s
bru_m   CLRB
bru_s   LDA #10
        JMP son

; ---------- musique du titre ----------
mus_deb CLR mus_n
        LDA #1
        STA mus_t
        RTS
musique DEC mus_t
        BNE mus_e
        LDA #7
        STA mus_t
        LDB mus_n
        LDX #chant
        ABX
        LDB ,X
        BEQ mus_h
        LDX #hauteurs
        ABX
        LDX ,X
        CLRA
        BSR voix
        LDA #13
        STA mus_v
mus_h   LDB mus_n
        LSRB
        LSRB
        LSRB
        LDA #5
        MUL
        LDU #accords
        LEAU D,U
        LDB mus_n
        ANDB #7
        LDX #dessin_a
        ABX
        LDB ,X
        LDB B,U
        LDX #hauteurs
        ABX
        LDX ,X
        LDA #2
        BSR voix
        LDA #8
        STA mus_v+1
        LDB mus_n
        BITB #1
        BNE mus_s
        LSRB
        ANDB #1
        LDB B,U
        LDX #hauteurs
        ABX
        LDX ,X
        LDA #4
        BSR voix
        LDA #11
        STA mus_v+2
mus_s   LDA mus_n
        INCA
        ANDA #63
        STA mus_n
mus_e   LDX #mus_v
        LDA #8
mus_l   LDB ,X
        JSR son
        LDB mus_t
        BITB #1
        BEQ mus_g
        TST ,X
        BEQ mus_g
        DEC ,X
mus_g   LEAX 1,X
        INCA
        CMPA #11
        BNE mus_l
        RTS
voix    PSHS X
        LDB 1,S
        JSR son
        INCA
        LDB ,S
        JSR son
        PULS X,PC

        INCLUDE "../build/sprites.inc"
        INCLUDE "../build/outils.inc"

; ---------- données : second morceau du programme ----------
        ORG $4000
loin
hauteurs FDB 0,1253,1116,994,939,836,745,664,626,558,497,469,418,395,372,332,313,249,235,209,197,186,166,157,140,279
FA1     EQU 2
SOL1    EQU 4
LA1     EQU 6
SIB1    EQU 8
DO2     EQU 10
RE2     EQU 12
MI2     EQU 14
FA2     EQU 16
SOL2    EQU 18
LA2     EQU 20
SIB2    EQU 22
DO3     EQU 24
DOD3    EQU 26
RE3     EQU 28
MI3     EQU 30
FA3     EQU 32
LA3     EQU 34
SIB3    EQU 36
DO4     EQU 38
DOD4    EQU 40
RE4     EQU 42
MI4     EQU 44
FA4     EQU 46
SOL4    EQU 48
SOL3    EQU 50
accords FCB FA1,DO2,LA2,DO3,FA3
        FCB DO2,SOL2,DO3,MI3,SOL3
        FCB RE2,LA2,RE3,FA3,LA3
        FCB SIB1,FA2,SIB2,RE3,FA3
        FCB FA1,DO2,LA2,DO3,FA3
        FCB DO2,SOL2,DO3,MI3,SOL3
        FCB SIB1,FA2,SIB2,RE3,FA3
        FCB FA1,DO2,LA2,DO3,FA3
dessin_a FCB 2,3,4,3,2,4,3,4
chant   FCB LA3,0,DO4,FA4,0,DO4,FA4,0
        FCB SOL4,0,MI4,0,DO4,0,MI4,SOL4
        FCB FA4,0,RE4,LA3,0,RE4,FA4,0
        FCB RE4,0,SIB3,RE4,FA4,0,RE4,0
        FCB DO4,DO4,0,FA4,0,LA3,DO4,0
        FCB SOL4,FA4,MI4,0,DO4,0,MI4,0
        FCB FA4,0,RE4,0,SIB3,RE4,FA4,0
        FCB DO4,0,LA3,DO4,FA4,0,0,0
dessins FDB abeille,papillon,boss,abeille,papillon,boss       ; 3 à 5 : défis
allures FDB v_abeille,v_papillon,v_boss,v_papillon
valeurs FDB $0050,$0100,$0080,$0160          ; abeille, papillon : en place, en vol
val_boss FDB $0150,$0400,$0800,$1600         ; boss : en place, en vol seul, avec une ou deux escortes
paliers FCB $10,$10,$15,$15,$20,$20,$30      ; vague entière abattue, en centaines, selon le défi
dix     FDB 1000,100,10,1
; trajectoires
vols    FCB 0,90
        FDB vol_a
        FCB 40,236
        FDB vol_b
        FCB 0,100
        FDB vol_c
        FCB 60,236
        FDB vol_d
        FCB 96,236
        FDB vol_e
        FCB 0,80
        FDB vol_f
        FCB 120,236
        FDB vol_g
        FCB 0,220
        FDB vol_h
vol_a   FCB 12,5,1,8,4,4,6,0,5,6,-4,3,6,-4,-3,5,0,-5,6,4,-3,8,5,3,0
vol_b   FCB 12,0,-5,10,4,-4,10,5,0,6,4,4,0
vol_c   FCB 12,5,2,8,4,5,8,5,0,8,4,-5,15,5,3,0
vol_d   FCB 16,0,-5,8,4,-4,10,5,0,8,4,4,16,3,5,0
vol_e   FCB 10,0,-6,6,4,-5,6,6,0,5,4,5,5,0,6,5,-4,3,8,-6,0,9,-6,-3,9,-6,0,0
vol_f   FCB 16,6,0,5,5,4,5,2,6,5,-2,6,5,-5,4,5,-5,-4,4,0,-6,5,5,-3,12,6,5,8,6,5,4,6,0,0
vol_g   FCB 9,6,-5,18,-6,-4,9,6,-4,10,6,4,10,6,6,0
vol_h   FCB 14,6,-1,6,4,-5,6,0,-6,5,-4,-5,5,-5,0,5,-4,5,5,0,6,8,6,5,24,6,0,1,5,0,0
; défis : pour chaque vague, deux fois la trajectoire (+ 1 en miroir, + 128 à la suite), puis l'allure
defis   FCB 8,3,10,4,132,3,133,3,12,5
        FCB 10,3,12,4,142,3,143,3,8,5
        FCB 12,4,14,3,132,3,133,4,10,5
        FCB 14,3,8,4,138,3,139,4,12,5
virage  FCB 3,2,3,3,4,0,3,4,-3,3,1,-5,0
; huit escadrilles par forme de front
routes  FCB 0,2,4,6,1,3,5,7
        FCB 2,4,6,0,3,5,7,1
        FCB 4,0,2,6,5,1,3,7
        FCB 0,2,4,6,1,3,5,7
; grille fixe : x, y, type pour chacun des 32 ennemis
grille  FCB 88,218,2,110,218,2,132,218,2,154,218,2
        FCB 44,202,1,66,202,1,88,202,1,110,202,1,132,202,1,154,202,1,176,202,1,198,202,1
        FCB 22,186,0,44,186,0,66,186,0,88,186,0,110,186,0,132,186,0,154,186,0,176,186,0,198,186,0,220,186,0
        FCB 22,170,0,44,170,0,66,170,0,88,170,0,110,170,0,132,170,0,154,170,0,176,170,0,198,170,0,220,170,0
; airs : stage, défi, fin de défi, sans-faute, fin de partie
air     FDB 313,249,209,157,209,157,0
air_d   FDB 209,166,140,209,166,105,0
air_f   FDB 209,186,166,157,140,157,0
air_s   FDB 157,125,105,78,105,78,0
air_p   FDB 209,235,249,279,313,332,418,0
; étoiles : colonne, pas, couleur sombre
eto_x   FCB 18,62,128,194,40,106,172,238,8,84,150,216,63,131,175,250
        FCB 1,2,3,1,2,1,3,2,3,1,2,1,2,3,1,2
        FCB $49,$4C,$4E,$4B,$4C,$49,$4B,$4E,$4B,$4E,$49,$4C,$4E,$4C,$49,$4B
; effets : période et volume pour deux images, puis 0
eff_tue FDB eff_a,eff_p,eff_b,eff_a,eff_p,eff_b
eff_a   
        FDB 130
        FCB 12
        FDB 100
        FCB 11
        FDB 160
        FCB 9
        FDB 220
        FCB 6
        FDB 0
eff_p   
        FDB 220
        FCB 12
        FDB 170
        FCB 12
        FDB 260
        FCB 10
        FDB 340
        FCB 7
        FDB 420
        FCB 4
        FDB 0
eff_b   
        FDB 400
        FCB 13
        FDB 300
        FCB 13
        FDB 500
        FCB 13
        FDB 380
        FCB 12
        FDB 620
        FCB 11
        FDB 480
        FCB 9
        FDB 760
        FCB 7
        FDB 900
        FCB 4
        FDB 0
eff_boss
        FDB 60
        FCB 12
        FDB 75
        FCB 10
        FDB 60
        FCB 7
        FDB 75
        FCB 4
        FDB 0
eff_perd
        FDB 200
        FCB 12
        FDB 260
        FCB 12
        FDB 340
        FCB 11
        FDB 450
        FCB 10
        FDB 600
        FCB 8
        FDB 800
        FCB 5
        FDB 0
eff_lib 
        FDB 209
        FCB 12
        FDB 209
        FCB 10
        FDB 166
        FCB 12
        FDB 166
        FCB 10
        FDB 140
        FCB 12
        FDB 140
        FCB 10
        FDB 105
        FCB 13
        FDB 105
        FCB 11
        FDB 105
        FCB 8
        FDB 105
        FCB 4
        FDB 0
eff_pris
        FDB 210
        FCB 12
        FDB 164
        FCB 12
        FDB 238
        FCB 12
        FDB 192
        FCB 12
        FDB 266
        FCB 11
        FDB 220
        FCB 11
        FDB 294
        FCB 11
        FDB 248
        FCB 11
        FDB 322
        FCB 10
        FDB 276
        FCB 10
        FDB 350
        FCB 10
        FDB 304
        FCB 10
        FDB 378
        FCB 9
        FDB 332
        FCB 9
        FDB 406
        FCB 9
        FDB 360
        FCB 9
        FDB 434
        FCB 8
        FDB 388
        FCB 8
        FDB 462
        FCB 8
        FDB 416
        FCB 8
        FDB 0
eff_mort
        FDB 180
        FCB 13
        FDB 305
        FCB 13
        FDB 270
        FCB 12
        FDB 395
        FCB 12
        FDB 360
        FCB 11
        FDB 485
        FCB 11
        FDB 450
        FCB 10
        FDB 575
        FCB 10
        FDB 540
        FCB 9
        FDB 665
        FCB 9
        FDB 630
        FCB 8
        FDB 755
        FCB 8
        FDB 720
        FCB 7
        FDB 845
        FCB 7
        FDB 810
        FCB 6
        FDB 935
        FCB 6
        FDB 900
        FCB 5
        FDB 1025
        FCB 5
        FDB 990
        FCB 4
        FDB 1115
        FCB 4
        FDB 0

t_titre FCC "SQ GALAGA",0
t_perdu FCC "GAME OVER",0
t_stage FCC "STAGE 00",0
t_calme FCC "DEFI",0
t_prime FCC "TOUCHES",0
t_bonus FCC "BONUS",0
t_sans  FCC "SANS FAUTE ! 10000",0
t_bilan FCC "TIRS",0
t_buts  FCC "AU BUT",0
t_prec  FCC "PRECISION         %",0
t_scor  FCC "SCORE",0
t_sauve FCC "SAUVEGARDE"
        FCB 0
t_rate  FCC "SCORES NON GARDES"
        FCB 0
t_ini   FCC "VOS INITIALES",0
t_inh   FCC "FLECHES : LETTRE   ESPACE : VALIDER",0
t_top   FCC "MEILLEURS SCORES",0
dis_nom FCC "SQGALAGADAT"
dis_sig FCC "SQGTOP1 "
top_def FCB 0,$10,0
        FCC "SQG"
        FCB 0,8,0
        FCC "SQG"
        FCB 0,6,0
        FCC "SQG"
        FCB 0,4,0
        FCC "SQG"
        FCB 0,2,0
        FCC "SQG"
t_haut  FCC "SCORE        RECORD",0
t_1     FCC "DETRUISEZ LES ESCADRILLES ENNEMIES",0
t_a     FCC "ABEILLE  50  PLONGE DROIT",0
t_p     FCC "PAPILLON 80  VOUS SUIT",0
t_b     FCC "BOSS    150  DEUX TIRS",0
t_r     FCC "RECORD",0
t_pause FCC "PAUSE  ",0
t_pau2  FCC " : REPRENDRE  ",0
t_pau3  FCC " : FINIR",0
t_drp   FCC "00",0
t_fle   FCC ">",0
t_choix FCC "HAUT, BAS : CHOISIR  ESPACE : VALIDER",0
t_ret   FCC "ESPACE : RETOUR",0
t_aide  FCC "MODE D'EMPLOI",0
t_jouer FCC "JOUER",0
t_scos  FCC "SCORES",0
t_aid   FCC "AIDE",0
t_vol   FCC "ABATTUS EN VOL : POINTS DOUBLES",0
t_cap1  FCC "UN BOSS PEUT CAPTURER VOTRE VAISSEAU",0
t_cap2  FCC "ABATTEZ CE BOSS POUR LE REPRENDRE",0
t_gau   FCC "GAUCHE",0
t_dro   FCC "DROITE",0
t_tir   FCC "TIR",0
t_pau   FCC "PAUSE",0
t_aba   FCC "ABANDON",0
t_defa  FCC "PAR DEFAUT",0
t_retr  FCC "RETOUR",0
t_appu  FCC "APPUYEZ",0
t_con1  FCC "HAUT, BAS : CHOISIR  ESPACE : CHANGER",0
t_con2  FCC "LA MANETTE 1 MARCHE TOUJOURS",0
t_ratt  FCC "TOUCHES NON GARDEES",0
l_menu  FCB 5,90,136,24,$22
        FDB t_jouer,t_prime,t_scos,t_aid,t_cred
men_d   FCB 56,190
        FDB abeille
        FCB 88,190
        FDB papillon
        FCB 120,190
        FDB boss
        FCB 152,190
        FDB papillon
        FCB 184,190
        FDB abeille
men_df
t_cred  FCC "CREDITS",0
t_invit FCC "APPUYEZ SUR ESPACE",0
t_demo  FCC "DEMONSTRATION : APPUYEZ SUR ESPACE",0
t_cr0   FCC "SQ GALAGA  VERSION 0.11.0",0
t_cr1   FCC "PROGRAMME ET MUSIQUE",0
t_cr2   FCC "BMARTY",0
t_cr3   FCC "ILLUSTRATION DU TITRE",0
t_cr4   FCC "GEMINI",0
t_cr5   FCC "D'APRES GALAGA",0
t_cr6   FCC "NAMCO, 1981",0
t_cr7   FCC "POUR LE SQUALE D'APOLLO 7, 1984",0
t_cr8   FCC "LICENCE EUPL-1.2",0
cre_t   FCB CYAN,53,186
        FDB t_cr0,0
        FCB VERT,68,160
        FDB t_cr1,0
        FCB BLANC,110,148
        FDB t_cr2,0
        FCB VERT,65,126
        FDB t_cr3,0
        FCB BLANC,110,114
        FDB t_cr4,0
        FCB VERT,86,92
        FDB t_cr5,0
        FCB BLANC,95,80
        FDB t_cr6,0
        FCB JAUNE,35,58
        FDB t_cr7,0
        FCB BLANC,80,44
        FDB t_cr8,0
        FCB 0
l_touche FCB 7,36,186,16,$21
        FDB t_gau,t_dro,t_tir,t_pau,t_aba,t_defa,t_retr
; mode d'emploi : couleur, x, y, texte, dessin
aid_t   FCB CYAN,26,186
        FDB t_1,0
        FCB BLANC,80,158
        FDB t_a,abeille
        FCB BLANC,80,138
        FDB t_p,papillon
        FCB BLANC,80,118
        FDB t_b,boss
        FCB JAUNE,35,90
        FDB t_vol,0
        FCB BLANC,20,70
        FDB t_cap1,0
        FCB BLANC,29,56
        FDB t_cap2,0
        FCB 0
def_t   FCB $7F,$20,$7F,$40,$EF,$10,$BF,$01,$FD,$04
; la matrice du clavier : pour chaque ligne de CLAVA, huit touches dans l'ordre des bits de CLAVB. 0 : rien ; de 1 à 8 : un nom de clv_l
clv_n   FCB 0,0,0,0,0,0,0,0
        FCB 0,$41,1,$31,0,0,0,0
        FCC "EZ32XSQW"
        FCC "TR54VFDC"
        FCC "YU67"
        FCB 2
        FCC "HGB"
        FCC "IO98,KJN"
        FCC "P"
        FCB 3,0
        FCC ":.LM/"
        FCB 4,$3B,5,$2D,0,6,7,8
clv_l   FCC "ECHAP"
        FCB 0,0
        FCC "ESPACE"
        FCB 0
        FCC "EFF"
        FCB 0,0,0,0
        FCC "HAUT"
        FCB 0,0,0
        FCC "ENTREE"
        FCB 0
        FCC "GAUCHE"
        FCB 0
        FCC "DROITE"
        FCB 0
        FCC "BAS"
        FCB 0,0,0,0

; l'illustration du titre, dessinée par Gemini (Google) puis relevée point par point
image
        INCLUDE "../build/titre.fcb"
image_f

; efface un ennemi ou un éclat d'un seul pavé de 16 x 12, trois fois plus vite que trait par trait
bloc_e  FCB $47
        FCB 0,245,$43,$0B
        FCB 0,0,0,0
        FCB 0
        INCLUDE "../build/tourmente.inc"
loin_fin
