/* SPDX-License-Identifier: EUPL-1.2 */
/* SQ GALAGA sur la machine entière : test_tourmente CARTOUCHE SYMBOLES CASSETTE PARTIE, PARTIE valant regles, joueur ou cassette. Règles, écran, cadence, joueur automatique. */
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
static void dieu(void) { calme(); met("touche_j", 0); int g = S("gou_t"); for (int i = 0; i < 16; i++) m->ram[g+i] = 0; }
static int tous_en_place(void) { for (int i = 0; i < NENN; i++) if (env(i)[0] != 2) return 0; return 1; }
static void commence(void)
{
    images(30, 0); images(6, TIR);
    for (int i = 0; i < 2500; i++) { calme(); images(1, 0); if (tous_en_place()) break; }
    calme();
    CHECK(tous_en_place());
}
static void copie(const char *n) { CHECK(squale_screenshot(m, n)); }

static void regles(char **v)
{
    demarre(v[1]);
    CHECK(compte(4, 200, 235) > 200);                       /* le titre en cyan */
    copie("build/titre.ppm");

    /* musique : soixante-quatre croches de neuf images, en boucle, trois voies justes */
    static const int accord[8][2] = {{745, 497}, {939, 626}, {1116, 745}, {994, 664}, {745, 497}, {1253, 836}, {1116, 745}, {994, 664}};
    int vues[64] = {0}, n0 = o("mus_n"), changes = 0, fort = 0;
    for (int i = 0; i < 64 * 9; i++) {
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
    calme(); met("jx", 120); images(4, 0); met("delai", 1); images(3, 0); met("jx", 3);
    int parti = -1; for (int i = 0; i < NENN; i++) if (env(i)[0] == 5) parti = i;
    CHECK(parti >= 0);
    if (parti >= 0) {
        uint8_t *e = env(parti); int haut = e[7], monte = 0, plonge = 0;
        for (int i = 0; i < 500 && e[0] != 2; i++) { dieu(); images(1, 0); monte |= e[3] > haut; plonge |= e[3] < 110; }
        CHECK(monte); CHECK(plonge); CHECK_EQ(e[0], 2);
    }
    for (int i = 0; i < 500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    calme();

    /* une bombe sur le fighter coûte une vie */
    calme(); m->ram[S("gou_t")] = (uint8_t)(o("jx") + 7); m->ram[S("gou_t") + 1] = 60;
    images(90, 0); CHECK_EQ(o("vies"), 2);

    /* rayon tracteur : le boss capture le fighter */
    for (int i = 0; i < 500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    calme(); met("vies", 3);
    { uint8_t *e = env(0);
      e[0] = 3; e[10] = 2; e[2] = (uint8_t)o("jx"); e[3] = 39; e[8] = 8;
      for (int i = 0; i < 10; i++) { dieu(); images(1, 0); }
      unsigned cap_hi = m->ram[S("capte")], cap_lo = m->ram[S("capte")+1];
      unsigned cap = (cap_hi << 8) | cap_lo;
      CHECK(cap != 0);
      for (int i = 0; i < 100; i++) images(1, 0);
      CHECK_EQ(o("vies"), 2);
    }

    /* tuer le boss capteur donne le double */
    for (int i = 0; i < 500 && !tous_en_place(); i++) { dieu(); images(1, 0); }
    calme();
    { unsigned cap_hi = m->ram[S("capte")], cap_lo = m->ram[S("capte")+1];
      unsigned cap = (cap_hi << 8) | cap_lo;
      CHECK(cap != 0);
      int idx = (int)(cap - S("ennemis")) / TAILLE;
      uint8_t *e = env(idx);
      CHECK_EQ(e[0], 2);
      e[6] = 3; e[2] = 3; e[10] = 1; met("jx", 3); calme(); images(3, TIR);
      images(40, 0);
      CHECK_EQ(m->ram[S("doublef")], 1);
      CHECK_EQ(m->ram[S("capte")], 0);
      CHECK_EQ(m->ram[S("capte")+1], 0);
    }

    /* double fighter : dessine deux vaisseaux, tire deux tirs */
    calme();
    met("doublef", 1); met("jx", 120); images(8, 0);
    int pix = compte(0, 20, 50);
    CHECK(pix > 150);
    images(1, TIR); images(2, 0);
    int t1 = m->ram[S("tir_t")+1], t2 = m->ram[S("tir_t")+3];
    CHECK(t1); CHECK(t2);
    met("doublef", 0);

    /* front dissipé : bonus, stage suivant */
    images(60, 0); calme();
    int avant = score();
    for (int i = 0; i < NENN; i++) env(i)[0] = 0;
    met("vivants", 0); images(20, 0);
    CHECK_EQ(score(), avant + 50); CHECK_EQ(o("front"), 1);

    /* accalmie : seize ennemis traversent, sans danger ; prime de précision, puis stage suivant */
    images(200, 0); met("front", 2); for (int i = 0; i < NENN; i++) env(i)[0] = 0;
    met("vivants", 0); images(10, 0); met("jx", 237); CHECK_EQ(o("front"), 3);
    int bords = 0, fin = 0; avant = -1;
    for (int i = 0; i < 2000 && !fin; i++) {
        images(1, 0); fin = o("front") == 4;
        if (i == 330) { copie("build/accalmie.ppm"); avant = score(); env(15)[0] = 0; met("vivants", o("vivants") - 1); met("abattus", 7); }
        if (!fin) for (int k = 0; k < NENN; k++) if (env(k)[0] == 5) { CHECK_EQ(env(k)[1], 3); bords += env(k)[2] > 240 || env(k)[3] > 237 || env(k)[3] < 60; }
    }
    CHECK(fin); CHECK_EQ(bords, 0); CHECK_EQ(score(), avant + 70); CHECK_EQ(o("vies"), 2);

    /* plus de vie : game over, puis retour au titre avec le record */
    commence(); calme(); m->ram[S("score")] = 1;
    met("vies", 1); met("touche_j", 1); images(300, 0);
    CHECK_EQ(m->ram[S("record")], 1); CHECK(compte(4, 200, 235) > 200);

    /* abandon : Échap deux fois ; le record est gardé, un score plus bas ne l'efface pas */
    for (int k = 0; k < 2; k++) {
        commence(); m->ram[S("score")] = k ? 1 : 2;
        images(5, ECHAP); images(10, 0); images(5, ECHAP); images(60, 0);
        CHECK_EQ(m->ram[S("record")], 2); CHECK(compte(4, 200, 235) > 200);
        int n = o("mus_n"); images(20, 0); CHECK(o("mus_n") != n);
    }
}

static void joueur(char **v)
{
    demarre(v[1]); commence();
    int fronts = 0, manquees = 0, total = 0, fs = 0, arret = 0, volent = 0, plus = 0;
    for (int i = 0; i < 40000 && fronts < 5; i++) {
        int t = TIR, but = -1, jx = o("jx"), tic = o("tic");
        met("vies", 3);
        for (int k = 0; k < NENN; k++) if (env(k)[0] >= 2 && (but < 0 || abs(env(k)[2] - jx) < abs(but - jx))) but = env(k)[2];
        if (but >= 0 && but > jx + 3) t |= DROITE;
        if (but >= 0 && but < jx - 3) t |= GAUCHE;
        images(1, t);
        if (o("front") != fs) { fs = o("front"); fronts++; }
        if (o("tic") == tic) arret++;
        else { total++; if (arret <= 3) manquees += arret; arret = 0; }
        CHECK(m->cpu.pc >= 0xC100 && m->cpu.pc < S("fin"));
        for (int k = 0; k < NENN; k++) if (env(k)[0] > 1) CHECK(env(k)[2] <= 240 && env(k)[3] <= 237);
        volent = 0; for (int k = 0; k < NENN; k++) volent += env(k)[0] > 2;
        if (volent > plus) plus = volent;
        if (failures) break;
        if (i == 420) copie("build/action.ppm");
    }
    CHECK_EQ(fronts, 5); CHECK(manquees * 5 < total);
    printf("joueur automatique : %d points, %d images manquées pour %d pas de jeu, %d ennemis en vol au plus\n", score(), manquees, total, plus);
}

static void cassette(char **v)
{
    squale_reset(m); squale_remove_cart(m); CHECK(squale_load_tape(m, v[3])); images(150, 0); squale_type(m, "e");
    int vu = 0;
    for (int i = 0; i < 20000 && !vu; i++) { images(1, 0); vu = i % 50 == 0 && compte(4, 200, 235) > 200; }
    CHECK(vu);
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
    else if (!strcmp(v[4], "joueur")) joueur(v);
    else if (!strcmp(v[4], "cassette")) cassette(v);
    else return 2;
    squale_free(m); free(m);
    return done(v[4]);
}
