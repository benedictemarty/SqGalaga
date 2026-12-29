; SPDX-License-Identifier: EUPL-1.2
; Tourmente, jeu de tir original pour le Squale : un chariot paratonnerre protège un village d'un orage vivant.
        INCLUDE "../build/depart.inc"

; ---------- réglages ----------
NENN    EQU 16                  ; ennemis d'un front
NTIR    EQU 2
NGOU    EQU 4
NECL    EQU 3
NMAI    EQU 5
YJOU    EQU 36                  ; haut du chariot
YMAI    EQU 19                  ; haut des maisons
PLEINE  EQU 8                   ; batterie pleine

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

debut   JSR prepare

; ---------- titre ----------
titre   JSR silence
        JSR efface
        LDA #$33
        STA taille
        LDA #JAUNE
        STA couleur
        LDX #t_titre
        LDA #47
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
titre_d LDX #grelon
        LDD #$3C97              ; x, y du haut
        JSR sprite
        LDX #nuage
        LDB #131
        JSR sprite
        LDX #cyclone
        LDB #111
        JSR sprite
        LDX #record             ; le record
        LDA #126
        LDB #16
        JSR nombre
        JSR mus_deb
titre_l JSR trame               ; attend que le tir soit relâché, puis appuyé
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
        CLR batterie
        LDA #3
        STA vies
        LDA #1
        LDX #maisons
        LDB #NMAI
part_m  STA ,X+
        DECB
        BNE part_m

nouveau JSR forme               ; un front se lève
        JSR annonce
reprend JSR decor
        LDA #$2A                ; voie B en bruit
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
        JSR eclair_f
        JSR affiche
        JSR bruits
        JSR commande
        TSTA
        LBNE pause
        JSR compte_m            ; plus de maison : perdu
        TSTA
        LBEQ perdu
        LDA touche_j
        LBNE blesse
        LDA vivants
        LBNE boucle
        LDA front
        ANDA #3
        CMPA #3
        LBEQ prime

; front dissipé : 50 points par maison debout, et une maison rebâtie
        JSR compte_m
        TFR A,B
gagne_b LDA #$50
        PSHS B
        JSR points
        PULS B
        DECB
        BNE gagne_b
        LDX #maisons
        LDB #NMAI
gagne_m LDA ,X+
        BEQ gagne_r
        DECB
        BNE gagne_m
        BRA gagne_s
gagne_r INC -1,X
gagne_s INC front
        LBNE nouveau
        DEC front               ; reste à 255
        LBRA nouveau

; fin d'une accalmie : dix points de plus par cerf-volant touché, 500 pour un sans-faute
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
        LDA abattus             ; en décimal codé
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
        LDA #30
        LDB #120
        JSR texte
        LDA #$11
        STA taille
        LDB #100
perdu_p JSR trame
        DECB
        BNE perdu_p
        LBRA titre

; garde le score s'il bat le record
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
; P ou Échap arrête le jeu ; ensuite P reprend, Échap abandonne. Le message tient entre le score et le front : rien n'y passe.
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
        LDD #$072A              ; de nouveau, voie B en bruit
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
; attend que P et Échap soient relâchées
lache   JSR trame
        BSR commande
        TSTA
        BNE lache
        RTS
; dans A : 1 pour P, 2 pour Échap
commande LDA #$BF               ; ligne de P
        STA CLAVA
        LDB CLAVB
        COMB
        ANDB #1
        LDA #$FD                ; ligne d'Échap
        STA CLAVA
        LDA CLAVB
        COMA
        ANDA #4
        LSRA
        PSHS B
        ORA ,S+
        RTS

; ---------- mise en place ----------
; remplit la table des ennemis avec la forme du front
forme   LDA front               ; un front sur quatre est une accalmie : les formes tournent sur les autres
        LSRA
        LSRA
        STA reste
        LDA front
        SUBA reste
        ANDA #3
        ASLA
        LDX #formes
        LDX A,X
        LDY #ennemis
        CLRB
forme_l LDA #1
        STA E_ETAT,Y
        CLR E_OY,Y
        BSR route
        LDA ,X+
        STA E_HX,Y
        LDA ,X+
        STA E_HY,Y
        LDA front
        ANDA #3
        CMPA #3
        BEQ forme_3
        LDA ,X+
forme_3 STA E_TYPE,Y            ; 3 : cerf-volant
        CMPA #2                 ; un cyclone encaisse deux tirs
        BEQ forme_2
        LDA #1
forme_2 STA E_V,Y
        LEAY E_L,Y
        INCB
        CMPB #NENN
        BNE forme_l
        STB vivants
        CLR abattus
        CLR balance
        CLR touche_j
        LDA #1
        STA sens
        LDA #117
        STA jx
        RTS

; trajectoire d'arrivée de l'ennemi numéro B, par escadrilles de quatre
route   PSHS B,X
        ANDB #3                 ; cinq pas entre deux ennemis, cinquante entre deux escadrilles
        LDA #5
        MUL
        STB E_T,Y
        LDB ,S
        LSRB
        LSRB
        PSHS B
        LDA #50
        MUL
        ADDB E_T,Y
        STB E_T,Y
        LDB front
        ANDB #3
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
        LDD ,X                  ; départ
        TST E_M,Y
        BEQ rou_2
        NEGA
        ADDA #240
rou_2   STD E_X,Y
        LDD 2,X
        STD E_P,Y
        CLR E_N,Y
        LDB front               ; ensuite : sa place, ou la sortie pour une accalmie
        ANDB #3
        LDA #4
        CMPB #3
        BNE rou_3
        CLRA
rou_3   STA E_S,Y
        PULS B,X,PC

; après une vie perdue : ceux qui attaquaient reprennent leur place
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
        LDA front               ; numéro à deux chiffres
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
        STB t_front+6
        STA t_front+7
        LDA #$22
        STA taille
        LDA #CYAN
        STA couleur
        LDX #t_front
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
        LDY #air                ; quelques notes qui montent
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

; efface et retrace tout ; les ennemis se retracent ensuite d'eux-mêmes
decor   JSR efface
        LDA #$11
        STA taille
        CLRA
        LDX #tir_t              ; tirs, gouttes et éclats
        LDB #NTIR*2+NGOU*2+NECL*3
decor_v STA ,X+
        DECB
        BNE decor_v
        STA ec_t
        STA cadence
        STA s_tir
        STA s_bruit
        LDY #ennemis
        LDB #NENN
decor_e CLR E_OY,Y
        LEAY E_L,Y
        DECB
        BNE decor_e
        LDA #90
        STA delai
        STA delai_g
        JSR attente             ; le sol
        LDA #VERT
        STA REG1
        CLR XH
        CLR XL
        LDA #6
        STA YL
        CLR DELTAY
        LDA #255
        STA DELTAX
        LDA #$18
        STA EF
        LDY #maisons
        LDU #placem
        LDB #NMAI
decor_m PSHS B
        LDA ,U+
        LDB ,Y+
        BEQ decor_n
        LDX #maison
        LDB #YMAI
        JSR sprite
decor_n PULS B
        DECB
        BNE decor_m
        LDX #chariot
        LDA jx
        LDB #YJOU
        JSR sprite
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

; ---------- chariot ----------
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
        LDX #chariot_g1
        JSR sprite
        BRA jou_t
jou_d   BITA #T_DROITE
        BEQ jou_t
        LDA jx
        CMPA #237
        BHS jou_t
        ADDA #3
        STA jx
        LDX #chariot_g0
        JSR sprite
jou_t   LDA tic                 ; dessin entier de temps en temps : répare les trous
        ANDA #3
        BNE jou_f
        LDA jx
        LDB #YJOU
        LDX #chariot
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
jou_e   LDA appui
        BITA #T_HAUT
        BEQ jou_r
        LDA batterie
        CMPA #PLEINE
        BLO jou_r
        JMP eclair
jou_r   RTS

; ---------- éclair de la batterie : foudroie toute la colonne ----------
eclair  CLR batterie
        INC change
        LDA jx
        ADDA #5
        STA ec_x
        LDA #8
        STA ec_t
        LDA #15
        STA s_bruit
        LDA #JAUNE
        BSR zigzag
        LDY #ennemis
        LDB #NENN
ecl_l   LDA E_ETAT,Y
        CMPA #2
        BLO ecl_s
        LDA E_X,Y               ; à moins de 16 points de la colonne
        ADDA #5
        SUBA ec_x
        BHS ecl_p
        NEGA
ecl_p   CMPA #16
        BHS ecl_s
        PSHS B
        JSR tue
        PULS B
ecl_s   LEAY E_L,Y
        DECB
        BNE ecl_l
        RTS
; à chaque image : efface l'éclair quand son temps est passé
eclair_f LDA ec_t
        BEQ ecl_r
        DEC ec_t
        BNE ecl_r
        LDA #NOIR
zigzag  PSHS A
        JSR attente
        PULS A
        STA REG1
        CLR XH
        LDA ec_x
        BSR zig_1
        LDA ec_x
        INCA
zig_1   JSR attente
        STA XL
        LDA #YJOU+4
        STA YL
        LDA #6
        STA DELTAX
        LDA #19
        STA DELTAY
        LDB #5
zig_2   JSR attente
        LDA #$11                ; vers la droite en montant
        STA EF
        JSR attente
        LDA #$13                ; vers la gauche en montant
        STA EF
        DECB
        BNE zig_2
        JSR attente
        CLR DELTAY
ecl_r   RTS

; ---------- tirs du chariot ----------
tirs    LDU #tir_t
        LDB #NTIR
tirs_l  PSHS B
        LDB 1,U
        BEQ tirs_s
        ADDB #6
        CMPB #238
        BHS tirs_f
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
        CMPA #17                ; sans signe : à gauche aussi, c'est dehors
        BHS tirs_n
        LDA E_Y,Y
        ADDA #6                 ; le tir a avancé de six points
        SUBA 1,U
        CMPA #24
        BHS tirs_n
        LDD ,U                  ; touché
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
        BRA tirs_s
tirs_f  LDD ,U
        CLR 1,U
        LDX #tir_e
        JSR sprite
tirs_s  PULS B
        LEAU 2,U
        DECB
        BNE tirs_l
        RTS

; l'ennemi Y disparaît : points, batterie, éclat
tue     LDA E_ETAT,Y
        STA en_vol
        CLR E_ETAT,Y
        DEC vivants
        INC abattus
        LDB E_TYPE,Y
        LDX #valeurs
        LDA B,X
        JSR points
        LDB E_TYPE,Y            ; en vol : points doublés
        CMPB #3
        BEQ tue_v
        LDA en_vol
        CMPA #3
        BLO tue_v
        LDX #valeurs
        LDA B,X
        JSR points
tue_v   LDA batterie
        CMPA #PLEINE
        BHS tue_b
        INC batterie
tue_b   LDA #11
        STA s_bruit
        JSR efface_e
        LDX #ecl_t
        LDB #NECL
tue_l   TST 2,X
        BEQ tue_e
        LEAX 3,X
        DECB
        BNE tue_l
        RTS
tue_e   LDA #9
        STA 2,X
        LDD E_X,Y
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
        LDX #eclat_e
        JSR sprite
ecls_s  LEAU 3,U
        DEC reste
        BNE ecls_l
        RTS

; ---------- ennemis ----------
; trace l'ennemi Y à sa place, après l'avoir effacé de l'ancienne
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
        LDB E_TYPE,Y
        ASLB
        LDX #effaces
        LDX B,X
        LDD E_OX,Y
        CLR E_OY,Y
        JMP sprite
eff_r   RTS

; le front se balance : quatre ennemis par image, chacun son tour
rang    LDA tic
        ANDA #7
        BNE rang_0
        LDA balance
        ADDA sens
        STA balance
        CMPA #12
        BEQ rang_i
        CMPA #-12
        BNE rang_0
rang_i  NEG sens
rang_0  LDA tic
        ANDA #3
        LDB #4*E_L
        MUL
        LDY #ennemis
        LEAY D,Y
        LDB #4
rang_l  PSHS B
        LDA E_ETAT,Y
        CMPA #2
        BNE rang_s
        LDA E_HX,Y
        ADDA balance
        LDB E_HY,Y
        STD E_X,Y
        BSR trace_e
rang_s  PULS B
        LEAY E_L,Y
        DECB
        BNE rang_l
        RTS

; ceux qui volent : une image sur deux, par moitiés, ce qui en permet le double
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

; un pas de l'ennemi Y
pas     LDA E_ETAT,Y
        CMPA #1
        BNE pas_4
        LDA E_T,Y               ; attend son tour
        BEQ pas_d
        DEC E_T,Y
        RTS
pas_d   LDA #5
        STA E_ETAT,Y
        RTS
pas_4   CMPA #4
        BNE pas_5
        BSR retour
        LDA E_ETAT,Y
        CMPA #4
        BNE pas_t
        BSR retour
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
        LDA E_T,Y               ; chacun lâche une goutte en plongeant
        CMPA #3
        BNE pas_c
        JSR pleut
pas_c   JSR trace_e
        LDA E_Y,Y               ; contre le chariot ?
        CMPA #YJOU+11
        BHI pas_r
        LDA E_X,Y
        SUBA jx
        BHS pas_b
        NEGA
pas_b   CMPA #12
        BHS pas_r
        INC touche_j
pas_r   RTS

; un pas de trajectoire ; au bout, l'état E_S, ou la sortie s'il est nul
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
        ADDA balance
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
; B avance de deux vers A ; rend A nul si B y est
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

; grêlon : fond sur une maison
v_grelon LDA E_CIB,Y
        LDB E_X,Y
        BSR vers
        LDA E_CIB,Y
        BSR vers
        STB E_X,Y
        LDA E_Y,Y
        SUBA #6
        STA E_Y,Y
        CMPA #YMAI+13
        BHS ret_r
        JSR efface_e            ; il s'écrase, et repart du ciel
        LDA #236
        STA E_Y,Y
        INC E_ETAT,Y
        LDX #maisons
        LDU #placem
        LDB #NMAI
        STB reste
gre_l   LDA ,U+
        SUBA E_X,Y
        BHS gre_p
        NEGA
gre_p   CMPA #10
        BHS gre_s
        TST ,X
        BEQ gre_s
        CLR ,X
        LDA #14
        STA s_bruit
        LDA -1,U
        LDB #YMAI
        LDX #maison_e
        JMP sprite
gre_s   LEAX 1,X
        DEC reste
        BNE gre_l
        RTS

; nuage : descend au-dessus du chariot et pleut
v_nuage LDA jx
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
        BNE nua_1
        JSR pleut
nua_1   LDA E_Y,Y
        CMPA #100
        BHI nua_r
        INC E_ETAT,Y
nua_r   RTS

; cyclone : descend en larges lacets
v_cyclone LDA E_T,Y
        BITA #8
        BNE cyc_g
        LDA E_X,Y
        CMPA #234
        BHS cyc_d
        ADDA #6
        BRA cyc_x
cyc_g   LDA E_X,Y
        CMPA #6
        BLO cyc_d
        SUBA #6
cyc_x   STA E_X,Y
cyc_d   LDA E_Y,Y
        SUBA #4
        STA E_Y,Y
        CMPA #YMAI+13
        BHS nua_r
        JSR efface_e
        LDA #236
        STA E_Y,Y
        INC E_ETAT,Y
        RTS

; ---------- qui attaque, et quand ----------
attaque LDA arrivent            ; pas avant que tous soient en place
        BNE att_r
        DEC delai_g             ; une goutte tombe du front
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
        LDA front               ; de plus en plus vite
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
        CMPA #2
        BHS att_r
        BSR choisit
        BEQ att_r
        LDB #1                  ; seul au premier front, puis à deux ; un cyclone emmène un voisin de plus
        LDA front
        BEQ att_e
        INCB
att_e   LDA E_TYPE,Y
        CMPA #2
        BNE att_f
        INCB
att_f   STB escorte
att_g   LDA E_ETAT,Y
        CMPA #2
        BNE att_h
        BSR lance
att_h   LEAY E_L,Y
        CMPY #ennemis+NENN*E_L
        BHS att_r
        DEC escorte
        BNE att_g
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
        JSR alea                ; un grêlon vise une maison
        ANDA #7
        CMPA #NMAI
        BLO att_c
        SUBA #NMAI
att_c   LDX #placem
        LDA A,X
        STA E_CIB,Y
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

; une goutte sous l'ennemi Y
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
        LDX #goutte
        JMP sprite

gouttes LDU #gou_t
        LDB #NGOU
        STB reste
gou_l   LDB 1,U
        BEQ gou_s
        LDA ,U
        SUBB #3
        CMPB #YMAI+7
        BLO gou_f
        STB 1,U
        LDX #goutte_g0
        JSR sprite
        CMPB #YJOU
        BHI gou_s
        INCA                    ; à hauteur du chariot
        SUBA jx
        CMPA #17
        BHS gou_s
        INC touche_j
        BRA gou_s
gou_f   ADDB #3
        CLR 1,U
        LDX #goutte_e
        JSR sprite
gou_s   LEAU 2,U
        DEC reste
        BNE gou_l
        RTS

; nombre de maisons debout, dans A
compte_m LDX #maisons
        LDB #NMAI
        CLRA
com_l   ADDA ,X+
        DECB
        BNE com_l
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
; ajoute A, en décimal codé, au score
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
        LDX #vies
        LDA #188
        JSR deux
        LDB #0                  ; batterie : huit cases
        LDA #207
aff_b   PSHS B
        CMPB batterie
        BLO aff_p
        LDB #$4E                ; case vide, bleu sombre
        BRA aff_c
aff_p   LDB #JAUNE
        PSHS A
        LDA batterie
        CMPA #PLEINE
        PULS A
        BLO aff_c
        LDB #ROUGE              ; pleine : prête
aff_c   JSR attente
        STB REG1
        STA XL
        LDB #246
        STB YL
        LDB #$11
        STB CSIZE
        LDB #$0A
        STB EF
        ADDA #6
        PULS B
        INCB
        CMPB #PLEINE
        BNE aff_b
        JSR attente
        CLR XH
aff_r   RTS

; six chiffres en X, à la place A, B
nombre  JSR deux
        ADDA #12
        JSR deux
        ADDA #12
; deux chiffres de l'octet X ; A et B gardés, X avance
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
; chiffre A à la place rangée sur la pile, derrière l'adresse de retour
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
        LDA #$0A                ; un pavé noir dessous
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

; texte X, à la place A, B, de grandeur « taille »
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
bruits  LDA s_tir               ; voie A : un sifflement qui descend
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
bru_a   LDA s_bruit             ; voie B : un grondement qui s'éteint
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
; huit mesures de huit croches, en boucle : chant sur la voie A, arpège sur la B, basse sur la C ; à appeler à chaque image
mus_deb CLR mus_n
        LDA #1
        STA mus_t
        RTS
musique DEC mus_t
        BNE mus_e
        LDA #9                  ; une croche : neuf images
        STA mus_t
        LDB mus_n
        LDX #chant
        ABX
        LDB ,X                  ; note nulle : la précédente s'éteint
        BEQ mus_h
        LDX #hauteurs
        ABX
        LDX ,X
        CLRA
        BSR voix
        LDA #13
        STA mus_v
mus_h   LDB mus_n               ; l'accord de la mesure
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
        LDB mus_n               ; basse : un temps sur deux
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
mus_e   LDX #mus_v              ; volumes, puis extinction d'un cran toutes les deux images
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
; période X sur la voie dont le premier registre est A
voix    PSHS X
        LDB 1,S
        JSR son
        INCA
        LDB ,S
        JSR son
        PULS X,PC

; ---------- données ----------
; périodes ; chaque nom est la place dans la table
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
; basse, quinte, puis les trois notes de l'arpège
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
dessins FDB grelon,nuage,cyclone,cerf
effaces FDB grelon_e,nuage_e,cyclone_e,cerf_e
allures FDB v_grelon,v_nuage,v_cyclone,v_nuage
valeurs FCB $10,$20,$50,$10
; trajectoires : x et y de départ, puis morceaux ; un morceau : nombre de pas, dx, dy ; zéro termine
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
; par front, une par escadrille : deux fois la trajectoire, plus un pour le miroir
routes  FCB 0,1,2,3
        FCB 2,1,3,0
        FCB 1,1,2,2
        FCB 4,5,6,7
placem  FCB 20,70,120,170,220
formes  FDB f_coin,f_anneau,f_cellules,f_averse
; x, y du haut, sorte
f_coin  FCB 24,160,0,48,172,0,72,184,0,96,196,0,120,196,0,144,184,0,168,172,0,192,160,0
        FCB 24,182,0,48,194,1,72,206,1,96,218,2,120,218,2,144,206,1,168,194,1,192,182,0
f_anneau FCB 184,184,0,174,206,1,148,222,1,112,228,2,76,222,1,50,206,1,40,184,0,50,162,0
        FCB 76,146,0,112,140,0,148,146,0,174,162,0,86,184,1,112,196,2,138,184,1,112,170,1
f_cellules FCB 32,220,1,56,220,1,80,220,1,32,200,0,56,200,2,80,200,0,44,180,0,68,180,0
        FCB 144,190,1,168,190,1,192,190,1,144,170,0,168,170,2,192,170,0,156,150,0,180,150,0
f_averse FCB 24,228,2,48,218,1,72,208,1,96,198,1,120,188,1,144,178,1,168,168,1,192,158,2
        FCB 24,194,0,48,184,0,72,174,0,96,164,0,120,154,0,144,144,0,168,134,0,192,124,0
air     FDB 332,279,249,186,209,166,0

t_titre FCC "TOURMENTE",0
t_perdu FCC "LE VILLAGE PLIE",0
t_front FCC "FRONT 00",0
t_calme FCC "ACCALMIE",0
t_prime FCC "TOUCHES :",0
t_sans  FCC "SANS FAUTE : 500 !",0
t_haut  FCC "SCORE        RECORD       VIES",0
t_1     FCC "L'ORAGE EST VIVANT. LE VILLAGE, NON.",0
t_g     FCC "GRELON   10  VISE LE VILLAGE",0
t_n     FCC "NUAGE    20  PLEUT SUR VOUS",0
t_c     FCC "CYCLONE  50  DEUX TIRS",0
t_k     FCC "FLECHES : ROULER    ESPACE : TIRER",0
t_b     FCC "BATTERIE PLEINE, FLECHE HAUT : FOUDRE",0
t_p     FCC "P : PAUSE    ECHAP : ABANDONNER",0
t_pause FCC "PAUSE   P : REPRENDRE   ECHAP : FINIR",0
t_s     FCC "TIREZ POUR COMMENCER",0
t_r     FCC "RECORD",0
aide    FCB CYAN,20,180
        FDB t_1
        FCB BLANC,80,141
        FDB t_g
        FCB BLANC,80,121
        FDB t_n
        FCB BLANC,80,101
        FDB t_c
        FCB VERT,26,78
        FDB t_k
        FCB VERT,17,64
        FDB t_b
        FCB VERT,29,50
        FDB t_p
        FCB JAUNE,68,32
        FDB t_s
        FCB BLANC,84,16
        FDB t_r
        FCB 0

record  FCB 0,$10,0
hasard  FCB 73
vies    RMB 1
mus_n   RMB 1                   ; croche, 0 à 63
mus_t   RMB 1                   ; images avant la suivante
mus_v   RMB 3                   ; volumes
score   RMB 3
front   RMB 1
batterie RMB 1
maisons RMB NMAI
vivants RMB 1
touche_j RMB 1
jx      RMB 1
appui   RMB 1
tic     RMB 1
cadence RMB 1
balance RMB 1
sens    RMB 1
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
ec_x    RMB 1
ec_t    RMB 1
s_tir   RMB 1
s_bruit RMB 1
tir_t   RMB NTIR*2              ; ces trois tables se suivent : « decor » les vide ensemble
gou_t   RMB NGOU*2
ecl_t   RMB NECL*3
ennemis RMB NENN*E_L
        INCLUDE "../build/tourmente.inc"
        INCLUDE "../build/sprites.inc"
        INCLUDE "../build/outils.inc"
