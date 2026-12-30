; SPDX-License-Identifier: EUPL-1.2
; SQ GALAGA, clone de Galaga pour le Squale d'Apollo 7 (6809, 1984).
; ---------- réglages ----------
NENN    EQU 32                  ; ennemis d'un front : 4 boss, 8 papillons, 20 abeilles
NTIR    EQU 2
NGOU    EQU 4
NECL    EQU 3
YJOU    EQU 36                  ; haut du fighter
YRAY    EQU 100                 ; haut du boss qui lance son rayon
TRAY    EQU 40                  ; durée du rayon, en pas de deux images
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
record  RMB 3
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
en_vol  RMB 1
reste   RMB 1
change  RMB 1
taille  RMB 1
s_tir   RMB 1
s_bruit RMB 1
capte   RMB 2
doublef RMB 1
ray_cpt RMB 1
ray_b   RMB 2
tir_t   RMB NTIR*2
gou_t   RMB NGOU*2
ecl_t   RMB NECL*3
ennemis RMB NENN*E_L
var_fin

        INCLUDE "../build/depart.inc"

; la cartouche commence ici et recopie le second morceau, qui suit le premier
debut   LDX #loin
deb_l   LDA CARTE
        STA ,X+
        CMPX #loin_fin
        BNE deb_l
; la cassette, qui range elle-même les deux morceaux, commence ici
jeu     ORCC #$50
        CLRA
        TFR A,DP
        LDS #$BF00
        LDX #0
jeu_v   CLR ,X+
        CMPX #var_fin
        BNE jeu_v
        LDA #$10
        STA record+1
        LDA #73
        STA hasard
        JSR prepare

; ---------- titre ----------
titre   JSR silence
        JSR efface
        LDA #$33
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_titre
        LDA #60
        LDB #205
        JSR texte
        LDA #$11
        STA taille
        LDY #aide
titre_t LDA ,Y+
        BEQ titre_d
        STA couleur
        LDD ,Y++
        LDX ,Y++
        JSR texte
        BRA titre_t
titre_d LDX #abeille
        LDD #$3C97
        JSR sprite
        LDX #papillon
        LDB #131
        JSR sprite
        LDX #boss
        LDB #111
        JSR sprite
        LDX #record
        LDA #126
        LDB #16
        JSR nombre
        JSR mus_deb
titre_l JSR trame
        JSR musique
        JSR touches
        BITA #T_TIR
        BNE titre_l
titre_a JSR trame
        JSR musique
        INC hasard
        JSR touches
        BITA #T_TIR
        BEQ titre_a

; ---------- partie ----------
partie  CLR score
        CLR score+1
        CLR score+2
        CLR front
        CLR capte
        CLR capte+1
        CLR doublef
        LDA #3
        STA vies

nouveau JSR forme
        JSR annonce
reprend JSR decor
        LDA #$2A
        TFR A,B
        LDA #7
        JSR son

boucle  JSR trame
        INC tic
        JSR joueur
        JSR tirs
        JSR rang
        JSR piques
        JSR gouttes
        JSR eclats
        JSR attaque
        JSR affiche
        JSR bruits
        JSR commande
        TSTA
        LBNE pause
        LDA touche_j
        LBNE blesse
        LDA vivants
        LBNE boucle
        LDA front
        ANDA #3
        CMPA #3
        LBEQ prime

; front dissipé : 50 points de bonus, stage suivant
        LDA #$50
        JSR points
        INC front
        LBNE nouveau
        DEC front
        LBRA nouveau

; fin d'un défi : dix points de plus par ennemi touché, 500 pour un sans-faute
prime   JSR silence
        LDA #$22
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_prime
        LDA #62
        LDB #140
        JSR texte
        LDA #$11
        STA taille
        LDA abattus
        CMPA #10
        BLO pri_u
        ADDA #6
pri_u   STA reste
        LDX #reste
        LDA #178
        LDB #144
        JSR deux
        LDB abattus
        BEQ pri_f
pri_l   PSHS B
        LDA #$10
        JSR points
        PULS B
        DECB
        BNE pri_l
        LDA abattus
        CMPA #NENN
        BNE pri_f
        LDX #t_sans
        LDA #68
        LDB #115
        JSR texte
        LDB #10
pri_s   PSHS B
        LDA #$50
        JSR points
        PULS B
        DECB
        BNE pri_s
pri_f   JSR affiche
        LDB #90
pri_t   JSR trame
        DECB
        BNE pri_t
        INC front
        LBNE nouveau
        DEC front
        LBRA nouveau

blesse  CLR touche_j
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
        PULS B
        DECB
        BNE blesse1
        DEC vies
        BEQ perdu
        JSR rappel
        LBRA reprend

perdu   JSR affiche
        JSR silence
        JSR garde
        LDA #$22
        STA taille
        LDA #ROUGE
        STA couleur
        LDX #t_perdu
        LDA #72
        LDB #120
        JSR texte
        LDA #$11
        STA taille
        LDB #100
perdu_p JSR trame
        DECB
        BNE perdu_p
        LBRA titre

garde   LDX #score
        LDU #record
        LDB #3
garde_c LDA ,X+
        CMPA ,U+
        BHI garde_r
        BLO garde_f
        DECB
        BNE garde_c
garde_f RTS
garde_r LDD score
        STD record
        LDA score+2
        STA record+2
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
        BSR garde
        LBRA titre
pau_m   STA couleur
        LDX #t_pause
        LDA #17
        LDB #238
        JMP texte
lache   JSR trame
        BSR commande
        TSTA
        BNE lache
        RTS
commande LDA #$BF
        STA CLAVA
        LDB CLAVB
        COMB
        ANDB #1
        LDA #$FD
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA #4
        LSRA
        PSHS B
        ORA ,S+
        RTS

; ---------- mise en place ----------
; grille fixe de 32 ennemis, types lus dans la table
forme   LDY #ennemis
        LDU #grille
        CLRB
forme_l LDA #1
        STA E_ETAT,Y
        CLR E_OY,Y
        BSR route
        LDA ,U+
        STA E_HX,Y
        LDA ,U+
        STA E_HY,Y
        LDA front
        ANDA #3
        CMPA #3
        BEQ forme_3
        LDA ,U
forme_3 LEAU 1,U
        STA E_TYPE,Y
        CMPA #2
        BEQ forme_2
        LDA #1
forme_2 STA E_V,Y
        LEAY E_L,Y
        INCB
        CMPB #NENN
        BNE forme_l
        STB vivants
        CLR abattus
        CLR touche_j
        LDA #117
        STA jx
        RTS

; trajectoire d'arrivée de l'ennemi numéro B, par escadrilles de quatre
route   PSHS B,X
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
        LDB front
        ANDB #3
        LDA #4
        CMPB #3
        BNE rou_3
        CLRA
rou_3   STA E_S,Y
        PULS B,X,PC

rappel  LDY #ennemis
        LDB #NENN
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
        LDB #'0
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
        CMPA #3
        BNE ann_x
        LDX #t_calme
ann_x   LDA #80
        LDB #130
        JSR texte
        LDA #$11
        STA taille
        LDY #air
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
        STA ray_cpt
        STA ray_b
        STA ray_b+1
        LDY #ennemis
        LDB #NENN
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

; ---------- fighter ----------
joueur  LDA touche_j
        LBNE jou_r
        JSR touches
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
jou_n   LDA jx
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
jou_n2  LDA jx
        ADDA #LDBL+7
        LDB #YJOU+7
        STD ,X
        LDX #tir
        JSR sprite
jou_e   RTS
jou_r   RTS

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
        LDY #ennemis
        LDB #NENN
        STB reste
tirs_e  LDA E_ETAT,Y
        CMPA #2
        BLO tirs_n
        LDA ,U
        INCA
        SUBA E_X,Y
        CMPA #17
        BHS tirs_n
        LDA E_Y,Y
        ADDA #6
        SUBA 1,U
        CMPA #24
        BHS tirs_n
        LDD ,U
        CLR 1,U
        LDX #tir_e
        JSR sprite
        DEC E_V,Y
        BNE tirs_c
        JSR tue
        BRA tirs_s
tirs_c  LDA #5
        STA s_bruit
        BRA tirs_s
tirs_n  LEAY E_L,Y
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

; l'ennemi Y disparaît : points, éclat
tue     LDA E_ETAT,Y
        STA en_vol
        CLR E_ETAT,Y
        DEC vivants
        INC abattus
        LDB E_TYPE,Y
        CMPB #2
        BEQ tue_boss
        LDX #valeurs
        LDA B,X
        JSR points
        CMPB #3
        BEQ tue_v
        LDA en_vol
        CMPA #3
        BLO tue_v
        LDB E_TYPE,Y
        LDX #valeurs
        LDA B,X
        JSR points
        BRA tue_v
tue_boss CMPY capte
        BNE tue_bn
        BSR cap_e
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
tue_bn  LDA #$50              ; boss : 150 en formation (3×50)
        JSR points
        LDA #$50
        JSR points
        LDA #$50
        JSR points
        LDA en_vol
        CMPA #3
        BLO tue_v
        LDA #$50               ; en vol : 300 au total (3×50 de plus)
        JSR points
        LDA #$50
        JSR points
        LDA #$50
        JSR points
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
        LDB #NENN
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
        CLR escorte
        LDA E_TYPE,Y
        CMPA #2
        BNE att_1
        INC escorte
        BSR escort
        BSR escort
        BRA att_r
att_1   LDA front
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
points  ADDA score+2
        DAA
        STA score+2
        LDA score+1
        ADCA #0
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
        LDB #'0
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
        JMP son

; ---------- musique du titre ----------
mus_deb CLR mus_n
        LDA #1
        STA mus_t
        RTS
musique DEC mus_t
        BNE mus_e
        LDA #9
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
hauteurs FDB 0,1253,1116,994,939,836,745,664,626,558,497,469,418,395,372,332,313,249,235,209,197,186,166,157,140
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
accords FCB RE2,LA2,RE3,FA3,LA3
        FCB SIB1,FA2,SIB2,RE3,FA3
        FCB SOL1,RE2,SOL2,SIB2,RE3
        FCB LA1,MI2,LA2,DOD3,MI3
        FCB RE2,LA2,RE3,FA3,LA3
        FCB FA1,DO2,LA2,DO3,FA3
        FCB SOL1,RE2,SOL2,SIB2,RE3
        FCB LA1,MI2,LA2,DOD3,MI3
dessin_a FCB 2,3,4,3,2,4,3,4
chant   FCB LA3,0,RE4,0,0,MI4,FA4,0
        FCB RE4,0,0,SIB3,0,DO4,RE4,0
        FCB SOL4,0,FA4,0,RE4,0,SIB3,0
        FCB DOD4,0,0,MI4,0,0,LA3,0
        FCB FA4,0,MI4,0,RE4,0,LA3,0
        FCB DO4,0,0,LA3,0,DO4,FA4,0
        FCB SIB3,0,RE4,0,SOL4,FA4,RE4,0
        FCB MI4,0,DOD4,0,LA3,0,0,0
dessins FDB abeille,papillon,boss,abeille
allures FDB v_abeille,v_papillon,v_boss,v_papillon
valeurs FCB $50,$80,$00,$10
; trajectoires
vols    FCB 0,90
        FDB vol_a
        FCB 40,236
        FDB vol_b
        FCB 0,100
        FDB vol_c
        FCB 60,236
        FDB vol_d
vol_a   FCB 12,5,1,8,4,4,6,0,5,6,-4,3,6,-4,-3,5,0,-5,6,4,-3,8,5,3,0
vol_b   FCB 12,0,-5,10,4,-4,10,5,0,6,4,4,0
vol_c   FCB 12,5,2,8,4,5,8,5,0,8,4,-5,15,5,3,0
vol_d   FCB 16,0,-5,8,4,-4,10,5,0,8,4,4,16,3,5,0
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
air     FDB 332,279,249,186,209,166,0

t_titre FCC "SQ GALAGA",0
t_perdu FCC "GAME OVER",0
t_stage FCC "STAGE 00",0
t_calme FCC "DEFI",0
t_prime FCC "TOUCHES :",0
t_sans  FCC "SANS FAUTE : 500 !",0
t_haut  FCC "SCORE        RECORD",0
t_1     FCC "DETRUISEZ LES ESCADRILLES ENNEMIES",0
t_a     FCC "ABEILLE  50  PLONGE DROIT",0
t_p     FCC "PAPILLON 80  VOUS SUIT",0
t_b     FCC "BOSS    150  DEUX TIRS",0
t_k     FCC "FLECHES : BOUGER     ESPACE : TIRER",0
t_j     FCC "P : PAUSE    ECHAP : ABANDONNER",0
t_s     FCC "TIREZ POUR COMMENCER",0
t_r     FCC "RECORD",0
t_pause FCC "PAUSE   P : REPRENDRE   ECHAP : FINIR",0
t_drp   FCC "00",0
aide    FCB CYAN,20,180
        FDB t_1
        FCB BLANC,80,141
        FDB t_a
        FCB BLANC,80,121
        FDB t_p
        FCB BLANC,80,101
        FDB t_b
        FCB VERT,26,78
        FDB t_k
        FCB VERT,29,64
        FDB t_j
        FCB JAUNE,68,32
        FDB t_s
        FCB BLANC,84,16
        FDB t_r
        FCB 0

; efface un ennemi ou un éclat d'un seul pavé de 16 x 12, trois fois plus vite que trait par trait
bloc_e  FCB $47
        FCB 0,245,$43,$0B
        FCB 0,0,0,0
        FCB 0
        INCLUDE "../build/tourmente.inc"
loin_fin
