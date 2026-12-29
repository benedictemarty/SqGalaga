/* SPDX-License-Identifier: EUPL-1.2 */
/* Tourmente sur la machine entière : test_tourmente CARTOUCHE SYMBOLES CASSETTE. Règles, écran, cadence, joueur automatique. */
#include "check.h"
#include "squale.h"
#include <stdlib.h>
#include <string.h>

enum { GAUCHE = 1, DROITE = 2, TIR = 4, HAUT = 8, NENN = 16, TAILLE = 11 };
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
static int maisons(void) { int n = 0; for (int i = 0; i < 5; i++) n += m->ram[S("maisons") + i]; return n; }
static int compte(int c, int y0, int y1) { int n = 0; for (int y = y0; y < y1; y++) for (int x = 0; x < 256; x++) n += (m->gdp.vram[(255 - y) << 8 | x] & 15) == c; return n; }
static void images(int n, int t)
{
    key_set(m, 5, 7, t & GAUCHE); key_set(m, 6, 7, t & DROITE); key_set(m, 4, 4, t & TIR); key_set(m, 0, 7, t & HAUT);
    while (n--) { squale_frame(m); m->audio_len = 0; }
}
/* du titre au front qui commence, prêt à jouer */
static void commence(void)
{
    images(30, 0); images(6, TIR);
    for (int i = 0; i < 400 && !(o("delai") && o("vivants") == NENN && env(15)[0] == 2); i++) images(1, 0);
    CHECK_EQ(env(15)[0], 2);
}
static void demarre(const char *cart) { squale_reset(m); CHECK(squale_load_cart(m, cart)); images(200, 0); }
static void calme(void) { met("delai", 255); met("delai_g", 255); }
static void copie(const char *n) { CHECK(squale_screenshot(m, n)); }

int main(int c, char **v)
{
    if (c < 4) return 2;
    FILE *f = fopen(v[2], "r");
    if (!f) return 2;
    for (; ns < 1024 && fscanf(f, "%31s %x", s[ns].nom, &s[ns].v) == 2; ns++) {}
    fclose(f);
    m = calloc(1, sizeof *m); squale_init(m); squale_open_rom(m);

    demarre(v[1]);
    CHECK(compte(1, 200, 235) > 300);                       /* le titre */
    copie("build/titre.ppm");
    commence(); calme();
    copie("build/jeu.ppm");
    CHECK_EQ(o("vies"), 3); CHECK_EQ(maisons(), 5); CHECK_EQ(score(), 0);

    /* déplacements et bords */
    int x = o("jx"); images(10, DROITE); CHECK(o("jx") > x); images(120, DROITE); CHECK_EQ(o("jx"), 237);
    calme(); images(120, GAUCHE); CHECK_EQ(o("jx"), 3); calme();
    images(8, 0); CHECK_EQ(compte(5, 23, 37), 12 * 2 + 10 * 2 + 4);   /* le chariot ne laisse aucune trace */

    /* un tir abat un grêlon : 10 points, un cran de batterie */
    met("jx", env(0)[2]); images(3, TIR); images(40, 0);
    CHECK_EQ(score(), 10); CHECK_EQ(o("batterie"), 1); CHECK_EQ(o("vivants"), NENN - 1);

    /* batterie pleine : la foudre vide la colonne, puis s'efface */
    calme(); met("batterie", 8); met("jx", env(4)[2]); images(3, HAUT);
    CHECK_EQ(o("batterie") < 8, 1); CHECK(o("vivants") <= NENN - 3);
    copie("build/foudre.ppm");
    calme(); images(30, 0); CHECK_EQ(compte(1, 45, 130), 0);
    int viv = o("vivants"); images(5, HAUT); CHECK_EQ(o("vivants"), viv);   /* vide : sans effet */

    /* un grêlon qui tombe détruit la maison visée, puis revient à sa place */
    calme(); met("jx", 237);
    uint8_t *g = env(1);
    CHECK_EQ(g[0], 2); g[0] = 3; g[8] = 0; g[9] = 20;
    images(80, 0); CHECK_EQ(maisons(), 4); CHECK_EQ(m->ram[S("maisons")], 0);
    calme(); images(150, 0); CHECK_EQ(g[0], 2);

    /* une goutte sur le chariot coûte une vie */
    calme(); m->ram[S("gou_t")] = (uint8_t)(o("jx") + 7); m->ram[S("gou_t") + 1] = 60;
    images(90, 0); CHECK_EQ(o("vies"), 2);

    /* front dissipé : prime de 50 par maison, une maison rebâtie, front suivant */
    images(60, 0); calme();
    int avant = score();
    for (int i = 0; i < NENN; i++) env(i)[0] = 0;
    met("vivants", 0); images(20, 0);
    CHECK_EQ(score(), avant + 200); CHECK_EQ(maisons(), 5); CHECK_EQ(o("front"), 1);

    /* plus de maison : fin, puis retour au titre avec le record */
    images(200, 0); m->ram[S("score")] = 1;
    memset(m->ram + S("maisons"), 0, 5); images(300, 0);
    CHECK_EQ(m->ram[S("record")], 1); CHECK(compte(1, 200, 235) > 300);

    /* un joueur automatique traverse les quatre fronts ; cadence mesurée */
    demarre(v[1]); commence();
    int fronts = 0, manquees = 0, total = 0, fs = 0, arret = 0;
    for (int i = 0; i < 40000 && fronts < 5; i++) {
        int t = TIR, but = -1, jx = o("jx"), tic = o("tic");
        met("vies", 3); memset(m->ram + S("maisons"), 1, 5);
        for (int k = 0; k < NENN; k++) if (env(k)[0] >= 2 && (but < 0 || abs(env(k)[2] - jx) < abs(but - jx))) but = env(k)[2];
        if (but >= 0 && but > jx + 3) t |= DROITE;
        if (but >= 0 && but < jx - 3) t |= GAUCHE;
        if (o("batterie") == 8) t |= HAUT;
        images(1, t);
        if (o("front") != fs) { fs = o("front"); fronts++; }
        if (o("tic") == tic) arret++;                       /* un arrêt long est une annonce ou un décor, pas une image manquée */
        else { total++; if (arret <= 3) manquees += arret; arret = 0; }
        CHECK(m->cpu.pc >= 0xC100 && m->cpu.pc < S("fin"));
        if (failures) break;
        if (i == 700) copie("build/action.ppm");
    }
    CHECK_EQ(fronts, 5); CHECK(manquees * 10 < total);
    printf("joueur automatique : %d points, %d images manquées pour %d pas de jeu\n", score(), manquees, total);

    /* par la cassette */
    squale_reset(m); squale_remove_cart(m); CHECK(squale_load_tape(m, v[3])); images(150, 0); squale_type(m, "e");
    int vu = 0;
    for (int i = 0; i < 20000 && !vu; i++) { images(1, 0); vu = i % 50 == 0 && compte(1, 200, 235) > 300; }
    CHECK(vu);
    squale_free(m); free(m);
    return done("tourmente");
}
