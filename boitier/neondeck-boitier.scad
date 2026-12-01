// =====================================================================
//  NEONDECK // cyberdeck à clapet, version fine (v3, style industriel)
//
//  Raspberry Pi 3 Model B + PiSugar 3 Plus (batterie plate sous le Pi)
//  + écran HDMI 5" (Elecrow RR050 / SunFounder) + clavier Rii Mini i8.
//
//  Architecture « mini-portable » : le clavier est dans un bac à l'avant,
//  le Pi dans un dos à l'arrière. L'écran se rabat sur le clavier et
//  affleure avec le dos (bloc plat d'environ 4 cm) ; ouvert, il bute
//  contre le dos vers 110°.
//
//  Utilisation : ouvre ce fichier dans OpenSCAD, Fenêtre > Customizer
//  pour régler les cotes, F6 pour calculer, puis Fichier > Exporter STL.
//  Toutes les cotes sont en millimètres.
// =====================================================================

/* [Pièce à afficher] */
// Pièce à afficher ou à exporter en STL (chaque pièce est posée dans son sens d'impression)
piece = "assemblage"; // [assemblage, base, capot_dos, couvercle, dos_couvercle, trappe_gpio, chape_charniere]
// Angle d'ouverture de l'écran (assemblage seulement)
angle_ouverture = 105; // [0:5:120]
// Montrer les composants en transparence (assemblage seulement)
montrer_composants = true;

/* [Électronique : à mesurer quand tu as les pièces] */
// Fond du boîtier -> dessous de la carte PiSugar (hauteur des 4 poteaux)
hauteur_poteaux = 10; // [2:0.5:30]
// Fond du boîtier -> dessous de la carte du Raspberry Pi (PiSugar + batterie en dessous)
hauteur_pi = 17; // [8:0.5:40]
// Hauteur des prises USB / Ethernet au-dessus de la carte du Pi
hauteur_prises_pi = 16.5;
// Ouverture côté droit pour la prise USB-C et le bouton du PiSugar : [largeur, hauteur]
fenetre_batterie = [30, 9];
// Centre de cette ouverture : [distance depuis l'avant du dos, hauteur au-dessus du fond]
fenetre_batterie_centre = [40, 11];
// Prise casque (embase jack à visser, côté gauche) : [distance depuis l'avant du dos, hauteur]
jack_centre = [13.5, 24];

/* [Écran 5 pouces] */
// Taille du module écran (Elecrow RR050 / SunFounder : 121 x 78)
ecran = [121.2, 78.0];
// Épaisseur totale du module, connecteurs compris
ecran_epaisseur = 15;
// Épaisseur du module à ses 4 coins (là où le dos le maintient)
ecran_epaisseur_coins = 6;
// Zone visible de l'écran
zone_visible = [108.5, 65.5];
// Décalage de la zone visible par rapport au centre du module
zone_visible_decalage = [0, 0];

/* [Clavier] */
// Clavier Rii Mini i8 : 147 x 98 x 19
clavier = [147, 98, 19];
jeu_clavier = 0.75;

/* [Charnière] */
// Butée des chapes : hauteur au-dessus du toit (plus haute = l'écran s'arrête plus tôt). 5.75 mm = environ 113°
butee_hauteur = 5.75; // [4:0.25:9]

/* [Impression] */
paroi = 2.0;
fond = 1.6;
toit = 2.0;
rayon_coins = 5;
jeu = 0.4;
// Trous pour inserts laiton M2.5 à chaud (Ø 3.5 mm)
trou_insert = 3.6;
// Trous de passage des vis M2.5
trou_vis = 2.9;
// Aimants néodyme 5 x 2 mm
aimant_diametre = 5.2;
aimant_profondeur = 2.2;
// Graver « NEONDECK » sur le dos de l'écran
graver_logo = true;
$fn = 48;

/* [Hidden] */
pcb = [85, 56];
ep_pcb = 1.4;
debord_prises = 2.5;          // les prises USB / Ethernet dépassent de la carte du Pi
bande = 5;                    // bande avant du bac (aimants + butée du clavier)
ep_lunette = 1.6;
ep_dos = 1.6;
r_ch = 3.75;                  // rayon des charnières
trou_axe = 3.3;               // axe : vis M3
cote_colonne = 6;

int_x = clavier[0] + 2 * jeu_clavier;
W = int_x + 2 * paroi;
y_dos = paroi + bande + clavier[1] + 2 * jeu_clavier;     // face avant du dos
z_bac = fond + clavier[2] + 0.3;                          // dessus du bac du clavier
z_pcb = fond + hauteur_pi;                                // dessous de la carte du Pi
z_toit_int = z_pcb + ep_pcb + hauteur_prises_pi + 1;      // dessous du toit du dos
z_haut = max(z_toit_int + toit, z_bac + ep_lunette + ecran_epaisseur + 0.4 + ep_dos);
H_c = z_haut - z_bac;                                     // épaisseur du couvercle (affleure le dos)
pi_x0 = W - paroi - debord_prises - 0.5 - pcb[0];
pi_y0 = y_dos + paroi + 12;                               // 12 mm devant le Pi pour l'adaptateur HDMI coudé
D = pi_y0 + pcb[1] + 1 + paroi;
yc_ecran = (paroi + bande + y_dos - 0.3 - paroi) / 2;
// Axe des charnières exactement sur l'arête avant du toit : le couvercle (devant / dessous) et le dos
// (derrière / dessous) ne peuvent alors jamais se toucher en tournant. Seules les charnières dépassent.
axe = [y_dos, z_haut];
seg_dos = [[10, 27], [W - 27, W - 10]];                   // chapes vissées sur le toit
seg_couv = [[27.4, 44], [W - 44, W - 27.4]];              // charnières du couvercle
deg_couv = r_ch * sqrt(2) + 0.5;                          // dégagement dans le dos autour des charnières du couvercle
deg_chape = r_ch + 0.5;                                   // dégagement dans le couvercle autour des chapes
butee_y = 2.5;                                            // la butée commence 2,5 mm derrière l'axe
x_nappe = [78, 106];                                      // passage nappe HDMI + fils d'alimentation de l'écran
ventil = [y_dos + 38, fond + 17];                         // centre du ventilateur [y, z] sur la paroi gauche
jack = [y_dos + jack_centre[0], fond + jack_centre[1]];
gpio_x = [pi_x0 + 5.5, pi_x0 + 59.5];                     // ouverture au-dessus du connecteur GPIO
trappe = [pi_x0 + 2, D - 18, pi_x0 + 63, D - 1.5];        // [x0, y0, x1, y1] de la trappe GPIO

// ------------------------------------------------------------- outils
module boite_arrondie(x, y, h, r) {
    rr = max(r, 0.5);
    hull() for (i = [rr, x - rr], j = [rr, y - rr]) translate([i, j, 0]) cylinder(r = rr, h = h);
}

module coque() { boite_arrondie(W, D, z_haut, rayon_coins); }      // silhouette extérieure complète

module cyl_x(x0, longueur, y, z, r) {
    translate([x0, y, z]) rotate([0, 90, 0]) cylinder(r = r, h = longueur);
}

module larme_x(x0, longueur, y, z, r, dy = 0) {   // cylindre + pointe à 45° vers le bas (s'imprime sans support)
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(longueur)
        hull() { translate([y, z]) circle(r = r); translate([y + dy, z - r * sqrt(2)]) square(0.01, center = true); }
}

function trous_pi() = [for (dx = [3.5, 61.5], dy = [3.5, 52.5]) [pi_x0 + dx, pi_y0 + dy]];
function bossages_capot() = [[paroi + 3, y_dos + paroi + 3], [W - paroi - 3, y_dos + paroi + 3],
                             [paroi + 3, D - paroi - 3], [pi_x0 - 10, D - paroi - 3]];
function vis_trappe() = [[(trappe[0] + trappe[2]) / 2 - 22, trappe[1] + 3], [(trappe[0] + trappe[2]) / 2 + 22, trappe[1] + 3]];
function vis_chape(s) = [[s[0] + 4, y_dos + 11], [s[1] - 4, y_dos + 11]];
function coins_dos() = [for (x = [paroi + 3, W - paroi - 3], y = [paroi + bande + 3, y_dos - 0.3 - paroi - 3]) [x, y]];

// Logo « NEONDECK » en pixels (police 5 x 7 dessinée ici : aucune police système nécessaire)
police = [
    ["N", ["10001", "11001", "11001", "10101", "10011", "10011", "10001"]],
    ["E", ["11111", "10000", "10000", "11110", "10000", "10000", "11111"]],
    ["O", ["01110", "10001", "10001", "10001", "10001", "10001", "01110"]],
    ["D", ["11110", "10001", "10001", "10001", "10001", "10001", "11110"]],
    ["C", ["01111", "10000", "10000", "10000", "10000", "10000", "01111"]],
    ["K", ["10001", "10010", "10100", "11000", "10100", "10010", "10001"]]
];
function glyphe(c) = police[search([c], [for (g = police) g[0]])[0]][1];
module logo(taille, mot = "NEONDECK") {
    p = taille / 7;
    largeur = (len(mot) * 6 - 1) * p;
    translate([-largeur / 2, -taille / 2])
        for (i = [0 : len(mot) - 1], r = [0 : 6], c = [0 : 4])
            if (glyphe(mot[i])[r][c] == "1")
                translate([(i * 6 + c) * p, (6 - r) * p]) square(p + 0.01);
}

// ------------------------------------------------------------- BASE (fond + bac du clavier)
module base() {
    difference() {
        union() {
            // fond complet
            intersection() { coque(); translate([-1, -1, 0]) cube([W + 2, D + 2, fond]); }
            // parois du bac du clavier (avant, gauche, droite) + bande avant
            intersection() {
                coque();
                difference() {
                    translate([-1, -1, 0]) cube([W + 2, y_dos + 1, z_bac]);
                    translate([paroi, paroi + bande, -1]) cube([int_x, y_dos, z_bac + 2]);
                }
            }
            // poteaux de la carte PiSugar
            for (p = trous_pi()) translate([p[0], p[1], fond - 0.01]) cylinder(d = 6, h = hauteur_poteaux + 0.01);
        }
        for (p = trous_pi()) translate([p[0], p[1], fond + hauteur_poteaux - 6]) cylinder(d = trou_insert, h = 7);
        // vis du capot (par en dessous)
        for (b = bossages_capot()) translate([b[0], b[1], -1]) cylinder(d = trou_vis, h = fond + 2);
        // aimants de fermeture
        for (x = [16, W - 16]) translate([x, (paroi + bande) / 2, z_bac - aimant_profondeur]) cylinder(d = aimant_diametre, h = aimant_profondeur + 1);
        // encoche pour soulever le clavier
        translate([W / 2 - 15, paroi, z_bac - 12]) cube([30, bande + 1, 13]);
        // logements des patins antidérapants (Ø 8 mm)
        for (x = [12, W - 12], y = [12, D - 12]) translate([x, y, -0.01]) cylinder(d = 8.6, h = 0.6);
        // aérations sous le dos
        for (i = [0 : 4]) translate([pi_x0 + 12, pi_y0 + 10 + i * 8, -1]) cube([45, 2.5, fond + 2]);
    }
}

// ------------------------------------------------------------- CAPOT DU DOS (parois + toit du compartiment électronique)
module capot_dos() {               // en position dans l'assemblage
    difference() {
        union() {
            difference() {
                intersection() { coque(); translate([-1, y_dos, fond]) cube([W + 2, D, z_haut]); }
                // intérieur
                intersection() {
                    translate([paroi, paroi, 0]) boite_arrondie(int_x, D - 2 * paroi, z_toit_int, rayon_coins - paroi);
                    translate([-1, y_dos + paroi, fond - 1]) cube([W + 2, D, z_toit_int - fond + 1]);
                }
            }
            // bossages vissés par en dessous
            for (b = bossages_capot()) translate([b[0] - 3, b[1] - 3, fond]) cube([6, 6, z_toit_int - fond + 0.01]);
            // bossages des vis de la trappe GPIO
            for (v = vis_trappe()) translate([v[0], v[1], z_toit_int - 6]) cylinder(d = 6.5, h = 6.01);
            // bossages des vis des chapes de charnière
            for (s = seg_dos, v = vis_chape(s)) translate([v[0], v[1], z_toit_int - 6]) cylinder(d = 6.5, h = 6.01);
        }
        for (b = bossages_capot()) translate([b[0], b[1], fond - 0.01]) cylinder(d = trou_insert, h = 6);
        // côté droit : prises USB + Ethernet du Pi, et recharge / bouton du PiSugar
        translate([W - paroi - 1, pi_y0 + 1, z_pcb + ep_pcb - 0.5]) cube([paroi + 2, pcb[1] - 2, hauteur_prises_pi + 1]);
        translate([W - paroi - 1, y_dos + fenetre_batterie_centre[0] - fenetre_batterie[0] / 2, fond + fenetre_batterie_centre[1] - fenetre_batterie[1] / 2])
            cube([paroi + 2, fenetre_batterie[0], fenetre_batterie[1]]);
        // côté gauche : ventilateur 30 mm (grille + 4 vis) et prise casque
        for (i = [-2 : 2]) translate([-1, ventil[0] + i * 5 - 1.25, ventil[1] - 11]) cube([paroi + 2, 2.5, 22]);
        for (dy = [-12, 12], dz = [-12, 12]) translate([-1, ventil[0] + dy, ventil[1] + dz]) rotate([0, 90, 0]) cylinder(d = 3.2, h = paroi + 2);
        translate([-1, jack[0], jack[1]]) rotate([0, 90, 0]) cylinder(d = 6.2, h = paroi + 2);
        // arrière : aérations
        for (i = [0 : 4]) translate([16 + i * 7, D - paroi - 1, fond + 7]) cube([3, paroi + 2, 20]);
        // toit : aérations au-dessus du Pi + rainures façon radiateur
        for (i = [0 : 3]) translate([pi_x0 + 8, pi_y0 + 8 + i * 8, z_toit_int - 1]) cube([62, 2.5, toit + 2]);
        for (i = [0 : 5]) translate([12 + i * 7, y_dos + 12, z_haut - 0.8]) cube([1.6, D - y_dos - 24, 1]);
        // trappe GPIO : logement + ouverture au-dessus du connecteur + trous des vis
        translate([trappe[0] - 0.2, trappe[1] - 0.2, z_haut - 1.2]) cube([trappe[2] - trappe[0] + 0.4, trappe[3] - trappe[1] + 0.4, 2]);
        translate([gpio_x[0], D - 11.5, z_toit_int - 1]) cube([gpio_x[1] - gpio_x[0], 9, toit + 2]);
        for (v = vis_trappe()) translate([v[0], v[1], z_toit_int - 5]) cylinder(d = trou_insert, h = 10);
        // passage de la nappe HDMI et des fils d'alimentation de l'écran
        translate([x_nappe[0], y_dos - 1, z_haut - 15]) cube([x_nappe[1] - x_nappe[0], paroi + 2, 7]);
        // charnières : logement des chapes, vis des chapes, dégagement autour des charnières du couvercle
        for (s = seg_dos) cyl_x(s[0] - 0.2, s[1] - s[0] + 0.4, axe[0], axe[1], r_ch + 0.2);
        for (s = seg_dos, v = vis_chape(s)) translate([v[0], v[1], z_toit_int - 5]) cylinder(d = trou_insert, h = 10);
        for (s = seg_couv) cyl_x(s[0] - 0.4, s[1] - s[0] + 0.8, axe[0], axe[1], deg_couv);
    }
    // passant de dragonne (côté gauche, en bas à l'arrière) ; dessus à 45° pour l'impression toit en bas
    difference() {
        translate([0, D - 10, fond + 2]) rotate([90, 0, 0]) linear_extrude(13)
            polygon([[0.01, 0], [-5.5, 0], [-5.5, 5.5], [0.01, 11]]);
        translate([-3, D - 20, fond]) cube([3.1, 7, 15]);
    }
}

// ------------------------------------------------------------- TRAPPE GPIO
module trappe_gpio() {             // posée à plat
    difference() {
        cube([trappe[2] - trappe[0], trappe[3] - trappe[1], 1.2]);
        for (v = vis_trappe()) translate([v[0] - trappe[0], v[1] - trappe[1], -1]) cylinder(d = trou_vis, h = 3);
        // petite fente pour faire passer des fils sans enlever la trappe
        translate([(trappe[2] - trappe[0]) / 2 - 10, 2, -1]) cube([20, 3, 3]);
    }
}

// ------------------------------------------------------------- COUVERCLE (écran)
module couvercle() {               // lunette en bas (z = 0) : sens d'impression
    yl = y_dos - 0.3;                                         // arrière du couvercle
    module_x0 = W / 2 - ecran[0] / 2 - jeu;
    module_y0 = yc_ecran - ecran[1] / 2 - jeu;
    difference() {
        union() {
            difference() {
                intersection() { boite_arrondie(W, D, H_c, rayon_coins); translate([-1, -1, -1]) cube([W + 2, yl + 1, H_c + 2]); }
                intersection() {
                    translate([paroi, paroi, ep_lunette]) boite_arrondie(int_x, D, H_c, rayon_coins - paroi);
                    translate([-1, -1, 0]) cube([W + 2, yl - paroi + 1, H_c + 1]);
                }
            }
            // bloc avant pour les aimants
            translate([paroi - 0.01, paroi - 0.01, 0]) cube([int_x + 0.02, bande + 0.01, ep_lunette + aimant_profondeur + 1.2]);
            // cadre qui centre l'écran
            translate([module_x0 - 1.6, module_y0 - 1.6, ep_lunette - 0.01])
                difference() {
                    cube([ecran[0] + 2 * jeu + 3.2, ecran[1] + 2 * jeu + 3.2, 4]);
                    translate([1.6, 1.6, -1]) cube([ecran[0] + 2 * jeu, ecran[1] + 2 * jeu, 6]);
                }
            // bossages pour visser le dos
            for (c = coins_dos()) translate([c[0] - 3, c[1] - 3, 0]) cube([6, 6, H_c - ep_dos]);
            // charnières du couvercle (axe sur l'arête arrière du dessus)
            for (s = seg_couv) larme_x(s[0], s[1] - s[0], axe[0], H_c, r_ch, -0.5);
        }
        // fenêtre de l'écran
        translate([W / 2 + zone_visible_decalage[0] - zone_visible[0] / 2,
                   yc_ecran + zone_visible_decalage[1] - zone_visible[1] / 2, -1])
            cube([zone_visible[0], zone_visible[1], ep_lunette + 2]);
        for (c = coins_dos()) translate([c[0], c[1], H_c - ep_dos - 6]) cylinder(d = trou_insert, h = 7);
        for (x = [16, W - 16]) translate([x, (paroi + bande) / 2, -1]) cylinder(d = aimant_diametre, h = aimant_profondeur + 1);
        // passage de la nappe HDMI et des fils d'alimentation
        translate([x_nappe[0], yl - paroi - 1, H_c - 14]) cube([x_nappe[1] - x_nappe[0], paroi + 2, 7]);
        // charnières : axes + dégagement autour des chapes
        for (s = seg_couv) cyl_x(s[0] - 1, s[1] - s[0] + 2, axe[0], H_c, trou_axe / 2);
        for (s = seg_dos) cyl_x(s[0] - 0.4, s[1] - s[0] + 0.8, axe[0], H_c, deg_chape);
    }
}

// ------------------------------------------------------------- CHAPES DE CHARNIÈRE (2 pièces, vissées sur le toit)
module chape(s) {                  // en position dans l'assemblage
    l = s[1] - s[0];
    difference() {
        union() {
            cyl_x(s[0], l, axe[0], axe[1], r_ch);
            translate([s[0], axe[0], axe[1] - 0.01]) cube([l, 15, 2.5]);                          // semelle
            translate([s[0], axe[0] + butee_y, axe[1] - 0.01]) cube([l, 4.5, butee_hauteur]);    // butée de l'écran
        }
        cyl_x(s[0] - 1, l + 2, axe[0], axe[1], trou_axe / 2);
        for (v = vis_chape(s)) translate([v[0], v[1], axe[1] - 1]) cylinder(d = trou_vis, h = 10);
    }
}

// ------------------------------------------------------------- DOS DU COUVERCLE
module dos_couvercle() {           // face extérieure en bas, plots vers le haut (sens d'impression)
    yl = y_dos - 0.3;
    lx = int_x - 2 * jeu;
    ly = yl - 2 * paroi - 2 * jeu;
    ox = paroi + jeu;
    oy = paroi + jeu;
    longueur_plot = H_c - ep_dos - ep_lunette - ecran_epaisseur_coins - 0.3;
    difference() {
        union() {
            boite_arrondie(lx, ly, ep_dos, rayon_coins - paroi - jeu);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([W / 2 + sx * (ecran[0] / 2 - 5) - ox, (yl - yc_ecran) + sy * (ecran[1] / 2 - 5) - oy, ep_dos - 0.01])
                    cylinder(d = 6, h = longueur_plot + 0.01);
        }
        for (c = coins_dos()) {
            translate([c[0] - ox, yl - c[1] - oy, -1]) cylinder(d = trou_vis, h = ep_dos + 2);
        }
        for (i = [0 : 4]) translate([lx / 2 - 30, ly / 2 - 22 + i * 10, -1]) cube([60, 2.5, ep_dos + 2]);
        // entailles au niveau des charnières
        for (s = concat(seg_dos, seg_couv))
            translate([s[0] - 0.6 - ox, -1, -1]) cube([s[1] - s[0] + 1.2, (yl - paroi - jeu) - (y_dos - deg_chape - 0.3) + 1, ep_dos + 2]);
        if (graver_logo)
            translate([lx / 2, ly - 11, -0.01]) mirror([0, 1, 0]) linear_extrude(0.71) logo(6.5);
    }
}

module dos_couvercle_monte() { translate([paroi + jeu, y_dos - 0.3 - paroi - jeu, H_c]) rotate([180, 0, 0]) dos_couvercle(); }

// ------------------------------------------------------------- COMPOSANTS (fantômes, pour vérifier)
module composants_dos() {
    // PiSugar 3 Plus : batterie plate (dimensions supposées) + carte
    translate([pi_x0 + 12.5, pi_y0 + 8, fond + 0.5]) cube([60, 40, hauteur_poteaux - 1]);
    translate([pi_x0, pi_y0, fond + hauteur_poteaux]) cube([pcb[0], pcb[1], 1.6]);
    // Raspberry Pi 3 B : carte, prises USB/Ethernet, connecteur GPIO, adaptateur HDMI coudé
    translate([pi_x0, pi_y0, z_pcb]) cube([pcb[0], pcb[1], ep_pcb]);
    translate([pi_x0 + pcb[0] - 21, pi_y0 + 2, z_pcb + ep_pcb]) cube([21 + debord_prises, pcb[1] - 4, hauteur_prises_pi]);
    translate([pi_x0 + 7, pi_y0 + 50, z_pcb + ep_pcb]) cube([51, 5, 8.5]);
    translate([pi_x0 + 32 - 10, y_dos + paroi + 0.5, z_pcb + ep_pcb]) cube([20, pi_y0 - y_dos - paroi - 0.5, 8]);
    // ventilateur 30 mm + embase jack
    translate([paroi + 0.2, ventil[0] - 15, ventil[1] - 15]) cube([10, 30, 30]);
    translate([paroi, jack[0], jack[1]]) rotate([0, 90, 0]) cylinder(d = 8, h = 14);
}
module composant_clavier() { translate([paroi + jeu_clavier, paroi + bande + jeu_clavier, fond]) cube(clavier); }
module composant_ecran() {
    translate([W / 2 - ecran[0] / 2, yc_ecran - ecran[1] / 2, ep_lunette]) cube([ecran[0], ecran[1], ecran_epaisseur_coins]);
}

// ------------------------------------------------------------- ASSEMBLAGE
module couvercle_monte(angle) {
    translate([0, axe[0], axe[1]]) rotate([-angle, 0, 0]) translate([0, -axe[0], -axe[1]]) translate([0, 0, z_bac]) {
        couvercle();
        dos_couvercle_monte();
        if (montrer_composants) %composant_ecran();
    }
}
module trappe_montee() { translate([trappe[0], trappe[1], z_haut - 1.2]) trappe_gpio(); }
module chapes() { for (s = seg_dos) chape(s); }

module assemblage() {
    color("#2a2440") base();
    color("#3a3458") capot_dos();
    color("#ff2bd6") { trappe_montee(); chapes(); }
    color("#00e5ff") couvercle_monte(angle_ouverture);
    if (montrer_composants) { %composants_dos(); %composant_clavier(); }
}

// ------------------------------------------------------------- PIÈCES (sens d'impression)
if (piece == "assemblage") assemblage();
else if (piece == "base") base();
else if (piece == "capot_dos")            // toit sur le plateau
    translate([0, D, z_haut]) rotate([180, 0, 0]) capot_dos();
else if (piece == "couvercle") couvercle();
else if (piece == "dos_couvercle") dos_couvercle();
else if (piece == "trappe_gpio") trappe_gpio();
else if (piece == "chape_charniere")      // debout sur sa tranche (à imprimer en 2 exemplaires)
    translate([-(axe[1] - r_ch), -(axe[0] - r_ch), seg_dos[0][1]]) rotate([0, 90, 0]) chape(seg_dos[0]);
// --- vérifications (le volume doit être nul) ---
else if (piece == "verif_composants") {
    intersection() { union() { base(); capot_dos(); trappe_montee(); chapes(); } composants_dos(); }
    intersection() { union() { base(); capot_dos(); } composant_clavier(); }
    intersection() { union() { couvercle(); dos_couvercle_monte(); } composant_ecran(); }
}
else if (piece == "verif_pieces") {
    intersection() { base(); capot_dos(); }
    intersection() { capot_dos(); trappe_montee(); }
    intersection() { capot_dos(); chapes(); }
    intersection() { couvercle(); dos_couvercle_monte(); }
}
else if (piece == "verif_charniere")
    intersection() { union() { base(); capot_dos(); chapes(); composant_clavier(); } couvercle_monte(angle_ouverture); }
