# NeonDeck OS : un système pour ton cyberdeck (Raspberry Pi 3)

NeonDeck OS, c'est **Raspberry Pi OS Lite 64 bits** (Debian Trixie, le système officiel, stable et à jour)
plus une **couche NeonDeck** qui le transforme en cyberdeck :

- un terminal néon (cyan, magenta, violet) avec une barre d'état : batterie, température, RAM, place sur la SD, IP, heure ;
- la commande **`deck`** : un menu pour tout régler sans connaître Linux par cœur ;
- un **bureau graphique ultra-léger** (i3), lancé seulement quand tu en as besoin (`deck gui`), pour économiser la RAM et la batterie ;
- des **modules à la carte** : réseau, électronique, radio, programmation, multimédia, navigateur. La place est vérifiée **avant** chaque installation ;
- une **surveillance automatique** de la carte SD, de la batterie et de l'alimentation ;
- le français et le clavier AZERTY partout.

---

## 1. Ce qu'il te faut

- Un Raspberry Pi 3 et une alimentation correcte (5 V / 2,5 A), ou ta batterie ;
- une carte microSD de 16 Go ou plus ;
- un écran (n'importe quel HDMI pour commencer) et un clavier USB ;
- **Raspberry Pi Imager** sur le PC : <https://www.raspberrypi.com/software/>

## 2. Installation (environ 10 minutes de ta part)

### Étape A : flasher la carte avec Raspberry Pi Imager

1. Ouvre Raspberry Pi Imager.
2. **Appareil** : Raspberry Pi 3.
3. **Système** : *Raspberry Pi OS (other)* puis **Raspberry Pi OS Lite (64-bit)**.
4. **Stockage** : ta carte microSD de 16 Go. ⚠️ Vérifie bien que c'est la carte : tout ce qu'elle contient sera effacé.
5. Dans la **personnalisation**, remplis :
   - **Nom d'hôte** : `neondeck` ;
   - **Localisation** : fuseau `Europe/Paris`, clavier `fr` ;
   - **Utilisateur** : le nom et le mot de passe de ton choix (retiens-les !) ;
   - **Wi-Fi** : le nom de ta box, son mot de passe, pays `FR` ;
   - **SSH** : active-le si tu veux contrôler le Pi depuis ton PC (facultatif).
6. Lance l'écriture et attends la fin.

> Ton mot de passe et celui du Wi-Fi ne sont tapés que dans Imager : NeonDeck n'y touche jamais.

### Étape B : ajouter NeonDeck sur la carte

1. Retire puis remets la carte dans le PC. Une petite partition **bootfs** apparaît.
   Si elle n'apparaît pas (fréquent avec les lecteurs de cartes Realtek), c'est qu'elle n'a pas de lettre : ouvre
   **Gestion des disques** (clic droit sur Démarrer), fais un clic droit sur la partition FAT32 de 512 Mo de la carte,
   puis **Modifier la lettre de lecteur** > **Ajouter**. ⚠️ Si Windows propose de *formater* : **Annuler** !
2. Double-clique sur **`PREPARER-CARTE.bat`**.
3. Le script trouve la carte tout seul, copie le dossier `neondeck` (environ 120 Ko) et programme l'installation au premier démarrage.
   Il ne formate rien et n'efface rien. Une copie de `user-data` est gardée sous le nom `user-data.avant-neondeck`.

### Étape C : premier démarrage

1. Éjecte la carte proprement, mets-la dans le Pi, branche l'écran et le clavier, **puis** l'alimentation.
2. Le Pi démarre, se connecte au Wi-Fi et installe NeonDeck tout seul. Ça prend **15 à 40 minutes** ; il redémarre à la fin.
3. Connecte-toi : le logo NEONDECK apparaît. Tape **`deck`** pour ouvrir le menu.

Si l'installation automatique n'a pas eu lieu (pas de Wi-Fi, par exemple), connecte-toi et tape :

```
sudo bash /boot/firmware/neondeck/install.sh
```

---

## 3. Utilisation

### La commande `deck`

| Commande | Effet |
|---|---|
| `deck` | ouvre le menu |
| `deck applis` | les applications rangées par rubriques (Jeux, Internet, Outils…) |
| `deck gui` | lance le bureau graphique (Alt+Shift+E pour revenir au terminal) |
| `deck module list` | liste les modules |
| `deck module install reseau` | installe un module (la place est vérifiée avant) |
| `deck module remove reseau` | retire un module et libère la place |
| `deck space` | place sur la carte SD et ce qu'on peut nettoyer |
| `deck space clean` | nettoie sans risque (cache, journaux, temporaires) |
| `deck wifi` | change de réseau Wi-Fi |
| `deck power eco` / `normal` / `perf` | mode d'énergie |
| `deck screen ...` | réglages de l'écran (voir plus bas) |
| `deck fond anime` / `fixe` | fond d'écran de Noël animé ou fixe |
| `deck status` | infos détaillées (température, alimentation, batterie…) |
| `deck lag` | le Pi rame ? Mesure pendant 10 secondes et dit ce qui le ralentit |
| `deck update` | met à jour le système (la place est vérifiée avant) |
| `deck note` | ouvre une note du jour dans `~/notes` |
| `deck autologin on` | démarre sans demander le mot de passe |

### Raccourcis du terminal (tmux)

On appuie d'abord sur **Ctrl+b**, on lâche, puis on tape la touche :

| Touche | Effet |
|---|---|
| `c` | nouvel onglet |
| `n` / `p` | onglet suivant / précédent |
| `\|` / `-` | couper l'écran en deux (vertical / horizontal) |
| flèches | passer d'une moitié à l'autre |
| `m` | ouvrir le menu `deck` dans un onglet |
| `d` | quitter tmux (tout reste ouvert en arrière-plan) |

### Raccourcis du bureau (i3) : touche **Alt** (à gauche de l'espace, pas Alt Gr)

Le bureau démarre **vide** : c'est normal, les fenêtres s'ouvrent au clavier, et chaque nouvelle fenêtre
prend automatiquement toute la place disponible. Un rappel des touches s'affiche à l'ouverture et reste dans la barre du haut.

| Touche | Effet |
|---|---|
| **Alt+F1** | **affiche toutes les touches** |
| Alt+d | applications : choisis une rubrique (Jeux, Internet…), puis l'appli. Échap = retour |
| Alt+Shift+d | lancer une commande en tapant son nom |
| Alt+Entrée | terminal |
| clic gauche sur la barre du haut | applications (comme Alt+d) |
| clic droit sur la barre du haut | menu `deck` |
| Alt+q | fermer la fenêtre |
| Alt+flèches | changer de fenêtre (Alt+Shift+flèches pour la déplacer) |
| Alt+1 … Alt+0 | bureaux virtuels 1 à 10 |
| Alt+f | plein écran |
| Alt+r | redimensionner (flèches, puis Entrée) |
| Alt+m | menu `deck` |
| Impr écran | capture dans `~/captures` |
| Alt+Shift+E | quitter le bureau |

### Le thème de Noël (du 1er décembre au 1er janvier)

Le terminal et le bureau passent en couleurs de Noël tout seuls. Sur le bureau, le fond est **animé** :
la neige tombe, les guirlandes des sapins s'allument (le programme de lumières change toutes les 15 secondes),
l'étoile du grand sapin scintille, et une étoile filante passe de temps en temps.

- L'animation se met en pause quand une fenêtre couvre le fond. Si le Pi peine, elle passe d'elle-même à moins
  d'images par seconde.
- En mode éco (`deck power eco`), le fond redevient fixe pour économiser la batterie.
- `deck fond fixe` coupe l'animation, et `deck fond anime` la remet.
- Pour forcer le thème : `THEME=noel` ou `THEME=normal` dans `/etc/neondeck.conf` (par défaut : `THEME=auto`).

### Outils toujours présents

`mc` (fichiers), `micro` (éditeur simple : Ctrl+S enregistre, Ctrl+Q quitte), `btop` / `htop` (moniteur),
`ncdu` (ce qui prend de la place), `w3m` (web en mode texte), `nmtui` (réseau), `git`, `curl`.

### Mises à jour (sans sortir la carte)

```
deck update            # cherche une nouvelle version de NeonDeck sur GitHub, l'installe, puis met à jour le système
deck update --check    # regarde seulement s'il y a du nouveau
```

Le cyberdeck vérifie aussi **tout seul toutes les 12 heures** quand il a Internet. Si une nouvelle version existe,
c'est écrit au démarrage du terminal, dans la barre d'état (`MAJ 1.3`) et dans le menu `deck`.
Les nouvelles versions sont publiées dans le dépôt GitHub indiqué dans `/opt/neondeck/UPDATE_REPO`
(pour en changer : `UPDATE_REPO=…` dans `/etc/neondeck.conf`).
Sans Internet, la mise à jour par la carte SD marche toujours : `PREPARER-CARTE.bat` sur le PC, puis `deck update`.

---

## 4. Les modules

Les tailles sont des estimations : **le chiffre exact s'affiche avant chaque installation**, et l'installation est refusée s'il ne
resterait pas au moins 1 Go libre.

| Module | Contenu | Taille |
|---|---|---|
| `bureau` | bureau i3, terminal néon, lanceur, notifications | ~250 Mo |
| `reseau` | nmap, tshark, aircrack-ng, wavemon, arp-scan, bettercap… (+ Wireshark si le bureau est installé) | ~300 Mo |
| `electronique` | GPIO (gpiozero, lgpio), I2C, SPI, série (minicom), avrdude (+ PulseView) | ~80 Mo |
| `radio` | RTL-SDR : rtl_fm, rtl_433, multimon-ng (+ Gqrx) | ~40 Mo (+400 Mo pour Gqrx) |
| `dev` | Python (pip, venv), compilateur C, sqlite, ripgrep, shellcheck (+ Geany) | ~250 Mo |
| `multimedia` | cmus (musique), mpv (vidéo, marche même sans bureau) (+ RetroArch et 5 émulateurs) | ~200 Mo (+150 Mo) |
| `jeux` | NetHack, ninvaders, bastet, moon-buggy, nsnake, nudoku, greed, freesweep, bsdgames (+ Armagetron Advanced en 3D) | ~25 Mo (+60 Mo) |
| `navigateur` | Chromium (lent avec 1 Go de RAM, mais ça dépanne) | ~350 Mo |

Les parties graphiques (entre parenthèses) s'ajoutent toutes seules quand le module `bureau` est installé.
Avec tous les modules, il reste environ 7 Go libres sur ta carte de 16 Go.

> ⚠️ **Réseau & sécurité** : n'utilise ces outils que sur **ton** réseau ou avec une autorisation écrite. Scanner ou attaquer
> le réseau de quelqu'un d'autre est illégal. Le Wi-Fi intégré du Pi 3 ne gère pas le « mode moniteur » : pour aircrack-ng,
> il faut une clé Wi-Fi USB compatible.

> 🎮 **Rétro** : RetroArch est livré sans jeux. Mets **tes propres** sauvegardes de jeux dans `~/roms`.

### Sillage : le jeu en réseau de NeonDeck

Des motos de lumière laissent un mur derrière elles. Si tu touches un mur, un sillage (même le tien) ou une autre moto, tu es éliminé.
Le dernier en piste gagne la manche, et le premier à 5 manches gagne la partie. De 2 à 6 joueurs, avec des bots si besoin.
Sillage est **toujours installé** : tape `sillage`, ou choisis-le dans le menu `deck` > Applications > Jeux (et avec **Alt+d** > Jeux sur le bureau).

| Touches | |
|---|---|
| flèches, **Z Q S D** (AZERTY) ou **W A S D** | diriger |
| Échap | quitter |
| Entrée / `+` / `-` | dans le salon de celui qui héberge : lancer la partie / ajouter un bot / retirer un bot |

- **Seul** : « Solo contre des bots ».
- **Sur le même Wi-Fi** : un joueur choisit « Héberger une partie », les autres « Rejoindre une partie sur le Wi-Fi ».
  La partie apparaît toute seule dans la liste.
- **Par Internet** : celui qui héberge doit ouvrir le **port 47800 (TCP)** de sa box vers son cyberdeck. Cherche
  « redirection de port » ou « NAT/PAT » dans l'interface de ta box, et mets l'adresse IP affichée dans le salon.
  Les autres choisissent « Rejoindre par adresse » et tapent l'**adresse IP publique** de celui qui héberge.
  Cette adresse est visible dans l'interface de sa box. Pense à refermer le port quand tu ne joues plus.
- **Serveur toujours allumé** (PC, NAS…) : `sillage --serveur` (options `--port`, `--bots`, `--nom`).
  Le serveur n'a besoin que de Python 3 : il marche aussi sous Windows avec `python sillage --serveur`.

Tous les joueurs doivent avoir la même version : si Sillage dit « version différente », faites tous `deck update`.

---

## 5. Espace disque : ce qui est surveillé

**Sur le PC** : le projet ne pèse que quelques centaines de Ko, et Imager télécharge environ 500 Mo.

**Sur la carte SD du cyberdeck** :
- la documentation et les traductions inutiles ne sont pas installées (plusieurs centaines de Mo gagnés) ;
- les paquets téléchargés sont effacés après chaque installation ;
- les journaux système sont limités à 50 Mo ;
- **à 85 %** : une alerte s'affiche dans la barre d'état et au démarrage ;
- **à 95 %** : un nettoyage automatique se lance, et un message prévient s'il ne suffit pas ;
- `deck space` montre ce qui prend de la place, et `deck space clean` fait le ménage.

Les seuils se changent dans `/etc/neondeck.conf` (`DISK_WARN`, `DISK_CRIT`, `MARGIN_MB`).

---

## 6. Batterie et énergie

- **Alerte de sous-tension** : si l'alimentation est trop faible (problème courant avec les batteries), « SOUS-TENSION »
  s'affiche en rouge dans la barre d'état.
- **Jauge de batterie**, détectée automatiquement :
  - les cartes batterie qui ont un pilote Linux ;
  - **PiSugar** (avec son logiciel installé) ;
  - les **UPS HAT Waveshare** et leurs clones (puce INA219 aux adresses I2C 0x42 / 0x43). Dans ce cas, le pourcentage est une estimation tirée de la tension.
  - une simple powerbank n'a pas de jauge : la barre affiche alors seulement les alertes.
- **Arrêt propre automatique** à 5 % de batterie, pour protéger la carte SD (`BAT_SHUTDOWN` dans `/etc/neondeck.conf`).
- `deck power eco` : processeur ralenti, Bluetooth coupé, LED éteintes, fond d'écran fixe. C'est l'autonomie maximale.
  `deck power normal` remet les réglages standards.

---

## 7. L'écran (pour plus tard)

Par défaut, NeonDeck fonctionne avec **n'importe quel écran HDMI**. Quand tu auras choisi le tien :

```
deck screen hdmi 1024x600      # petit écran HDMI qui s'affiche mal : forcer sa résolution
deck screen dsi                # écran tactile officiel Raspberry Pi 7"
deck screen dsi2               # Raspberry Pi Touch Display 2
deck screen spi piscreen       # écran SPI 3,5" sur GPIO (le nom de l'« overlay » est dans sa doc)
deck screen rotate 180         # tourner l'image (console + bureau)
deck screen font grande        # texte plus gros dans la console
```

Puis redémarre : `sudo reboot`. Les fichiers d'origine sont sauvegardés sous `config.txt.avant-neondeck` et
`cmdline.txt.avant-neondeck`. Donne-moi le modèle exact de ton écran quand tu l'auras, et je t'indiquerai le bon réglage.

---

## 8. Dépannage

| Problème | Solution |
|---|---|
| Le Pi rame | Ferme tes programmes, puis tape `deck lag` : il mesure l'alimentation, le processeur, la mémoire, la carte SD et le réseau, et affiche ce qui ralentit le Pi. |
| L'installation ne s'est pas lancée | `sudo bash /boot/firmware/neondeck/install.sh` |
| Suivre l'installation | `deck log` (ou `tail -f /var/log/neondeck-install.log`) |
| Pas de Wi-Fi | `deck wifi` |
| Je ne veux pas tmux au démarrage | `touch ~/.neondeck-sans-tmux` |
| Revenir au terminal depuis le bureau | Alt+Shift+E |
| La carte est pleine | `deck space`, puis `deck space clean`, ou `deck module remove …` |
| Mettre à jour NeonDeck | `deck update` (voir « Mises à jour » plus haut) |
| Texte de la barre du bureau trop petit ou trop gros | ajoute `DPI=120` (plus gros) ou `DPI=80` (plus petit) dans `/etc/neondeck.conf` (`sudo micro /etc/neondeck.conf`), puis relance le bureau. Par défaut : 96 |
| Ajouter une appli au menu des applications | une ligne dans `/opt/neondeck/config/applications.list` (le mode d'emploi est en haut du fichier ; il est remplacé à chaque mise à jour) |

---

## 9. Le boîtier imprimé en 3D

Un boîtier fin à clapet (4 cm d'épaisseur : écran 5", clavier Rii Mini i8, Pi + PiSugar dans un dos à l'arrière) est fourni dans
[`boitier/`](boitier/LISEZ-MOI-BOITIER.md) : les fichiers STL prêts à imprimer, et le modèle OpenSCAD réglable.

---

## 10. Contenu du projet

```
PREPARER-CARTE.bat      à double-cliquer après le flash (lance preparer-carte.ps1)
preparer-carte.ps1      copie NeonDeck sur la carte et programme l'installation
LISEZ-MOI.md            ce guide
outils/make-wallpaper.py   génère le fond d'écran néon
outils/make-wallpaper-noel.py   génère les fonds de Noël (fixe, et socle du fond animé avec --anime)
outils/apercu-fond-anime.py     aperçu du fond animé sur un PC, en GIF (il faut Pillow)
boitier/                le boîtier imprimé en 3D (OpenSCAD + STL + aperçus)
neondeck/               ce qui va sur la carte puis dans /opt/neondeck
  install.sh            installation de la base (sur le Pi)
  bin/deck              le menu et toutes les commandes deck
  bin/deck-apps         le menu des applications par rubriques (Alt+d, deck applis)
  bin/deck-monitor      surveillance chaque minute (SD, batterie, alimentation)
  bin/deck-battery      lecture de la jauge de batterie
  bin/deck-status       barre d'état du terminal
  bin/deck-lag          mesure de ce qui ralentit le Pi (deck lag)
  bin/deck-banner       écran d'accueil
  bin/deck-fond         pose le fond d'écran selon la saison
  bin/deck-fond-anime   le fond de Noël animé (Python, sans dépendance)
  bin/sillage           le jeu de motos de lumière en réseau (Python, sans dépendance)
  lib/common.sh         fonctions partagées
  modules/*.list        contenu de chaque module
  config/               thème néon : console, tmux, i3, terminal, lanceur, fond d'écran
  config/applications.list  le catalogue du menu des applications
  systemd/              services de démarrage et de surveillance
```
