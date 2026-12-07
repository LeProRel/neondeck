# NeonDeck : mémo du projet (pour reprendre une session)

Cyberdeck à base de **Raspberry Pi 3 Model B**. Tout est rédigé en français. L'utilisateur est débutant en Linux :
expliquer étape par étape, **poser des questions avant de concevoir**, et dire clairement ce qui n'a pas été testé sur le vrai matériel.

## Logiciel : NeonDeck OS (dossier `neondeck/`, version dans `neondeck/VERSION`, actuellement 1.8)
- Couche installée par-dessus Raspberry Pi OS Lite 64 bits (Trixie). Première installation : Raspberry Pi Imager,
  puis `PREPARER-CARTE.bat`, qui copie `neondeck/` sur la partition de démarrage et ajoute un `runcmd` cloud-init.
- **Mises à jour** : publier sur la branche `main`, augmenter `neondeck/VERSION`, puis l'utilisateur tape `deck update`
  sur le Pi (git fetch du dépôt, puis `install.sh`).
- Composants :
  - `bin/deck` : menu whiptail, modules, écran, énergie, espace disque, mise à jour ;
  - `deck-banner`, `deck-status` (barre tmux), `deck-monitor` (timer chaque minute) ;
  - `deck-battery` (jauge sysfs, PiSugar ou INA219), `sillage` (jeu réseau Python sans dépendance) ;
  - `deck-fond` / `deck-saison` : thème de Noël automatique du 1er décembre au 1er janvier ;
  - `deck-fond-anime` (Python + libX11 via ctypes, sans dépendance, 1.7) : fond de Noël animé. Il dessine sur la fenêtre
    racine par-dessus `wallpaper-noel-anime.png` (ampoules éteintes, sans flocons) : neige sur 3 couches, guirlandes sur
    tous les sapins avec 6 programmes qui changent toutes les 15 s, éclat de l'étoile, étoiles filantes toutes les 6 à 20 s.
    Il efface en un seul appel (`XFillRectangles` avec le fond `_XROOTPMAP_ID` comme motif).
    - Pause quand une fenêtre visible couvre au moins un quart de l'écran (guirlandes allumées, sans neige).
    - Fond fixe en mode éco ou avec `FOND_ANIME=non` (`deck fond fixe|anime`). Arrêt à la fin de la saison.
    - Positions des ampoules : `config/wallpaper-noel-anime.json`, produit par `outils/make-wallpaper-noel.py --anime`.
    - Aperçu sur PC : `outils/apercu-fond-anime.py` (GIF, Pillow). La classe `Scene` ne dépend pas de X.
    - Journal : `$XDG_RUNTIME_DIR/neondeck-fond-anime.log`.
    - Choix de l'utilisateur : guirlandes sur tous les sapins, programmes qui changent, neige moyenne, fixe en mode éco.
    - **Confirmé sur le Pi par l'utilisateur le 7 décembre 2026 : tout fonctionne.**
    - 1.8 : priorité basse (`nice`), attente de la fin du dessin (`XSync`), au plus la moitié du temps à dessiner
      (`PART_MAX`), cercles des ampoules calculés une seule fois. La mesure est notée dans le journal.
  - `deck-lag` (`deck lag`, 1.8) : mesure 10 s (processeur, carte SD, mémoire, alimentation, paquets réseau,
    programmes actifs) et dit ce qui ralentit le Pi. `ND_RACINE` / `ND_DUREE` : faux /proc et /sys pour les tests ;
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
    **Confirmé sur le Pi le 5 décembre 2026 : tout s'affiche.** Conséquence : le serveur X dessine sans
    accélération sur Pi 3, donc tout ce qui s'anime sur le bureau doit redessiner de petites zones seulement.
- Tous les fichiers doivent rester en **fins de ligne LF**, sans BOM (voir `.gitattributes`).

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
- Lenteur signalée le 7 décembre 2026 : même programmes fermés, la commande `deck` met du temps à s'ouvrir.
  Cause pas encore connue : demander le résultat de `deck lag`. Corrigé en 1.8 sans preuve que ce soit la cause :
  fond animé sans limite, Python lancé chaque minute sans jauge de batterie, `deck-status` trop lourd, réglages
  du gouverneur `ondemand`. Autres pistes : sous-tension, mode éco, trop de paquets sur le réseau local,
  affichage de la console en 1080p. La 1.8 n'est testée que sur PC.
- Mesures réelles du PiSugar (`hauteur_pi`, `fenetre_batterie`) pour ajuster le boîtier.
- Installer `pisugar-server` dans NeonDeck à la réception du PiSugar.
- Configurer l'écran avec `deck screen` à sa réception.
