# NeonDeck : mémo du projet (pour reprendre une session)

Cyberdeck à base de **Raspberry Pi 3 Model B**. Tout est rédigé en français. L'utilisateur est débutant en Linux :
expliquer étape par étape, **poser des questions avant de concevoir**, et dire clairement ce qui n'a pas été testé sur le vrai matériel.

## Logiciel : NeonDeck OS (dossier `neondeck/`, version dans `neondeck/VERSION`, actuellement 1.6)
- Couche installée par-dessus Raspberry Pi OS Lite 64 bits (Trixie). Première installation : Raspberry Pi Imager,
  puis `PREPARER-CARTE.bat`, qui copie `neondeck/` sur la partition de démarrage et ajoute un `runcmd` cloud-init.
- **Mises à jour** : publier sur la branche `main`, augmenter `neondeck/VERSION`, puis l'utilisateur tape `deck update`
  sur le Pi (git fetch du dépôt, puis `install.sh`).
- Composants :
  - `bin/deck` : menu whiptail, modules, écran, énergie, espace disque, mise à jour ;
  - `deck-banner`, `deck-status` (barre tmux), `deck-monitor` (timer chaque minute) ;
  - `deck-battery` (jauge sysfs, PiSugar ou INA219), `sillage` (jeu réseau Python sans dépendance) ;
  - `deck-fond` / `deck-saison` : thème de Noël automatique du 1er décembre au 1er janvier ;
  - `deck-apps` : menu des applis rangées par rubriques (catalogue `config/applications.list`, seules les applis
    installées s'affichent). Rofi sur le bureau (Alt+d, clic gauche sur la barre), whiptail dans le terminal
    (`deck applis`, entrée « Applications » du menu). `deck-apps --liste` montre ce que le menu contient.
- Bureau i3 lancé à la demande (`deck gui`), config dans `config/`. `xinitrc` impose `Xft.dpi` (réglage `DPI`,
  96 par défaut, dans `/etc/neondeck.conf`).
- Barre du bureau sans texte sur le Pi 3, sur le téléviseur de l'utilisateur : seulement un carré rose et des traits.
  - 1.5 : le DPI n'y a rien changé. Une photo a montré que la barre garde la place exacte de chaque info, sans
    dessiner les lettres. Alt+d (rofi, 32 bits) et urxvt affichent bien leur texte.
  - 1.6 : `xorg_accel_apply` (lib/common.sh) coupe glamor sur Pi 0 à 3 (`AccelMethod msdri3`, comme le
    `20-noglamor.conf` de Raspberry Pi OS). Pas avec un écran SPI. En plus, `i3bar --transparency` (32 bits).
    Pas encore confirmé sur le Pi. Tous les fichiers doivent rester en **fins de ligne LF**,
  sans BOM (voir `.gitattributes`).

## Matériel retenu (pas encore acheté, sauf le Pi)
PiSugar 3 Plus (batterie plate sous le Pi), écran HDMI 5" de 121 × 78 mm (Elecrow RR050 / SunFounder),
clavier Rii Mini i8 AZERTY, ventilateur 30 mm. Budget d'environ 128 € hors port.

## Boîtier imprimé en 3D (dossier `boitier/`, OpenSCAD paramétrique)
- v3 « mini-portable » : 152,5 × 179,5 × 39,5 mm. Clavier dans un bac à l'avant, Pi + PiSugar dans un dos à l'arrière,
  écran qui se rabat sur le clavier. Axe de charnière sur l'arête avant du toit, avec 2 chapes vissées et une butée vers 113°.
- Pièces : `base`, `capot_dos` (imprimé toit en bas), `couvercle`, `dos_couvercle`, `chape_charniere` (×2), `trappe_gpio`.
- Les pièces `verif_*` du fichier `.scad` servent aux tests de collision : l'intersection doit être vide.
  Jamais imprimé à ce jour.

## En attente
- Confirmer sur le Pi (après `deck update` en 1.6) que la barre du bureau affiche bien les infos, la date et l'heure.
  Si ce n'est toujours pas le cas, lire `~/.local/share/xorg/Xorg.0.log` (lignes glamor / AccelMethod).
- Mesures réelles du PiSugar (`hauteur_pi`, `fenetre_batterie`) pour ajuster le boîtier.
- Installer `pisugar-server` dans NeonDeck à la réception du PiSugar.
- Configurer l'écran avec `deck screen` à sa réception.
