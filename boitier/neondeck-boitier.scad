// =====================================================================
//  NEONDECK // boîtier à clapet pour cyberdeck Raspberry Pi 3  (v2 compacte)
//
//  Raspberry Pi 3 Model B + Waveshare UPS HAT (B) + écran HDMI 5"
//  + clavier Rii Mini i8 fixé dans la base, comme un mini portable.
//  Prises : USB + Ethernet + fenêtre UPS (côté gauche),
//           GPIO 40 broches + prise casque (côté droit), ventilateur 30 mm.
//
//  Utilisation : ouvre ce fichier dans OpenSCAD, Fenêtre > Customizer
//  pour régler les cotes, F6 pour calculer, puis Fichier > Exporter STL.
//  Toutes les cotes sont en millimètres.
// =====================================================================

/* [Pièce à afficher] */
// Pièce à afficher ou à exporter en STL
piece = "assemblage"; // [assemblage, base, panneau_ports, plateau, couvercle, dos_couvercle]
// Angle d'ouverture de l'écran (assemblage seulement)
angle_ouverture = 110; // [0:5:180]
// Montrer les composants en transparence (assemblage seulement)
montrer_composants = true;

/* [Électronique : à mesurer quand tu as les pièces] */
// Fond du boîtier -> dessous de la carte UPS (hauteur des 4 poteaux)
hauteur_ups = 22; // [3:0.5:40]
// Fond du boîtier -> dessous de la carte du Raspberry Pi
hauteur_pi = 34; // [10:0.5:60]
// Hauteur des prises USB / Ethernet au-dessus de la carte du Pi
hauteur_prises_pi = 16.5;
// Ouverture côté gauche pour l'interrupteur et la charge de l'UPS : [largeur, hauteur]
fenetre_ups = [40, 14];
// Centre de cette ouverture : [distance depuis l'avant (intérieur), hauteur au-dessus du fond]
fenetre_ups_centre = [46, 23];
// Connecteur GPIO (nappe 40 fils, côté droit) : centre [distance depuis l'avant, hauteur]
gpio_centre = [44, 44];
// Prise casque (rallonge jack 3,5 mm à visser, côté droit) : centre [distance depuis l'avant, hauteur]
jack_centre = [92, 28];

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

/* [Impression] */
paroi = 2.0;
fond = 2.0;
rayon_coins = 4;
jeu = 0.4;
// Trous pour inserts laiton M2.5 à chaud (Ø 3.5 mm)
trou_insert = 3.6;
// Trous de passage des vis M2.5
trou_vis = 2.9;
// Aimants néodyme 5 x 2 mm
aimant_diametre = 5.2;
aimant_profondeur = 2.2;
// Graver « NEONDECK » sur le dos de l'écran et le panneau des prises
graver_logo = true;
$fn = 48;

/* [Hidden] */
pcb = [85, 56];
ep_pcb = 1.4;
ep_panneau = 2.4;
debord_prises = 2.5;          // les prises USB dépassent de la carte du Pi
bande = 5;                    // bande avant (aimants + butée du clavier)
ep_plateau = 2.0;
ep_lunette = 1.6;
ep_dos = 1.6;
r_ch = 3.75;                  // rayon des charnières
trou_axe = 3.3;               // axe : vis M3
degagement = 7.8;             // rayon de dégagement autour de l'axe
cote_colonne = 6;
idc = [56, 9, 9.5];           // connecteur femelle IDC 2x20 : longueur, largeur, hauteur

int_x = clavier[0] + 2 * jeu_clavier;
int_y = clavier[1] + 2 * jeu_clavier + bande;
W = int_x + 2 * paroi;
D = int_y + 2 * paroi;
pi_x0 = paroi + ep_panneau + debord_prises + 0.5;
pi_y0 = paroi + 18;
z_pcb_pi = fond + hauteur_pi;
z_plateau = z_pcb_pi + ep_pcb + hauteur_prises_pi + 1;
z_haut = z_plateau + ep_plateau + clavier[2] + 0.5;
H_c = ep_lunette + ecran_epaisseur + 1 + ep_dos;
axe_y = D + r_ch + 0.5;
axe_z = z_haut + r_ch;
seg_base = [[10, 28], [W - 28, W - 10]];
seg_couv = [[28.4, 46], [W - 46, W - 28.4]];
yc_ecran = (bande + D) / 2;
rail_av = pi_y0 - 9.5;                // rails du panneau des prises (côté gauche)
rail_ar = pi_y0 + pcb[1] + 1.5;
panneau_y = [rail_av + 3 + jeu / 2, rail_ar + 3 - jeu / 2];
panneau_h = z_plateau - 0.5 - fond;
ventil = [pi_x0 + pcb[0] - 31.5, z_pcb_pi + ep_pcb];   // centre du ventilateur [x, z]
x_nappe = W / 2;
gpio = [paroi + gpio_centre[0], fond + gpio_centre[1]];
jack = [paroi + jack_centre[0], fond + jack_centre[1]];

// ------------------------------------------------------------- outils
module boite_arrondie(x, y, h, r) {
    rr = max(r, 0.5);
    hull() for (i = [rr, x - rr], j = [rr, y - rr]) translate([i, j, 0]) cylinder(r = rr, h = h);
}

module cyl_x(x0, longueur, y, z, r) {
    translate([x0, y, z]) rotate([0, 90, 0]) cylinder(r = r, h = longueur);
}

module prisme_yz(x0, longueur, points) {           // polygone dans le plan (y, z), extrudé le long de x
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(longueur) polygon(points);
}

function trous_pi() = [for (dx = [23.5, 81.5], dy = [3.5, 52.5]) [pi_x0 + dx, pi_y0 + dy]];
// colonnes vissées qui portent le plateau (l'avant gauche repose sur le rail du panneau)
function colonnes() = [
    [paroi + cote_colonne / 2, D - paroi - cote_colonne / 2],
    [W - paroi - cote_colonne / 2, D - paroi - cote_colonne / 2],
    [W - paroi - cote_colonne / 2, paroi + bande + 3 + cote_colonne / 2]
];
// appui central supplémentaire (sans vis)
appui = [W - 40, pi_y0 + 42];
function coins_dos() = [for (x = [paroi + cote_colonne / 2, W - paroi - cote_colonne / 2],
                             y = [paroi + bande + cote_colonne / 2, D - paroi - cote_colonne / 2]) [x, y]];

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

module logo(taille, mot = "NEONDECK") {    // centré sur l'origine, hauteur = taille
    p = taille / 7;
    largeur = (len(mot) * 6 - 1) * p;
    translate([-largeur / 2, -taille / 2])
        for (i = [0 : len(mot) - 1], r = [0 : 6], c = [0 : 4])
            if (glyphe(mot[i])[r][c] == "1")
                translate([(i * 6 + c) * p, (6 - r) * p]) square(p + 0.01);
}

// ------------------------------------------------------------- BASE
module charniere_base(s) {
    l = s[1] - s[0];
    translate([s[0], D - paroi, z_haut - 0.01]) cube([l, axe_y - (D - paroi), r_ch + 0.01]);
    cyl_x(s[0], l, axe_y, axe_z, r_ch);
    prisme_yz(s[0], l, [[D - 0.5, z_haut - 8.5], [D - 0.5, z_haut + 0.01], [D + 8, z_haut + 0.01]]);
}

module rails_panneau() {
    for (y0 = [rail_av, rail_ar]) {
        fente_y = (y0 == rail_av) ? y0 + 3 : y0;
        difference() {
            translate([paroi - 0.01, y0, fond - 0.01]) cube([ep_panneau + 2.6, 6, z_plateau - fond + 0.01]);
            translate([paroi - 0.1, fente_y, fond]) cube([ep_panneau + jeu + 0.1, 3, z_plateau]);
        }
    }
}

module passant_dragonne() {         // petit pont vertical : la cordelette passe derrière la barre
    translate([W - 0.01, D - 24, fond + 3]) difference() {
        cube([5.5, 13, 11]);
        translate([-0.1, 3, -1]) cube([3.1, 7, 13]);
    }
}

module base() {
    difference() {
        union() {
            difference() {
                boite_arrondie(W, D, z_haut, rayon_coins);
                translate([paroi, paroi, fond]) boite_arrondie(int_x, int_y, z_haut, rayon_coins - paroi);
            }
            // bande avant (aimants + butée du clavier) et rebord qui porte l'avant du plateau
            translate([paroi - 0.01, paroi - 0.01, z_plateau]) cube([int_x + 0.02, bande + 0.01, z_haut - z_plateau]);
            // (rebord à 45° pour s'imprimer sans support, interrompu au niveau du ventilateur)
            for (seg = [[paroi - 0.01, ventil[0] - 16], [ventil[0] + 16, W - paroi + 0.01]])
                prisme_yz(seg[0], seg[1] - seg[0], [[paroi - 0.01, z_plateau - 11], [paroi - 0.01, z_plateau + 0.01],
                                                    [paroi + bande + 3, z_plateau + 0.01], [paroi + bande + 3, z_plateau - 3]]);
            // poteaux de la carte UPS
            for (p = trous_pi()) translate([p[0], p[1], fond - 0.01]) cylinder(d = 7, h = hauteur_ups + 0.01);
            // colonnes du plateau + appui central
            for (c = colonnes())
                translate([c[0] - cote_colonne / 2, c[1] - cote_colonne / 2, fond - 0.01])
                    cube([cote_colonne, cote_colonne, z_plateau - fond + 0.01]);
            translate([appui[0], appui[1], fond - 0.01]) cylinder(d = 7, h = z_plateau - fond + 0.01);
            rails_panneau();
            // cadre intérieur qui tient le connecteur GPIO contre la paroi droite
            translate([W - paroi - 4, gpio[0] - idc[0] / 2 - 1.5, gpio[1] - idc[1] / 2 - 1.5])
                cube([4.01, idc[0] + 3, idc[1] + 3]);
            for (s = seg_base) charniere_base(s);
            passant_dragonne();
        }
        // logement du connecteur GPIO + fenêtre vers l'extérieur
        translate([W - paroi - 4.1, gpio[0] - idc[0] / 2 - jeu / 2, gpio[1] - idc[1] / 2 - jeu / 2])
            cube([4.1, idc[0] + jeu, idc[1] + jeu]);
        translate([W - paroi - 1, gpio[0] - 25.75, gpio[1] - 3]) cube([paroi + 2, 51.5, 6]);
        // prise casque (embase jack 3,5 mm à visser, Ø 6 mm)
        translate([W - paroi - 1, jack[0], jack[1]]) rotate([0, 90, 0]) cylinder(d = 6.2, h = paroi + 2);
        // trous des poteaux et des colonnes
        for (p = trous_pi()) translate([p[0], p[1], fond + hauteur_ups - 7]) cylinder(d = trou_insert, h = 8);
        for (c = colonnes()) translate([c[0], c[1], z_plateau - 7]) cylinder(d = trou_insert, h = 8);
        // grande ouverture côté gauche (fermée par le panneau des prises)
        translate([-1, rail_av + 6, fond + 2]) cube([paroi + 1.01, rail_ar - rail_av - 6, z_plateau - fond - 4]);
        // ventilateur 30 mm à l'avant : grille + 4 vis
        for (i = [-2 : 2]) translate([ventil[0] - 11, -1, ventil[1] + i * 5 - 1.25]) cube([22, paroi + 2, 2.5]);
        for (dx = [-12, 12], dz = [-12, 12])
            translate([ventil[0] + dx, -1, ventil[1] + dz]) rotate([-90, 0, 0]) cylinder(d = 3.2, h = paroi + 2);
        // aérations à l'arrière
        for (i = [0 : 4]) translate([W - 52 + i * 7, D - paroi - 1, fond + 10]) cube([3, paroi + 2, 22]);
        // passage de la nappe HDMI et du câble d'alimentation de l'écran
        translate([x_nappe - 16, D - paroi - 1, z_plateau - 8]) cube([32, paroi + 2, 6]);
        // aimants
        for (x = [16, W - 16]) translate([x, (paroi + bande) / 2, z_haut - aimant_profondeur]) cylinder(d = aimant_diametre, h = aimant_profondeur + 1);
        // encoche pour sortir le clavier (recharge)
        translate([W / 2 - 15, paroi - 0.5, z_plateau + ep_plateau + 4]) cube([30, bande + 1, z_haut]);
        // charnières : axes + dégagement pour les charnières du couvercle
        for (s = seg_base) cyl_x(s[0] - 1, s[1] - s[0] + 2, axe_y, axe_z, trou_axe / 2);
        for (s = seg_couv) cyl_x(s[0] - 0.4, s[1] - s[0] + 0.8, axe_y, axe_z, degagement);
    }
}

// ------------------------------------------------------------- PANNEAU DES PRISES (côté gauche)
module panneau_ports() {           // en position dans la base
    difference() {
        translate([paroi, panneau_y[0], fond]) cube([ep_panneau, panneau_y[1] - panneau_y[0], panneau_h]);
        // prises USB + Ethernet du Pi
        translate([paroi - 1, pi_y0 + 1, z_pcb_pi + ep_pcb - 0.5]) cube([ep_panneau + 2, pcb[1] - 2, hauteur_prises_pi + 1]);
        // interrupteur / charge de l'UPS
        translate([paroi - 1, paroi + fenetre_ups_centre[0] - fenetre_ups[0] / 2, fond + fenetre_ups_centre[1] - fenetre_ups[1] / 2])
            cube([ep_panneau + 2, fenetre_ups[0], fenetre_ups[1]]);
        if (graver_logo)
            translate([paroi + 0.6, (panneau_y[0] + panneau_y[1]) / 2, fond + 7])
                rotate([90, 0, -90]) linear_extrude(0.61) logo(4.5);
    }
}

// ------------------------------------------------------------- PLATEAU (sous le clavier)
module plateau() {                  // posé à plat, coin en (0, 0, 0)
    lx = int_x - 2 * jeu;
    ly = int_y - bande - 2 * jeu;
    ox = paroi + jeu;
    oy = paroi + bande + jeu;
    difference() {
        boite_arrondie(lx, ly, ep_plateau, rayon_coins - paroi - jeu);
        for (c = colonnes()) {
            translate([c[0] - ox, c[1] - oy, -1]) cylinder(d = trou_vis, h = ep_plateau + 2);
            translate([c[0] - ox, c[1] - oy, ep_plateau - 1.2]) cylinder(d = 5.4, h = 2);
        }
        // aérations au-dessus du Pi
        for (i = [0 : 3]) translate([pi_x0 - ox + 10, pi_y0 - oy + 12 + i * 9, -1]) cube([60, 3, ep_plateau + 2]);
    }
}

// ------------------------------------------------------------- COUVERCLE (écran)
module charniere_couv(s) {
    l = s[1] - s[0];
    translate([s[0], D - paroi, 0]) cube([l, axe_y - (D - paroi), r_ch]);
    cyl_x(s[0], l, axe_y, r_ch, r_ch);
}

module couvercle() {               // lunette en bas (z = 0), comme pour l'impression
    module_x0 = W / 2 - ecran[0] / 2 - jeu;
    module_y0 = yc_ecran - ecran[1] / 2 - jeu;
    difference() {
        union() {
            difference() {
                boite_arrondie(W, D, H_c, rayon_coins);
                translate([paroi, paroi, ep_lunette]) boite_arrondie(int_x, int_y, H_c, rayon_coins - paroi);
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
            for (c = coins_dos())
                translate([c[0] - cote_colonne / 2, c[1] - cote_colonne / 2, 0]) cube([cote_colonne, cote_colonne, H_c - ep_dos]);
            for (s = seg_couv) charniere_couv(s);
        }
        // fenêtre de l'écran
        translate([W / 2 + zone_visible_decalage[0] - zone_visible[0] / 2,
                   yc_ecran + zone_visible_decalage[1] - zone_visible[1] / 2, -1])
            cube([zone_visible[0], zone_visible[1], ep_lunette + 2]);
        for (c = coins_dos()) translate([c[0], c[1], H_c - ep_dos - 7]) cylinder(d = trou_insert, h = 8);
        for (x = [16, W - 16]) translate([x, (paroi + bande) / 2, -1]) cylinder(d = aimant_diametre, h = aimant_profondeur + 1);
        // passage de la nappe HDMI et du câble d'alimentation
        translate([x_nappe - 16, D - paroi - 1, ep_lunette]) cube([32, paroi + 2, 6]);
        // charnières : axes + dégagement pour les charnières de la base
        for (s = seg_couv) cyl_x(s[0] - 1, s[1] - s[0] + 2, axe_y, r_ch, trou_axe / 2);
        for (s = seg_base) cyl_x(s[0] - 0.4, s[1] - s[0] + 0.8, axe_y, r_ch, degagement);
    }
}

// ------------------------------------------------------------- DOS DU COUVERCLE
module dos_couvercle() {           // face extérieure en bas, plots vers le haut (pour l'impression)
    lx = int_x - 2 * jeu;
    ly = int_y - 2 * jeu;
    ox = paroi + jeu;
    oy = paroi + jeu;
    longueur_plot = H_c - ep_dos - ep_lunette - ecran_epaisseur_coins - 0.3;
    difference() {
        union() {
            boite_arrondie(lx, ly, ep_dos, rayon_coins - paroi - jeu);
            // plots qui appuient sur les coins de l'écran
            for (sx = [-1, 1], sy = [-1, 1])
                translate([W / 2 + sx * (ecran[0] / 2 - 5) - ox, D - yc_ecran + sy * (ecran[1] / 2 - 5) - oy, ep_dos - 0.01])
                    cylinder(d = 6, h = longueur_plot + 0.01);
        }
        for (c = coins_dos()) {
            translate([c[0] - ox, D - c[1] - oy, -1]) cylinder(d = trou_vis, h = ep_dos + 2);
            translate([c[0] - ox, D - c[1] - oy, -1]) cylinder(d = 5.4, h = 2.2);
        }
        // aérations
        for (i = [0 : 4]) translate([lx / 2 - 30, ly / 2 - 20 + i * 10, -1]) cube([60, 3, ep_dos + 2]);
        if (graver_logo)
            translate([lx / 2, 13, -0.01]) mirror([0, 1, 0]) linear_extrude(0.71) logo(6.5);
    }
}

// ------------------------------------------------------------- COMPOSANTS (fantômes, pour vérifier)
module composants_base() {
    // UPS HAT (B) + batteries (supposées sous la carte)
    translate([pi_x0, pi_y0, fond + hauteur_ups]) cube([pcb[0], pcb[1], 1.6]);
    for (dy = [9, 28]) translate([pi_x0 + 9, pi_y0 + dy, fond + hauteur_ups - 19.5]) cube([67, 19, 19.5]);
    // Raspberry Pi 3 B
    translate([pi_x0, pi_y0, z_pcb_pi]) cube([pcb[0], pcb[1], ep_pcb]);
    translate([pi_x0 - debord_prises, pi_y0 + 2, z_pcb_pi + ep_pcb]) cube([21 + debord_prises, pcb[1] - 4, hauteur_prises_pi]);
    // connecteur de la nappe GPIO sur le Pi
    translate([pi_x0 + pcb[0] - 32.5 - idc[0] / 2, pi_y0 + 3.5 - idc[1] / 2, z_pcb_pi + ep_pcb]) cube([idc[0], idc[1], idc[2]]);
    // connecteur GPIO côté droit + embase jack
    translate([W - paroi - 4 - 6, gpio[0] - idc[0] / 2, gpio[1] - idc[1] / 2]) cube([idc[2], idc[0], idc[1]]);
    translate([W - paroi - 14, jack[0], jack[1]]) rotate([0, 90, 0]) cylinder(d = 8, h = 14);
    // adaptateur HDMI coudé
    translate([pi_x0 + pcb[0] - 32 - 10, pi_y0 + pcb[1], z_pcb_pi + ep_pcb]) cube([20, 14, 8]);
    // ventilateur 30 mm
    translate([ventil[0] - 15, paroi + 0.2, ventil[1] - 15]) cube([30, 10, 30]);
    // clavier
    translate([paroi + jeu_clavier, paroi + bande + jeu_clavier, z_plateau + ep_plateau]) cube(clavier);
}

module composants_couvercle() {
    translate([W / 2 - ecran[0] / 2, yc_ecran - ecran[1] / 2, ep_lunette]) cube([ecran[0], ecran[1], ecran_epaisseur_coins]);
}

// ------------------------------------------------------------- ASSEMBLAGE
module couvercle_monte(angle) {
    translate([0, axe_y, axe_z]) rotate([-angle, 0, 0]) translate([0, -axe_y, -axe_z]) translate([0, 0, z_haut]) {
        couvercle();
        translate([paroi + jeu, D - paroi - jeu, H_c]) rotate([180, 0, 0]) dos_couvercle();
        if (montrer_composants) %composants_couvercle();
    }
}

module plateau_monte() { translate([paroi + jeu, paroi + bande + jeu, z_plateau]) plateau(); }

module assemblage() {
    color("#2a2440") base();
    color("#ff2bd6") panneau_ports();
    color("#3a3458") plateau_monte();
    color("#00e5ff") couvercle_monte(angle_ouverture);
    if (montrer_composants) %composants_base();
}

// ------------------------------------------------------------- PIÈCES POSÉES POUR L'IMPRESSION
if (piece == "assemblage") assemblage();
else if (piece == "base") base();
else if (piece == "panneau_ports")      // face extérieure vers le haut
    translate([0, -panneau_y[0], paroi + ep_panneau]) rotate([0, 90, 0]) translate([0, 0, -fond]) panneau_ports();
else if (piece == "plateau") plateau();
else if (piece == "couvercle") couvercle();
else if (piece == "dos_couvercle") dos_couvercle();
// --- vérifications (utilisées par les tests ; le volume doit être nul) ---
else if (piece == "verif_base_composants") intersection() { base(); composants_base(); }
else if (piece == "verif_base_pieces") {
    intersection() { base(); panneau_ports(); }
    intersection() { base(); plateau_monte(); }
    intersection() { panneau_ports(); composants_base(); }
    intersection() { plateau_monte(); composants_base(); }
}
else if (piece == "verif_couvercle") {
    intersection() { couvercle(); composants_couvercle(); }
    intersection() { couvercle(); translate([paroi + jeu, D - paroi - jeu, H_c]) rotate([180, 0, 0]) dos_couvercle(); }
}
else if (piece == "verif_charniere") {   // couvercle à angle_ouverture contre la base et le clavier
    intersection() { base(); couvercle_monte(angle_ouverture); }
    intersection() { composants_base(); couvercle_monte(angle_ouverture); }
}
else if (piece == "verif_composants_entre_eux") {   // les composants ne doivent pas se chevaucher entre eux
    intersection() { translate([pi_x0 + pcb[0] - 32.5 - idc[0] / 2, pi_y0 + 3.5 - idc[1] / 2, z_pcb_pi + ep_pcb]) cube([idc[0], idc[1], idc[2]]);
                     translate([ventil[0] - 15, paroi + 0.2, ventil[1] - 15]) cube([30, 10, 30]); }
    intersection() { translate([W - paroi - 4 - 6, gpio[0] - idc[0] / 2, gpio[1] - idc[1] / 2]) cube([idc[2], idc[0], idc[1]]);
                     plateau_monte(); }
}
