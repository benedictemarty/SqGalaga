; SPDX-License-Identifier: EUPL-1.2
; SQ GALAGA en fichier de disquette. Un DOS peut occuper C100-DFFF, la place du jeu : le programme se charge en 1000, puis se recopie par-dessus.
        INCLUDE "../build/disquette.equ"
        ORG $1000
        ORCC #$50
        LDS #$BF00
        LDX #copie
        LDU #$C100
dsq_l   LDD ,X++
        STD ,U++
        CMPX #copie_f
        BLO dsq_l
        JMP lance
copie
        INCLUDE "../build/programme.fcb"
copie_f
; les données se chargent directement à leur place
        ORG $4000
        INCLUDE "../build/donnees.fcb"
