# Boîtier NeonDeck : cyberdeck à clapet imprimé en 3D

Un **mini-portable** : l'écran 5" dans le couvercle, et dans la base le Raspberry Pi 3 Model B posé sur la
carte batterie Waveshare UPS HAT (B). Le clavier **Rii Mini i8** se range sur le dessus, comme le clavier d'un portable.

| Ouvert | Fermé |
|---|---|
| ![ouvert](apercu/ouvert.png) | ![fermé](apercu/ferme.png) |

**Encombrement fermé : environ 155 × 122 × 100 mm** (charnière comprise). La hauteur dépend surtout de
l'empilement Pi + UPS : voir « Avant d'imprimer » plus bas.

## Les 5 pièces (dossier `stl/`)

| Fichier | Taille | Sens d'impression | Remarques |
|---|---|---|---|
| `base.stl` | 155 × 122 × 87 mm | à plat, ouverture vers le haut | La plus longue à imprimer. L'ouverture côté gauche fait un pont de 74 mm : un léger affaissement ne gêne pas, le panneau le cache |
| `couvercle.stl` | 155 × 121 × 21 mm | face écran sur le plateau | Aucun support nécessaire |
| `dos_couvercle.stl` | 149 × 107 × 13 mm | face gravée « NEONDECK » sur le plateau | Les 4 plots qui maintiennent l'écran vers le haut |
| `plateau.stl` | 149 × 100 × 2,4 mm | à plat | Le clavier se pose dessus |
| `panneau_ports.stl` | 80 × 53 × 2,4 mm | à plat | Côté prises. **Imprime-le en premier** : en 20 minutes, tu vérifies que les ouvertures tombent face aux prises |

Réglages conseillés : PLA ou PETG, couches de 0,2 mm, 3 périmètres, remplissage 15 à 20 %, **sans supports**.
Tout tient sur un plateau de 30 × 30 cm.

## Visserie et petites pièces à acheter

| Quantité | Pièce | Pour quoi |
|---|---|---|
| 12 | Inserts laiton à chaud **M2.5** (Ø 3,5 mm) | 4 poteaux de l'UPS, 4 colonnes du plateau, 4 bossages du dos |
| 12 | Vis **M2.5 × 6 mm** | UPS, plateau, dos de l'écran |
| 2 | Vis **M3 × 40 mm** + écrous M3 freinés (nylstop) | Axes des 2 charnières : serre l'écrou pour régler la dureté |
| 4 | Aimants néodyme **6 × 3 mm** | Fermeture du couvercle (à coller, attention au sens) |
| 1 | Ventilateur 30 × 30 × 10 mm, 5 V | Vissé derrière la grille avant, branché sur les broches 5 V / GND du Pi |
| 1 | Nappe HDMI souple + 2 embouts (dont 1 coudé) | Du Pi à l'écran, en passant derrière la charnière |

Sans inserts, mets `trou_insert = 2.2` dans le fichier : les vis se vissent alors directement dans le plastique.

## Avant d'imprimer : mesure ton empilement Pi + UPS

La documentation Waveshare ne donne pas la hauteur de l'ensemble. Les valeurs par défaut sont une estimation,
en supposant les batteries sous la carte UPS. **Quand tu as les pièces**, monte le Pi sur l'UPS, pose l'ensemble
sur la table, puis mesure :

- `hauteur_ups` : de la table au **dessous de la carte UPS** (22 mm par défaut) ;
- `hauteur_pi` : de la table au **dessous de la carte du Pi** (34 mm par défaut) ;
- l'emplacement de l'**interrupteur** et de la **prise de charge 8,4 V** de l'UPS. Si elles sont du côté des prises
  USB du Pi, règle `fenetre_ups` et `fenetre_ups_centre` ; si elles sont ailleurs, envoie-moi une photo et je
  déplace l'ouverture.

Vérifie aussi l'écran : `ecran` (taille du module), `ecran_epaisseur` et `zone_visible`.

## Modifier les cotes et refaire les STL

1. Installe **OpenSCAD** (gratuit) : <https://openscad.org/downloads.html>. Prends une version récente
   (« development snapshot »), bien plus rapide.
2. Ouvre `neondeck-boitier.scad`, puis **Fenêtre > Customizer** : toutes les cotes ont un curseur ou une case.
3. Choisis la pièce dans `piece` (ou `assemblage` pour tout voir, couvercle ouvert selon `angle_ouverture`).
4. **F6** pour calculer, puis **Fichier > Exporter > STL**.

## Montage

1. Pose les inserts au fer à souder dans les poteaux, les colonnes et les bossages du couvercle.
2. Colle les aimants dans la base et dans le couvercle, en vérifiant d'abord qu'ils **s'attirent**.
3. Visse le ventilateur derrière la grille avant (soufflant vers l'intérieur).
4. Visse l'ensemble UPS + Pi sur les 4 poteaux, prises USB contre le côté gauche.
5. Branche l'embout HDMI coudé sur le Pi et passe la nappe par la fente arrière.
6. Glisse le **panneau des prises** dans ses rails (côté gauche), par le haut.
7. Visse le **plateau** sur les 4 colonnes et pose le clavier dessus.
8. Dans le couvercle : place l'écran dans son cadre, branche la nappe (entrée par la fente arrière), visse le dos.
9. Assemble les charnières avec les vis M3 et les écrous freinés.

## Ce qui a été vérifié (sur ordinateur)

- Les 5 pièces sont des volumes fermés, sans erreur, et chacune tient sur le plateau d'impression.
- Aucune pièce n'en traverse une autre, ni les composants (Pi, UPS, batteries, ventilateur, clavier, écran).
- Le couvercle s'ouvre **de 0 à 150°** sans toucher la base (testé tous les 15°).
- Rien n'a encore été imprimé ni monté en vrai : les cotes des composants viennent des fiches des fabricants.
