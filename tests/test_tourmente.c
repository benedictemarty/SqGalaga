/* SPDX-License-Identifier: EUPL-1.2 */
/* SQ GALAGA sur la machine entière : test_tourmente CARTOUCHE SYMBOLES CASSETTE PARTIE, PARTIE valant regles, capture, defis, ambiance, joueur ou cassette. Règles, écran, capture, défis et scores, étoiles et sons, cadence, joueur automatique. */
#include "check.h"
#include "squale.h"
#include <stdlib.h>
#include <string.h>

enum { GAUCHE = 1, DROITE = 2, TIR = 4, HAUT = 8, PAUSE = 16, ECHAP = 32, NENN = 32, TAILLE = 16 };
static squale_t *m;
static struct { char nom[32]; unsigned v; } s[1024];
static int ns;

static unsigned S(const char *n)
{
    for (int i = 0; i < ns; i++) if (!strcmp(s[i].nom, n)) return s[i].v;
    printf("symbole absent : %s\n", n);
    exit(1);
}
static int o(const char *n) { return m->ram[S(n)]; }
static void met(const char *n, int v) { m->ram[S(n)] = (uint8_t)v; }
static uint8_t *env(int i) { return m->ram + S("ennemis") + TAILLE * i; }
static int score(void) { const uint8_t *p = m->ram + S("score"); int n = 0; for (int i = 0; i < 3; i++) n = n * 100 + (p[i] >> 4) * 10 + (p[i] & 15); return n; }
static int compte(int c, int y0, int y1) { int n = 0; for (int y = y0; y < y1; y++) for (int x = 0; x < 256; x++) n += (m->gdp.vram[(255 - y) << 8 | x] & 15) == c; return n; }
static void images(int n, int t)
{
    key_set(m, 5, 7, t & GAUCHE); key_set(m, 6, 7, t & DROITE); key_set(m, 4, 4, t & TIR); key_set(m, 0, 7, t & HAUT); key_set(m, 0, 6, t & PAUSE); key_set(m, 2, 1, t & ECHAP);
    while (n--) { squale_frame(m); m->audio_len = 0; }
}
static void demarre(const char *cart) { squale_reset(m); CHECK(squale_load_cart(m, cart)); images(200, 0); }
static void calme(void) { met("delai", 255); met("delai_g", 255); }
static void dieu(void) { calme(); met("touche_j", 0); int g = S("gou_t"); for (int i = 0; i < 8; i++) m->ram[g+i] = 0; }
static int tous_en_place(void) { for (int i = 0; i < NENN; i++) if (env(i)[0] != 2) return 0; return 1; }
static void commence(void)
{
    images(30, 0); images(6, TIR);
    for (int i = 0; i < 2500; i++) { calme(); images(1, 0); if (tous_en_place()) break; }
    calme();
    CHECK(tous_en_place());
}
static void compte_front(int n[8])                           /* points de chaque couleur du front, le moins sur seize images : hors d'un tracé en cours */
{
    for (int c = 0; c < 8; c++) n[c] = 1 << 20;
    for (int i = 0; i < 16; i++) { dieu(); images(1, 0); for (int c = 0; c < 7; c++) { int k = compte(c, 40, 236); if (k < n[c]) n[c] = k; } }
}
static void copie(const char *n) { CHECK(squale_screenshot(m, n)); }

static void regles(char **v)
{
    demarre(v[1]);
    CHECK(compte(4, 200, 235) > 200);                       /* le titre en cyan */
    copie("build/titre.ppm");

    /* musique : soixante-quatre croches de sept images, en boucle, trois voies justes */
    static const int accord[8][2] = {{1253, 836}, {836, 558}, {745, 497}, {939, 626}, {1253, 836}, {836, 558}, {939, 626}, {1253, 836}};
    int vues[64] = {0}, n0 = o("mus_n"), changes = 0, fort = 0;
    for (int i = 0; i < 64 * 7; i++) {
        int n = o("mus_n"); images(1, 0);
        const uint8_t *a = m->ay.reg;
        if (o("mus_n") == n) continue;
        CHECK_EQ(o("mus_n"), (n + 1) & 63); changes++; vues[n] = 1;
        if (!(n & 1)) CHECK_EQ(a[4] | (a[5] & 15) << 8, accord[n >> 3][n >> 1 & 1]);
        CHECK((a[2] | (a[3] & 15) << 8) >= 249); fort += (a[8] & 15) > 8;
        CHECK_EQ(a[7] & 0x3F, 0x38);
    }
    CHECK_EQ(changes, 64); CHECK_EQ(o("mus_n"), n0); CHECK(fort > 20);
    for (int i = 0; i < 64; i++) CHECK(vues[i]);
    commence();
    copie("build/jeu.ppm");
    CHECK_EQ(o("vies"), 3); CHECK_EQ(score(), 0);

    /* déplacements et bords */
    int x = o("jx"); images(10, DROITE); CHECK(o("jx") > x); images(120, DROITE); CHECK_EQ(o("jx"), 237);
    calme(); images(120, GAUCHE); CHECK_EQ(o("jx"), 3); calme();
    images(8, 0);

    /* manette 1 */
    m->joy[0] = JOY_RIGHT; images(5, 0); CHECK(o("jx") > 3); m->joy[0] = JOY_LEFT; images(10, 0); CHECK_EQ(o("jx"), 3);
    met("jx", 120); m->joy[0] = JOY_FIRE; images(3, 0); CHECK(m->ram[S("tir_t") + 1]); images(60, 0); m->joy[0] = 0; images(60, 0); met("jx", 3);
    m->joy[0] = 0; images(2, 0); calme();

    /* pause : tout s'arrête, sans son ; la reprise ne laisse pas de trace du message */
    images(5, PAUSE); images(10, 0);
    int tic = o("tic"); images(100, GAUCHE | DROITE | TIR);
    CHECK_EQ(o("tic"), tic); CHECK(compte(1, 238, 246) > 100);
    for (int i = 8; i < 11; i++) CHECK_EQ(m->ay.reg[i] & 15, 0);
    copie("build/pause.ppm");
    images(3, 0); images(5, PAUSE); CHECK_EQ(o("tic"), tic);
    images(20, 0); CHECK(o("tic") != tic); CHECK_EQ(compte(7, 238, 246), 256 * 8); CHECK_EQ(m->ay.reg[7] & 0x3F, 0x2A);
    images(5, ECHAP); images(10, 0); tic = o("tic"); images(30, 0); CHECK_EQ(o("tic"), tic);
    images(5, PAUSE); images(10, 0); CHECK(o("tic") != tic); calme();

    /* un tir abat une abeille : 50 points */
    met("jx", env(15)[2]); images(3, TIR); images(40, 0);
    CHECK_EQ(score(), 50); CHECK_EQ(o("vivants"), NENN - 1);

    /* en vol, les points doublent */
    calme(); { uint8_t *e = env(14); e[0] = 3; e[8] = 10; e[9] = 170; e[2] = 170; e[3] = 90; met("jx", 171); images(3, TIR); images(12, 0); CHECK_EQ(e[0], 0); CHECK_EQ(score(), 150); }

    /* un ennemi qui décroche vire, plonge, puis revient à sa place */
    int front0[8], front1[8]; images(60, 0); compte_front(front0);
    calme(); met("jx", 120); images(4, 0); met("delai", 1); images(3, 0); met("jx", 3);
    int parti = -1; for (int i = 0; i < NENN; i++) if (env(i)[0] == 5) parti = i;
    CHECK(parti >= 0);
    if (parti >= 0) {
        uint8_t *e = env(parti); int haut = e[7], monte = 0, plonge = 0;
        for (int i = 0; i < 500 && e[0] != 2; i++) { dieu(); images(1, 0); monte |= e[3] > haut; plonge |= e[3] < 110; }
        CHECK(monte); CHECK(plonge); CHECK_EQ(e[0], 2);
    }
    for (int i = 0; i < 500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    for (int i = 0; i < 24; i++) { dieu(); images(1, 0); }
    compte_front(front1); for (int c = 0; c < 7; c++) CHECK_EQ(front1[c], front0[c]);        /* ni trou, ni trace */
    calme();

    /* une bombe sur le fighter coûte une vie */
    calme(); m->ram[S("gou_t")] = (uint8_t)(o("jx") + 7); m->ram[S("gou_t") + 1] = 60;
    images(90, 0); CHECK_EQ(o("vies"), 2);

    /* front dissipé : stage suivant, sans prime */
    images(60, 0); calme();
    int avant = score();
    for (int i = 0; i < NENN; i++) env(i)[0] = 0;
    met("vivants", 0); images(20, 0);
    CHECK_EQ(score(), avant); CHECK_EQ(o("front"), 1);

    /* plus de vie : bilan, puis retour au titre ; un petit score n'entre pas au tableau */
    images(200, 0); for (int i = 0; i < 2500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    m->ram[S("score") + 1] = 1;
    met("vies", 1); met("touche_j", 1); images(100, 0); copie("build/bilan.ppm"); images(300, 0);
    CHECK_EQ(m->ram[S("record") + 1], 0x10); CHECK(compte(4, 200, 235) > 200);

    /* abandon : Échap deux fois */
    commence(); images(5, ECHAP); images(10, 0); images(5, ECHAP); images(60, 0);
    CHECK_EQ(m->ram[S("record") + 1], 0x10); CHECK(compte(4, 200, 235) > 200);
    int n = o("mus_n"); images(20, 0); CHECK(o("mus_n") != n);
}

/* ---------- défis, points, bilan, tableau ---------- */
static squale_t *depart;                                     /* front en place, aucune attaque : chaque essai en repart */
static void repart(void) { memcpy(m, depart, sizeof *m); }
static void depart_ici(void) { if (!depart) depart = malloc(sizeof *depart); memcpy(depart, m, sizeof *m); }
static void vide_front(void) { for (int i = 0; i < 40; i++) env(i)[0] = 0; met("vivants", 0); }
static void score_a(int a, int b, int c) { uint8_t *p = m->ram + S("score"); p[0] = (uint8_t)a; p[1] = (uint8_t)b; p[2] = (uint8_t)c; }
static void vise(int i)                                      /* un tir juste sous l'ennemi i */
{
    int t = S("tir_t"); m->ram[t] = (uint8_t)(env(i)[2] + 7); m->ram[t + 1] = (uint8_t)(env(i)[3] - 6);
}
static int joue_defi(int front, int tire, int *hors, int *rates, int *pas)    /* va au stage front + 1 ; rend le nombre d'abattus */
{
    met("front", front - 1); vide_front(); images(10, 0); CHECK_EQ(o("front"), front); CHECK_EQ(o("nenn"), 40);
    score_a(0, 0, 0); met("vies", 3); int arret = 0;
    uint8_t ex[40][2] = {{0}}, vu[40] = {0};
    for (int i = 0; i < 1500 && o("vivants"); i++) {
        int t0 = o("tic");
        if (tire && !(i & 1)) for (int k = 0; k < 40; k++) if (env(k)[0] == 5 && env(k)[3] > 60 && env(k)[2] < 240 && vu[k] > 3) { vise(k); break; }
        images(1, 0);
        if (pas) { if (o("tic") == t0) arret++; else { ++*pas; if (arret <= 3) *rates += arret; arret = 0; } }
        CHECK_EQ(o("touche_j"), 0);
        for (int k = 0; k < 4; k++) CHECK_EQ(m->ram[S("gou_t") + 2 * k + 1], 0);
        for (int k = 0; k < 40; k++) {
            uint8_t *e = env(k);
            if (e[0] == 5) { vu[k]++; CHECK(e[1] >= 3 && e[1] <= 5); CHECK(e[2] <= 240); CHECK(e[3] >= 60 && e[3] <= 237); ex[k][0] = e[2]; ex[k][1] = e[3]; if (vu[k] > 200) vu[k] = 200; }
            if (!e[0] && vu[k] && !tire) { *hors += ex[k][0] > 12 && ex[k][0] < 228 && ex[k][1] < 228; vu[k] = 0; }
        }
        if (i == 150 && front == 2 && !tire) copie("build/defi.ppm");
        if (failures) return -1;
    }
    CHECK_EQ(o("vies"), 3); return o("abattus");
}

static void defis(char **v)
{
    static const int fronts[6] = {2, 6, 10, 14, 18, 26}, palier[6] = {1000, 1000, 1500, 1500, 2000, 3000};
    demarre(v[1]); CHECK_EQ(o("page"), 0); copie("build/titre_a.ppm");
    images(256, 0); CHECK_EQ(o("page"), 1); copie("build/titre_b.ppm");
    commence();
    /* les stages 3, 7, 11, 15 sont des défis, pas les autres */
    for (int f = 1; f < 17; f++) { met("front", f - 1); vide_front(); images((f & 3) == 3 ? 140 : 5, 0); CHECK_EQ(o("front"), f); CHECK_EQ(o("nenn"), (f & 3) == 2 ? 40 : 32); images(100, 0); }

    /* sans tirer : les quarante traversent sans danger et sortent par un bord */
    int rates = 0, pas = 0;
    for (int k = 0; k < 4; k++) { int hors = 0; CHECK_EQ(joue_defi(fronts[k], 0, &hors, &rates, &pas), 0); CHECK_EQ(hors, 0); CHECK_EQ(score(), 0); images(300, 0); }
    printf("défis : %d images manquées pour %d pas de jeu\n", rates, pas); CHECK(rates * 10 < pas);

    /* sans-faute : cent points chacun, une prime par vague, puis 10 000 */
    for (int k = 0; k < 6; k++) {
        int hors = 0; CHECK_EQ(joue_defi(fronts[k], 1, &hors, NULL, NULL), 40);
        images(3, 0); images(60, 0); if (!k) copie("build/sansfaute.ppm");
        CHECK_EQ(score(), 4000 + 5 * palier[k] + 10000); images(250, 0); CHECK_EQ(o("front"), fronts[k] + 1);
    }
    /* défi incomplet : cent points de plus par touché, sans prime de vague */
    int hors = 0; joue_defi(2, 0, &hors, NULL, NULL); images(300, 0);
    met("front", 1); vide_front(); images(260, 0); score_a(0, 0, 0); vide_front(); met("abattus", 23); images(60, 0); copie("build/defi_fin.ppm");
    CHECK_EQ(score(), 2300); images(300, 0);

    /* points : en place, en vol, et boss selon ses escortes */
    met("front", 3); vide_front(); images(200, 0); for (int i = 0; i < 2500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    CHECK(tous_en_place()); depart_ici();
    static const struct { int i, etat, escortes, points; } cas[] = {{20, 2, 0, 50}, {20, 3, 0, 100}, {5, 2, 0, 80}, {5, 3, 0, 160}, {1, 2, 0, 150}, {1, 3, 0, 400}, {1, 3, 1, 800}, {1, 3, 2, 1600}, {1, 4, 0, 400}};
    for (unsigned k = 0; k < sizeof cas / sizeof *cas; k++) {
        repart(); score_a(0, 0, 0); uint8_t *e = env(cas[k].i); e[10] = 1;
        for (int i = 0; i < NENN; i++) if (i != cas[k].i) env(i)[0] = 0;
        if (cas[k].etat != 2) { e[0] = (uint8_t)cas[k].etat; e[2] = 100; e[3] = 160; }
        for (int i = 0; i < cas[k].escortes; i++) { uint8_t *p = env(6 + i); p[0] = 3; p[2] = (uint8_t)(20 + 180 * i); p[3] = 190; p[9] = (uint8_t)((S("ennemis") + TAILLE * cas[k].i) | 1); }
        vise(cas[k].i); calme(); images(4, 0); CHECK_EQ(e[0], 0); CHECK_EQ(score(), cas[k].points);
    }
    /* un vrai départ de boss donne bien 1600 */
    int seize = 0;
    for (int g = 0; g < 256 && !seize; g++) {
        repart(); met("hasard", g); met("delai", 1); images(3, 0);
        for (int b = 0; b < 4; b++) if (env(b)[0] == 5) { score_a(0, 0, 0); for (int i = 12; i < NENN; i++) env(i)[0] = 0; env(b)[10] = 1; images(12, 0); vise(b); images(4, 0); CHECK_EQ(score(), 1600); seize = 1; }
    }
    CHECK(seize);

    /* bilan : tirs partis, tirs au but, précision */
    repart(); memset(m->ram + S("tires"), 0, 4);
    images(2, TIR); images(60, 0); CHECK_EQ(m->ram[S("tires") + 1], 1); CHECK_EQ(m->ram[S("buts") + 1], 1);
    static const int bil[][3] = {{0, 0, 0}, {1, 1, 100}, {3, 1, 33}, {200, 150, 75}, {511, 510, 99}, {5000, 2500, 50}, {5000, 5000, 100}};
    for (unsigned k = 0; k < sizeof bil / sizeof *bil; k++) {
        repart(); score_a(0, 0, 0);
        m->ram[S("tires")] = (uint8_t)(bil[k][0] >> 8); m->ram[S("tires") + 1] = (uint8_t)bil[k][0]; m->ram[S("buts")] = (uint8_t)(bil[k][1] >> 8); m->ram[S("buts") + 1] = (uint8_t)bil[k][1];
        met("vies", 1); met("touche_j", 1); images(80, 0); CHECK_EQ(atoi((char *)m->ram + S("ligne")), bil[k][2]);
        int bord = 0; for (int y = 40; y < 200; y++) for (int x = 0; x < 256; x++) bord += (x < 70 || x > 190) && (m->gdp.vram[(255 - y) << 8 | x] & 15) != 7;
        CHECK_EQ(bord, 0);
        if (k == 3) copie("build/bilan.ppm");
    }

    /* tableau : on entre à sa place, les autres descendent, puis on signe */
    static const struct { int c; const char *noms; int rang; } entre[] = {{0x05, "BZA", 3}, {0x50, "AAA", 0}, {0x10, NULL, 0}};
    repart();
    for (int k = 0; k < 2; k++) {
        if (k) { images(30, 0); commence(); }
        score_a(0, entre[k].c, 0); met("vies", 1); met("touche_j", 1); images(330, 0);
        copie("build/initiales.ppm");
        if (!k) { images(2, DROITE); images(12, 0); images(2, TIR); images(4, 0); images(2, GAUCHE); images(12, 0); }
        else { images(2, TIR); images(4, 0); }
        images(2, TIR); images(4, 0); if (k) images(1, 0);
        images(2, TIR); images(60, 0);
        const uint8_t *t = m->ram + S("record") + 6 * entre[k].rang;
        CHECK_EQ(t[1], entre[k].c); CHECK(!memcmp(t + 3, entre[k].noms, 3)); CHECK(compte(4, 200, 235) > 200); CHECK_EQ(o("page"), 1);
        if (k) copie("build/tableau.ppm");
    }
    static const int fin[5] = {0x50, 0x10, 0x08, 0x06, 0x05};
    for (int i = 0; i < 5; i++) CHECK_EQ(m->ram[S("record") + 6 * i + 1], fin[i]);
    images(30, 0); commence(); m->ram[S("score") + 1] = 0x05; images(5, ECHAP); images(10, 0); images(5, ECHAP); images(60, 0);
    CHECK_EQ(m->ram[S("record") + 25], 0x05); CHECK(compte(4, 200, 235) > 200);           /* égalité : le premier arrivé reste */
}

static int captif(void) { return m->ram[S("capte")] << 8 | m->ram[S("capte") + 1]; }
static void donne_captif(int i) { unsigned a = S("ennemis") + TAILLE * i; m->ram[S("capte")] = (uint8_t)(a >> 8); m->ram[S("capte") + 1] = (uint8_t)a; }
static void plonge(int i, int x, int y) { uint8_t *e = env(i); e[0] = 3; e[2] = e[9] = (uint8_t)x; e[3] = (uint8_t)y; e[8] = 8; }
static void protege(int n) { while (n--) { dieu(); images(1, 0); } }
static int blancs(void) { int n = 9999; for (int i = 0; i < 8; i++) { calme(); images(1, 0); int k = compte(0, 20, 38); if (k < n) n = k; } return n; }   /* le moins sur huit images : hors d'un tracé en cours */
static int perd(void) { images(90, 0); return o("vies") < 3; }
static int rayonne(int jx)                                   /* le boss 0 plonge jusqu'à lancer son rayon ; le hasard décide, on essaie des graines */
{
    for (int g = 0; g < 32; g++) {
        repart(); met("hasard", g * 7); met("jx", jx); env(0)[10] = 2; plonge(0, 120, 116);
        for (int i = 0; i < 30; i++) { dieu(); images(1, 0); if (o("ray_cpt")) return 1; }
    }
    return 0;
}

static void capture(char **v)
{
    demarre(v[1]); commence();
    depart_ici();

    /* rayon : loin au-dessus du fighter, il descend jusqu'à lui, puis s'efface et le boss remonte */
    CHECK(rayonne(3)); CHECK(env(0)[3] >= 80);
    protege(24); CHECK(compte(4, 41, 60) > 80); CHECK(compte(4, 77, 89) + compte(6, 77, 89) > 30); copie("build/rayon.ppm");
    CHECK_EQ(captif(), 0); int y = env(0)[3]; protege(20); CHECK_EQ(env(0)[3], y);
    protege(300); CHECK_EQ(o("ray_cpt"), 0); CHECK_EQ(env(0)[0], 2); CHECK_EQ(compte(4, 38, 100), 0); CHECK_EQ(o("vies"), 3);

    /* sous le rayon : une vie de moins, le captif attend dans la formation */
    CHECK(rayonne(3)); met("jx", env(0)[2] + 11); images(200, 0);
    CHECK_EQ(captif(), S("ennemis")); CHECK_EQ(o("vies"), 2); CHECK(compte(0, 219, 234) > 50); copie("build/captif.ppm");

    CHECK(rayonne(3)); met("jx", env(0)[2] + 12); images(200, 0); CHECK_EQ(captif(), 0); CHECK_EQ(o("vies"), 3);

    /* ni second captif, ni rayon contre un double, ni rayon d'un boss blessé */
    for (int k = 0; k < 3; k++) for (int g = 0; g < 32; g++) {
        repart(); met("hasard", g * 7); met("jx", 3); env(0)[10] = 2; plonge(0, 120, 116);
        if (k == 0) donne_captif(1);
        if (k == 1) met("doublef", 1);
        if (k == 2) env(0)[10] = 1;
        for (int i = 0; i < 30; i++) { dieu(); images(1, 0); CHECK_EQ(o("ray_cpt"), 0); if (failures) break; }
        if (failures) break;
    }

    /* pendant un rayon, les autres gardent leur vol et leurs contacts restent mortels */
    CHECK(rayonne(3)); plonge(1, 180, 180); protege(4); CHECK(env(1)[3] >= 165);
    CHECK(rayonne(200)); plonge(20, 200, 60); CHECK(perd());

    /* boss abattu pendant son rayon : le rayon disparaît, le boss suivant plonge normalement */
    CHECK(rayonne(3)); protege(24);
    env(0)[10] = 1; m->ram[S("tir_t")] = (uint8_t)(env(0)[2] + 7); m->ram[S("tir_t") + 1] = 80; protege(30);
    CHECK_EQ(env(0)[0], 0); CHECK_EQ(o("ray_cpt"), 0); CHECK_EQ(compte(4, 38, 100), 0);
    plonge(1, 180, 180); protege(4); CHECK(env(1)[3] >= 165);

    /* deux tirs sur le boss capteur : captif libéré et effacé, double fighter */
    repart(); donne_captif(0); images(20, 0); CHECK(compte(0, 219, 234) > 50);
    for (int i = 4; i < NENN; i++) env(i)[0] = 0;
    met("jx", env(0)[6] - 7);
    for (int k = 0; k < 2; k++) { calme(); CHECK_EQ(o("doublef"), 0); images(3, TIR); images(45, 0); }
    CHECK_EQ(env(0)[0], 0); CHECK_EQ(o("doublef"), 1); CHECK_EQ(captif(), 0); CHECK_EQ(compte(0, 219, 234), 0);

    /* un tir entre les boss touche le captif : perdu, effacé, sans double */
    int touches = 0;
    for (int x = 80; x < 120; x++) {
        repart(); donne_captif(0); images(20, 0);
        met("jx", x); calme(); images(3, TIR); images(60, 0);
        if (captif()) continue;
        touches++; CHECK_EQ(env(0)[0], 2); CHECK_EQ(o("doublef"), 0); CHECK_EQ(compte(0, 219, 234), 0);
    }
    CHECK(touches >= 3);

    /* double fighter : deux vaisseaux entiers, sans trace, deux tirs, bords */
    repart(); images(8, 0); int un = blancs();
    met("doublef", 1); images(8, 0); CHECK_EQ(blancs(), 2 * un);
    calme(); images(30, DROITE); images(8, 0); CHECK_EQ(blancs(), 2 * un); copie("build/double.ppm");
    calme(); images(50, GAUCHE); images(8, 0); CHECK_EQ(blancs(), 2 * un);
    images(2, TIR); images(2, 0); CHECK(m->ram[S("tir_t") + 1]); CHECK(m->ram[S("tir_t") + 3]);
    calme(); images(120, DROITE); CHECK(o("jx") + 32 <= 255); CHECK(o("jx") >= 219);

    /* le double est deux fois plus large à toucher : bombes, puis contacts */
    int bombes[2] = {0}, contacts[2] = {0};
    for (int d = 0; d < 2; d++) for (int x = 90; x < 170; x++) {
        repart(); met("doublef", d); met("jx", 120); m->ram[S("gou_t")] = (uint8_t)x; m->ram[S("gou_t") + 1] = 60; bombes[d] += perd();
        repart(); met("doublef", d); met("jx", 120); plonge(20, x, 60); contacts[d] += perd();
    }
    CHECK_EQ(bombes[0], 17); CHECK_EQ(bombes[1], 33); CHECK_EQ(contacts[0], 23); CHECK_EQ(contacts[1], 39);
    repart(); met("doublef", 1); met("touche_j", 1); images(90, 0); CHECK_EQ(o("doublef"), 0);

    /* un vaisseau libéré au bord droit tient dans l'écran */
    repart(); images(45, DROITE); CHECK_EQ(o("jx"), 237); donne_captif(0); env(0)[10] = 1; m->ram[S("tir_t")] = (uint8_t)(env(0)[6] + 7); m->ram[S("tir_t") + 1] = 196;
    images(20, 0); CHECK_EQ(o("doublef"), 1); CHECK(o("jx") + 32 <= 255); CHECK_EQ(blancs(), 2 * un);

    /* un boss part avec deux papillons */
    int vus = 0;
    for (int g = 0; g < 256; g++) {
        repart(); met("hasard", g); met("delai", 1); images(3, 0);
        int boss = 0, papillons = 0;
        for (int i = 0; i < NENN; i++) if (env(i)[0] == 5) { boss += env(i)[1] == 2; papillons += env(i)[1] == 1; }
        if (boss) { vus++; CHECK_EQ(boss, 1); CHECK_EQ(papillons, 2); }
        if (failures) break;
    }
    CHECK(vus > 0);
    free(depart);
}

/* ---------- étoiles et sons ---------- */
static int etoiles(int y0, int y1) { int n = 0; for (int c = 9; c < 15; c++) n += compte(c, y0, y1); return n; }
static int voie3(void) { return m->ay.reg[10] & 15; }
static int hauteur3(void) { return m->ay.reg[4] | (m->ay.reg[5] & 15) << 8; }

static void ambiance(char **v)
{
    demarre(v[1]); CHECK_EQ(etoiles(0, 256), 0); commence(); for (int i = 0; i < 60; i++) { dieu(); images(1, 0); } depart_ici();

    /* seize étoiles, jamais plus : aucune ne laisse de trace ; elles descendent, hors du fighter et du score */
    int n[8], n2[8], bas = 0; uint8_t y0[16]; memcpy(y0, m->ram + S("eto_y"), 16); compte_front(n);
    for (int i = 0; i < 1500; i++) { dieu(); images(1, 0); int k = etoiles(0, 256); CHECK(k >= 15 && k <= 16); CHECK_EQ(etoiles(0, 40) + etoiles(233, 256), 0); if (failures) break; }
    CHECK(memcmp(y0, m->ram + S("eto_y"), 16)); compte_front(n2); for (int c = 0; c < 7; c++) CHECK_EQ(n2[c], n[c]);
    repart(); for (int i = 0; i < 8; i++) { dieu(); images(1, 0); }
    for (int i = 0; i < 16; i++) bas += m->ram[S("eto_y") + i] < y0[i];
    CHECK(bas >= 14);
    copie("build/etoiles.ppm");

    /* front au repos : troisième voie muette ; un décollage siffle une fois, de plus en plus grave, plus d'une seconde, puis se tait ; le rayon module */
    repart(); for (int i = 0; i < 30; i++) { dieu(); images(1, 0); CHECK_EQ(voie3(), 0); }
    met("delai", 1); int dure = 0, avant = 0, fort = 0;
    for (int i = 0; i < 4 && !voie3(); i++) images(1, 0);
    CHECK(voie3() > 0); CHECK_EQ(hauteur3(), 70);
    for (; dure < 100 && voie3(); dure++) { CHECK(hauteur3() > avant); avant = hauteur3(); if (voie3() > fort) fort = voie3(); dieu(); images(1, 0); }
    CHECK(dure >= 55 && dure <= 64); CHECK_EQ(fort, 10); CHECK(avant > 280);
    int vole = 0; for (int i = 0; i < NENN; i++) vole += env(i)[0] > 2;
    CHECK(vole > 0); for (int i = 0; i < 20; i++) { dieu(); images(1, 0); CHECK_EQ(voie3(), 0); }
    /* plus personne en vol : le sifflement s'arrête */
    repart(); met("delai", 1); images(10, 0); CHECK(voie3() > 0); for (int i = 0; i < NENN; i++) if (env(i)[0] > 2) env(i)[0] = 0;
    dieu(); images(3, 0); CHECK_EQ(voie3(), 0);
    CHECK(rayonne(3)); int min = 9999, max = 0; for (int i = 0; i < 16; i++) { dieu(); images(1, 0); CHECK(voie3() > 0); if (hauteur3() < min) min = hauteur3(); if (hauteur3() > max) max = hauteur3(); }
    CHECK(max - min >= 90);
    images(5, PAUSE); images(10, 0); CHECK_EQ(voie3(), 0); images(5, PAUSE); images(10, 0); CHECK_EQ(m->ay.reg[7] & 0x3F, 0x2A);

    /* chaque ennemi a son bruit de chute, qui finit ; le boss touché sonne autrement */
    static const int qui[4] = {20, 5, 1, 1}; int premier[4];
    for (int k = 0; k < 4; k++) {
        repart(); for (int i = 0; i < NENN; i++) if (i != qui[k] && i != 31) env(i)[0] = 0;
        env(qui[k])[10] = k == 3 ? 2 : 1; vise(qui[k]); calme();
        for (int i = 0; i < 4 && !voie3(); i++) images(1, 0);
        CHECK(voie3() > 0); premier[k] = hauteur3(); for (int j = 0; j < k; j++) CHECK(premier[j] != premier[k]);
        for (int i = 0; i < 40; i++) { dieu(); images(1, 0); } CHECK_EQ(voie3(), 0);
    }
    /* mort et capture : deux longs effets différents */
    repart(); met("touche_j", 1); images(6, 0); CHECK(voie3() > 0); int mort = hauteur3(); images(28, 0); CHECK(voie3() > 0);
    CHECK(rayonne(3)); met("jx", env(0)[2]); for (int i = 0; i < 60 && !captif(); i++) images(1, 0);
    CHECK(captif()); images(6, 0); CHECK(voie3() > 0); CHECK(hauteur3() != mort); images(200, 0); CHECK_EQ(o("pris"), 0);
}

static void joueur(char **v)
{
    demarre(v[1]); commence();
    int fronts = 0, manquees = 0, total = 0, fs = 0, arret = 0, volent = 0, plus = 0;
    for (int i = 0; i < 40000 && fronts < 5; i++) {
        int t = TIR, but = -1, jx = o("jx"), tic = o("tic");
        met("vies", 3);
        for (int k = 0; k < o("nenn"); k++) if (env(k)[0] >= 2 && (but < 0 || abs(env(k)[2] - jx) < abs(but - jx))) but = env(k)[2];
        if (but >= 0 && but > jx + 3) t |= DROITE;
        if (but >= 0 && but < jx - 3) t |= GAUCHE;
        images(1, t);
        if (o("front") != fs) { fs = o("front"); fronts++; }
        if (o("tic") == tic) arret++;
        else { total++; if (arret <= 3) manquees += arret; arret = 0; }
        CHECK(m->cpu.pc >= 0xC100 && m->cpu.pc < S("fin"));
        for (int k = 0; k < o("nenn"); k++) if (env(k)[0] > 1) CHECK(env(k)[2] <= 240 && env(k)[3] <= 237);
        volent = 0; for (int k = 0; k < o("nenn"); k++) volent += env(k)[0] > 2;
        if (volent > plus) plus = volent;
        if (failures) break;
        if (i == 420) copie("build/action.ppm");
    }
    CHECK_EQ(fronts, 5); CHECK(manquees * 10 < total);
    printf("joueur automatique : %d points, %d images manquées pour %d pas de jeu, %d ennemis en vol au plus\n", score(), manquees, total, plus);
}

static void cassette(char **v)
{
    /* cartouche, mémoire pleine de restes à l'allumage : la partie démarre quand même proprement */
    squale_reset(m); memset(m->ram, 0xA5, 0xBE00); CHECK(squale_load_cart(m, v[1])); images(200, 0);
    CHECK_EQ(m->ram[S("record")], 0); CHECK_EQ(m->ram[S("record") + 1], 0x10); CHECK_EQ(m->ram[S("record") + 2], 0);
    commence(); CHECK_EQ(o("vies"), 3); CHECK_EQ(score(), 0);

    memset(m->ram, 0xA5, 0xBE00);
    squale_reset(m); squale_remove_cart(m); CHECK(squale_load_tape(m, v[3])); images(150, 0); squale_type(m, "e");
    int vu = 0;
    for (int i = 0; i < 20000 && !vu; i++) { images(1, 0); vu = i % 50 == 0 && compte(4, 200, 235) > 200; }
    CHECK(vu);
    CHECK_EQ(m->ram[S("record") + 1], 0x10); images(60, 0); commence(); CHECK_EQ(o("vies"), 3); CHECK_EQ(score(), 0);
    met("jx", env(15)[2]); images(3, TIR); images(40, 0); CHECK_EQ(score(), 50);
}

int main(int c, char **v)
{
    if (c < 5) return 2;
    FILE *f = fopen(v[2], "r");
    if (!f) return 2;
    for (; ns < 1024 && fscanf(f, "%31s %x", s[ns].nom, &s[ns].v) == 2; ns++) {}
    fclose(f);
    m = calloc(1, sizeof *m); squale_init(m); squale_open_rom(m);

    if (!strcmp(v[4], "regles")) regles(v);
    else if (!strcmp(v[4], "capture")) capture(v);
    else if (!strcmp(v[4], "defis")) defis(v);
    else if (!strcmp(v[4], "ambiance")) ambiance(v);
    else if (!strcmp(v[4], "joueur")) joueur(v);
    else if (!strcmp(v[4], "cassette")) cassette(v);
    else return 2;
    squale_free(m); free(m);
    return done(v[4]);
}
