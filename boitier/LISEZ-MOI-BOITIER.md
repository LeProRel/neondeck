# Boîtier NeonDeck v2 : cyberdeck à clapet compact, imprimé en 3D

Un **mini-portable** : l'écran 5" dans le couvercle, et le clavier **Rii Mini i8 fixé dans la base** au-dessus
de l'électronique (Raspberry Pi 3 Model B posé sur la carte batterie Waveshare UPS HAT (B)).

| Ouvert | Fermé |
|---|---|
| ![ouvert](apercu/ouvert.png) | ![fermé](apercu/ferme.png) |
| ![côté droit](apercu/cote-droit.png) | ![intérieur](apercu/interieur.png) |

**Encombrement fermé : 152,5 × 116,5 × 95,6 mm**, charnière comprise (+ 5,5 mm pour le passant de dragonne).

Ce qui impose la taille :
- le clavier (147 × 98 mm) fixe la largeur et la profondeur ;
- l'empilement Pi + carte batterie à 18650 (environ 52 mm, prises USB comprises) fixe la hauteur.

Avec une batterie plate **PiSugar 3 Plus** (compatible Pi 3B), le boîtier serait environ 1,5 cm moins haut.

## Les prises

| Côté | Accès |
|---|---|
| **Gauche** (panneau magenta amovible) | 4 × USB + Ethernet du Pi, et une fenêtre pour l'interrupteur et la charge de l'UPS |
| **Droite** | **Connecteur GPIO 40 broches** (nappe depuis le Pi), **prise casque** jack 3,5 mm, passant de dragonne |
| **Avant** | Grille du ventilateur 30 mm, encoche pour soulever le clavier |
| **Arrière** | Charnière, passage de la nappe HDMI et du câble d'alimentation de l'écran, aérations |

## Les 5 pièces (dossier `stl/`)

| Fichier | Taille | Sens d'impression |
|---|---|---|
| `base.stl` | 158 × 116,5 × 84 mm | à plat, ouverture vers le haut |
| `couvercle.stl` | 152,5 × 116,5 × 19,2 mm | face écran sur le plateau |
| `dos_couvercle.stl` | 148 × 104 × 11,3 mm | face gravée « NEONDECK » sur le plateau |
| `plateau.stl` | 148 × 99 × 2 mm | à plat |
| `panneau_ports.stl` | 67 × 52 × 2,4 mm | à plat. **Imprime-le en premier** pour vérifier l'alignement avec les prises |

Réglages conseillés : PLA ou PETG, couches de 0,2 mm, 3 périmètres, remplissage 15 à 20 %, **sans supports**
(les rebords intérieurs sont à 45°). Tout tient sur un plateau de 30 × 30 cm.

## À acheter en plus

| Quantité | Pièce | Pour quoi |
|---|---|---|
| 11 | Inserts laiton à chaud **M2.5** (Ø 3,5 mm) | 4 poteaux de l'UPS, 3 colonnes du plateau, 4 bossages du dos |
| 11 | Vis **M2.5 × 6 mm** | UPS, plateau, dos de l'écran |
| 2 | Vis **M3 × 40 mm** + écrous M3 freinés (nylstop) | Axes des charnières : serre l'écrou pour régler la dureté |
| 4 | Aimants néodyme **5 × 2 mm** | Fermeture du couvercle (à coller, attention au sens) |
| 1 | Ventilateur 30 × 30 × 10 mm, 5 V | Derrière la grille avant |
| 1 | Nappe HDMI souple + embouts (côté Pi : **coudé**) | Du Pi à l'écran |
| 1 | Nappe **IDC 40 fils femelle-femelle**, 15 cm | Du GPIO du Pi au connecteur du côté droit |
| 1 | Rallonge jack 3,5 mm mâle → **femelle à visser** (Ø 6 mm), 10 à 15 cm | Prise casque sur le côté droit |
| 1 | Câble court USB-A → micro-USB | Alimentation de l'écran par la sortie « 5V OUT » de l'UPS |
| 1 | Dragonne (cordelette) | Passant sur le côté droit |

## Avant d'imprimer la base : les cotes à vérifier

Les cotes par défaut sont **prudentes** : les pièces rentreront même si les vraies sont un peu plus grandes.
Quand tu auras les composants, tu pourras gagner quelques millimètres en mesurant :

- `hauteur_ups` : de la table au **dessous de la carte UPS**, Pi monté dessus (22 mm par défaut) ;
- `hauteur_pi` : de la table au **dessous de la carte du Pi** (34 mm par défaut) ;
- `fenetre_ups` / `fenetre_ups_centre` : la position de l'**interrupteur** et de la **prise de charge** de l'UPS.
  Si elles ne sont pas du côté des prises USB du Pi, envoie-moi une photo et je déplace l'ouverture ;
- `ecran`, `ecran_epaisseur`, `zone_visible` : les cotes de ton écran.

## Modifier les cotes et refaire les STL

1. Installe **OpenSCAD** (gratuit) : <https://openscad.org/downloads.html>. Prends une version « development
   snapshot », bien plus rapide.
2. Ouvre `neondeck-boitier.scad`, puis **Fenêtre > Customizer** : chaque cote a un curseur ou une case.
3. Choisis la pièce dans `piece` (ou `assemblage` pour tout voir, couvercle ouvert selon `angle_ouverture`).
4. **F6** pour calculer, puis **Fichier > Exporter > STL**.

## Montage

1. Pose les inserts au fer à souder : poteaux, colonnes et bossages du couvercle.
2. Colle les aimants dans la base et dans le couvercle, en vérifiant d'abord qu'ils **s'attirent**.
3. Visse le ventilateur derrière la grille avant (soufflant vers l'intérieur), branché sur 5 V / GND.
4. Côté droit : enfonce le connecteur femelle de la nappe GPIO dans son cadre (une goutte de colle), et visse la prise jack.
5. Visse l'ensemble UPS + Pi sur les 4 poteaux, prises USB contre le côté gauche. Branche :
   - la nappe GPIO : sur le Pi, plie-la à plat juste au-dessus du connecteur ;
   - la rallonge jack ;
   - l'embout HDMI coudé.
6. Passe la nappe HDMI et le câble d'alimentation de l'écran par la fente arrière.
7. Glisse le **panneau des prises** dans ses rails, côté gauche, par le haut.
8. Visse le **plateau** (3 vis) et pose le clavier dans son logement. Pour le recharger, soulève-le par l'encoche avant.
9. Dans le couvercle : écran dans son cadre, branche la nappe et l'alimentation, puis visse le dos.
10. Assemble les charnières avec les vis M3 et les écrous freinés.

## Ce qui a été vérifié (sur ordinateur)

- Les 5 pièces sont des volumes fermés, sans erreur, et chacune tient sur le plateau d'impression.
- Aucune pièce ne traverse un composant : Pi, UPS, batteries, ventilateur, connecteurs GPIO, jack, HDMI, clavier, écran.
- Les composants ne se gênent pas entre eux.
- Le couvercle s'ouvre **de 0 à 150°** sans toucher la base (testé tous les 15°).
- Rien n'a encore été imprimé ni monté en vrai : les cotes des composants viennent des fiches des fabricants.
