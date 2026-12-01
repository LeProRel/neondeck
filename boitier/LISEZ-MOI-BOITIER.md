# Boîtier NeonDeck v3 : cyberdeck fin, style industriel

Un **mini-portable** de 4 cm d'épaisseur :
- **devant**, le bac du clavier Rii Mini i8 ;
- **derrière**, un **dos** qui contient le Raspberry Pi 3 B posé sur sa batterie plate **PiSugar 3 Plus** ;
- l'**écran 5"** se rabat sur le clavier et affleure avec le dos. Une fois ouvert, il **tient tout seul** et bute vers 113°.

| Ouvert | Fermé |
|---|---|
| ![ouvert](apercu/ouvert.png) | ![fermé](apercu/ferme.png) |
| ![côté droit](apercu/cote-droit.png) | ![côté gauche](apercu/cote-gauche.png) |

**Fermé : 152,5 × 179,5 × 39,5 mm.** Les charnières dépassent de 6 mm au maximum, et le passant de dragonne de 5,5 mm à gauche.
C'est environ **35 % de volume en moins** que la v2, et **2,4 fois moins épais** (4 cm au lieu de 9,6).

## Les prises

| Endroit | Accès |
|---|---|
| **Dos, côté droit** | 4 × USB + Ethernet du Pi, et la recharge USB-C / le bouton du PiSugar |
| **Dos, côté gauche** | Grille du ventilateur 30 mm, prise casque, passant de dragonne |
| **Dos, sur le toit** | **Trappe GPIO** vissée, juste au-dessus des broches du Pi : enlève 2 vis et branche tes fils (une fente laisse passer des fils même trappe fermée) |
| **Dessous** | Aérations, 4 logements de patins antidérapants |

La sortie GPIO se fait maintenant par une trappe directement au-dessus des broches, au lieu d'une nappe et d'un
connecteur sur le côté : c'est plus fin, et il n'y a pas de câble en plus.

## Les pièces (dossier `stl/`)

| Fichier | Taille | Sens d'impression |
|---|---|---|
| `base.stl` | 152,5 × 179,5 × 20,9 mm | fond sur le plateau |
| `capot_dos.stl` | 158 × 73 × 38 mm | **toit sur le plateau** (déjà posé dans ce sens) |
| `couvercle.stl` | 152,5 × 110 × 22 mm | face écran sur le plateau |
| `dos_couvercle.stl` | 148 × 101 × 11 mm | face gravée « NEONDECK » sur le plateau |
| `chape_charniere.stl` | 19 × 10 × 17 mm | **à imprimer 2 fois**, debout (déjà posée dans ce sens) |
| `trappe_gpio.stl` | 61 × 16,5 × 1,2 mm | à plat |

PLA ou PETG, couches de 0,2 mm, 3 périmètres, remplissage 15 à 20 %, **sans supports**. Tout tient sur un plateau de 30 × 30 cm.

## À acheter

| Quantité | Pièce | Pour quoi |
|---|---|---|
| 1 | **PiSugar 3 Plus** (5000 mAh) | Batterie plate sous le Pi, compatible Pi 3B |
| 18 | Inserts laiton à chaud **M2.5** (Ø 3,5 mm) | 4 poteaux, 4 bossages du capot, 2 de la trappe, 4 des chapes, 4 du dos de l'écran |
| 18 | Vis **M2.5 × 6 mm** (tête bombée, elles restent visibles) | Idem |
| 2 | Vis **M3 × 35 mm** + écrous M3 freinés (nylstop) | Axes des charnières : serre l'écrou pour régler la dureté |
| 4 | Aimants néodyme **5 × 2 mm** | Fermeture de l'écran |
| 1 | Ventilateur 30 × 30 × 10 mm, 5 V | Côté gauche du dos |
| 1 | Nappe HDMI souple 20 cm + embouts (côté Pi : **coudé**) | Du Pi à l'écran, par la fente de la charnière |
| 1 | Rallonge jack 3,5 mm mâle → **femelle à visser** (Ø 6 mm), 10 cm | Prise casque |
| 4 | Fils Dupont femelle-femelle | Alimentation de l'écran (broches 2 = 5 V et 6 = GND) et du ventilateur (broches 4 et 14) |
| 4 | Patins adhésifs Ø 8 mm | Sous la base |

## Avant d'imprimer : les cotes à vérifier

Les valeurs par défaut sont **prudentes**. Quand tu auras les pièces, mesure :

- `hauteur_poteaux` : du fond au **dessous de la carte PiSugar** (10 mm par défaut) ;
- `hauteur_pi` : du fond au **dessous de la carte du Pi**, PiSugar monté (17 mm par défaut). Si c'est moins, tout le deck s'affine d'autant ;
- `fenetre_batterie` / `fenetre_batterie_centre` : la position de la **prise USB-C et du bouton** du PiSugar, côté droit ;
- `ecran`, `ecran_epaisseur`, `zone_visible` : les cotes de ton écran ;
- `butee_hauteur` : l'angle maximal de l'écran. Plus haut, il s'arrête plus tôt (5,75 mm = environ 113°).

## Modifier et refaire les STL

1. Installe **OpenSCAD** (gratuit, version « development snapshot ») : <https://openscad.org/downloads.html>.
2. Ouvre `neondeck-boitier.scad`, puis **Fenêtre > Customizer**.
3. Choisis la pièce dans `piece`, **F6**, puis **Fichier > Exporter > STL**.

## Montage

1. Pose les inserts au fer à souder : poteaux et bossages de la base et du capot, trappe, chapes (par le dessus du toit), dos de l'écran.
2. Colle les aimants dans la bande avant de la base et dans le couvercle, en vérifiant qu'ils **s'attirent**.
3. Visse le PiSugar sur les 4 poteaux, puis le Pi dessus avec les entretoises du PiSugar. L'HDMI doit être vers l'avant et les USB vers la droite.
4. Branche l'embout HDMI coudé, la rallonge jack (à visser à gauche), le ventilateur (broches 4 et 14) et les 2 fils
   d'alimentation de l'écran (broches 2 et 6).
5. Pose le **capot** sur le dos et visse-le **par en dessous** (4 vis). Passe la nappe et les 2 fils par la fente avant.
6. Visse les **2 chapes** sur le toit, la butée vers l'arrière.
7. Dans le couvercle : place l'écran dans son cadre, branche la nappe et l'alimentation, puis visse le dos (4 vis apparentes).
8. Assemble les charnières avec les vis M3 et les écrous freinés, puis visse la trappe GPIO.
9. Pose le clavier dans son bac. Pour le recharger, soulève-le par l'encoche avant.

## Logiciel

NeonDeck sait lire la jauge du PiSugar via le logiciel officiel `pisugar-server`, mais celui-ci **n'est pas encore
installé automatiquement** : il faudra l'ajouter à NeonDeck quand tu auras le PiSugar.

## Ce qui a été vérifié (sur ordinateur)

- Les 6 pièces sont des volumes fermés, sans erreur, et chacune tient sur le plateau.
- Aucune pièce ne traverse un composant : PiSugar, Pi, prises, broches GPIO, HDMI, ventilateur, jack, clavier, écran.
- L'écran s'ouvre **librement de 0 à 112°**, puis **bute contre les chapes** (testé de 0 à 120°).
- Rien n'a encore été imprimé ni monté en vrai : les cotes des composants viennent des fiches des fabricants, et
  l'épaisseur du PiSugar 3 Plus n'est pas publiée. C'est pour ça que les hauteurs sont réglables.
