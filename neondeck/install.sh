#!/bin/bash
# NeonDeck OS - installation de la base, sur le Raspberry Pi.
#   Lancement automatique au 1er démarrage (cloud-init) :  install.sh --firstboot
#   Lancement manuel / mise à jour :  sudo bash /boot/firmware/neondeck/install.sh
set -u

if [ "$(id -u)" -ne 0 ]; then
  echo "Lance-moi avec sudo :  sudo bash $0" >&2
  exit 1
fi

SRC="$(cd "$(dirname "$0")" && pwd)"
FIRSTBOOT=0
[ "${1:-}" = "--firstboot" ] && FIRSTBOOT=1

# shellcheck source=lib/common.sh
. "$SRC/lib/common.sh"
DEST=/opt/neondeck
LOG=/var/log/neondeck-install.log

mkdir -p "$ND_STATE/modules" "$ND_RUN"
chmod 755 "$ND_RUN"

if [ "$FIRSTBOOT" = 1 ] && [ -f "$ND_STATE/installed" ]; then
  echo "NeonDeck déjà installé, rien à faire."
  exit 0
fi

exec 9>"$ND_RUN/install.lock"
flock -n 9 || { echo "Une installation NeonDeck est déjà en cours."; exit 1; }

exec > >(tee -a "$LOG") 2>&1
touch "$ND_RUN/installing"
trap 'rm -f "$ND_RUN/installing"' EXIT

# Message affiché si quelqu'un se connecte pendant l'installation
cat > /etc/profile.d/00-neondeck-install.sh <<'EOF'
if [ -e /run/neondeck/installing ]; then
  printf '\n\033[93m[!] NeonDeck OS est en cours d installation (10 a 30 min).\033[0m\n'
  printf '    Pour suivre :  tail -f /var/log/neondeck-install.log\n\n'
fi
EOF

say "===== NeonDeck OS : installation de la base ($(date '+%F %T')) ====="
say "Espace libre sur la carte SD : $(human_mb "$(disk_free_mb /)")"

# ---------- 1. Fichiers NeonDeck -> /opt/neondeck ----------
say "Copie des fichiers NeonDeck dans $DEST"
if [ "$SRC" != "$DEST" ]; then
  rm -rf "$DEST.new"
  mkdir -p "$DEST.new"
  cp -r "$SRC"/. "$DEST.new"/
  rm -rf "$DEST"
  mv "$DEST.new" "$DEST"
fi
# Si un fichier a été modifié sous Windows : retirer les fins de ligne CRLF
find "$DEST" -type f \( -name '*.sh' -o -name '*.list' -o -name '*.conf' -o -name '*.rasi' -o -name '*.txt' \
  -o -name '*.vtrgb' -o -name 'Xresources' -o -name 'xinitrc' -o -name 'config' -o -name 'dunstrc' \
  -o -name '*.service' -o -name '*.timer' -o -name 'VERSION' -o -name 'UPDATE_REPO' -o -path "$DEST/bin/*" \) \
  -exec sed -i 's/\r$//' {} +
rm -rf "$DEST"/bin/__pycache__
chmod 755 "$DEST"/install.sh
for f in "$DEST"/bin/*; do
  [ -f "$f" ] || continue
  chmod 755 "$f"
  ln -sf "$f" "/usr/local/bin/$(basename "$f")"
done
ND_DIR="$DEST"

# ---------- 2. Économies de place sur la carte SD ----------
say "Réglages pour économiser la carte SD"
cat > /etc/dpkg/dpkg.cfg.d/90-neondeck-place <<'EOF'
# NeonDeck : ne pas installer la documentation ni les traductions inutiles (gain de place)
path-exclude=/usr/share/doc/*
path-include=/usr/share/doc/*/copyright
path-exclude=/usr/share/locale/*
path-include=/usr/share/locale/fr*
path-include=/usr/share/locale/en*
path-include=/usr/share/locale/locale.alias
path-exclude=/usr/share/man/??/*
path-exclude=/usr/share/man/??_*/*
path-include=/usr/share/man/fr*
EOF
cat > /etc/apt/apt.conf.d/90-neondeck <<'EOF'
// NeonDeck : supprimer les paquets téléchargés après installation, pas de traductions
APT::Keep-Downloaded-Packages "false";
Acquire::Languages "none";
EOF
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/90-neondeck.conf <<'EOF'
[Journal]
SystemMaxUse=50M
RuntimeMaxUse=30M
EOF
systemctl restart systemd-journald 2>/dev/null || true

# ---------- 3. Paquets de base ----------
say "Mise à jour de la liste des paquets (connexion Internet nécessaire)…"
if ! apt_update; then
  warn "Impossible de joindre les serveurs de paquets. Vérifie le Wi-Fi puis relance :"
  warn "  sudo bash $DEST/install.sh"
  exit 1
fi

BASE_PKGS=(
  tmux mc micro ncdu htop btop git curl wget rsync unzip w3m bc
  whiptail console-setup kbd rfkill iw
  i2c-tools "python3-smbus|python3-smbus2"
  network-manager avahi-daemon
)
say "Installation des outils de base…"
apt_install_available "${BASE_PKGS[@]}" || warn "Certains paquets de base ont échoué (voir $LOG)"

# Mémoire compressée (zram) : utile avec seulement 1 Go de RAM
if ! grep -q zram /proc/swaps 2>/dev/null; then
  say "Activation de la mémoire compressée (zram)"
  apt_install_available zram-tools
  if [ -f /etc/default/zramswap ]; then
    sed -i -e 's/^#\?ALGO=.*/ALGO=zstd/' -e 's/^#\?PERCENT=.*/PERCENT=50/' /etc/default/zramswap
    systemctl restart zramswap 2>/dev/null || true
  fi
fi

# ---------- 4. Langue, clavier, fuseau, I2C (pour la jauge batterie) ----------
say "Français, clavier AZERTY, heure de Paris"
if command -v raspi-config >/dev/null; then
  raspi-config nonint do_change_locale fr_FR.UTF-8 || true
  raspi-config nonint do_configure_keyboard fr || true
  raspi-config nonint do_change_timezone Europe/Paris || true
  raspi-config nonint do_wifi_country FR || true
  raspi-config nonint do_i2c 0 || true
fi
# Filet de sécurité (date et heure en français, à l'heure de Paris) : on vérifie que c'est bien appliqué
if ! locale -a 2>/dev/null | grep -qiE '^fr_FR\.utf-?8$'; then
  sed -i -E 's/^#[[:space:]]*(fr_FR\.UTF-8 UTF-8)/\1/' /etc/locale.gen 2>/dev/null
  grep -q '^fr_FR\.UTF-8 UTF-8' /etc/locale.gen 2>/dev/null || echo 'fr_FR.UTF-8 UTF-8' >> /etc/locale.gen
  locale-gen >/dev/null 2>&1 || warn "Impossible de préparer la langue française (locale-gen)."
fi
if locale -a 2>/dev/null | grep -qiE '^fr_FR\.utf-?8$'; then
  update-locale LANG=fr_FR.UTF-8 2>/dev/null || true
fi
if [ "$(readlink -f /etc/localtime)" != /usr/share/zoneinfo/Europe/Paris ]; then
  timedatectl set-timezone Europe/Paris 2>/dev/null || ln -sf /usr/share/zoneinfo/Europe/Paris /etc/localtime
fi
timedatectl set-ntp true 2>/dev/null || true   # remise à l'heure par Internet (le Pi 3 n'a pas d'horloge à pile)

# Bureau : pas d'accélération glamor sur Pi 0 à 3 (sinon le texte de la barre du haut n'est pas dessiné)
xorg_accel_apply

# Police de la console : Terminus, lisible sur petit écran
if [ -f /etc/default/console-setup ]; then
  sed -i -e 's/^FONTFACE=.*/FONTFACE="Terminus"/' -e 's/^FONTSIZE=.*/FONTSIZE="8x16"/' \
         -e 's/^CODESET=.*/CODESET="Uni2"/' /etc/default/console-setup
fi

# ---------- 5. Réglages NeonDeck ----------
if [ ! -f "$ND_CONF" ]; then
  cat > "$ND_CONF" <<'EOF'
# Réglages NeonDeck OS (modifiables avec la commande deck, ou à la main)
POWER_MODE=normal
ROTATE=0
DISK_WARN=85
DISK_CRIT=95
BAT_SHUTDOWN=5
MARGIN_MB=1024
EOF
fi
echo 'd /run/neondeck 0755 root root -' > /etc/tmpfiles.d/neondeck.conf

# Écran de connexion néon
if [ ! -f /etc/issue.avant-neondeck ]; then cp /etc/issue /etc/issue.avant-neondeck 2>/dev/null || true; fi
{
  printf '\\e{lightmagenta}'
  sed 's/\\/\\\\/g' "$DEST/config/logo.txt"
  printf '\\e{lightcyan}  // CYBERDECK OS  -  \\n  -  IP \\4\\e{reset}\n\n'
} > /etc/issue

# Sillage dans le lanceur d'applications du bureau (Alt+d)
mkdir -p /usr/local/share/applications
cat > /usr/local/share/applications/sillage.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Sillage
Comment=Motos de lumière en réseau (NeonDeck)
Exec=sillage
Terminal=true
Categories=Game;
EOF

# ---------- 6. Services ----------
say "Installation des services NeonDeck"
cp "$DEST"/systemd/*.service "$DEST"/systemd/*.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable neondeck-boot.service neondeck-monitor.timer
systemctl start neondeck-monitor.timer 2>/dev/null || true

# ---------- 7. Configuration de l'utilisateur ----------
setup_home() { # setup_home DOSSIER PROPRIETAIRE
  local h="$1" u="$2"
  [ -d "$h" ] || return 0
  local hook='[ -f /opt/neondeck/config/bashrc-neondeck.sh ] && . /opt/neondeck/config/bashrc-neondeck.sh'
  touch "$h/.bashrc"
  grep -qF 'bashrc-neondeck.sh' "$h/.bashrc" || printf '\n# NeonDeck OS\n%s\n' "$hook" >> "$h/.bashrc"
  [ -e "$h/.tmux.conf" ] || echo 'source-file /opt/neondeck/config/tmux.conf' > "$h/.tmux.conf"
  [ -e "$h/.xinitrc" ]   || echo 'exec sh /opt/neondeck/config/xinitrc' > "$h/.xinitrc"
  mkdir -p "$h/.config/i3" "$h/notes" "$h/captures"
  [ -e "$h/.config/i3/config" ] || printf '# Tes réglages i3 perso vont sous cette ligne.\ninclude /opt/neondeck/config/i3/config\n' > "$h/.config/i3/config"
  if [ -n "$u" ]; then
    chown "$u:$u" "$h/.bashrc" "$h/.tmux.conf" "$h/.xinitrc"
    chown -R "$u:$u" "$h/.config" "$h/notes" "$h/captures"
  fi
}
setup_home /etc/skel ""
rmdir /etc/skel/notes /etc/skel/captures 2>/dev/null || true
U="$(nd_user)"
if [ -n "$U" ]; then
  say "Configuration du compte « $U »"
  setup_home "$(user_home "$U")" "$U"
  add_user_groups "$U" video input render i2c gpio spi dialout plugdev netdev audio
fi

# ---------- 8. Fin ----------
"$DEST/bin/deck-monitor" >/dev/null 2>&1 || true
cp "$DEST/VERSION" "$ND_STATE/installed"
rm -f "$ND_RUN/installing"
ok "NeonDeck OS $(cat "$DEST/VERSION") est installé. Espace libre : $(human_mb "$(disk_free_mb /)")"

if [ "$FIRSTBOOT" = 1 ]; then
  ok "Redémarrage automatique dans 1 minute…"
  shutdown -r +1 "NeonDeck OS installé : redémarrage" || true
else
  say "Redémarre pour tout appliquer :  sudo reboot"
fi
