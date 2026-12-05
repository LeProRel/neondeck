# NeonDeck OS - fonctions communes (sourcé par install.sh, deck et deck-monitor)
# shellcheck shell=bash

ND_DIR="${ND_DIR:-/opt/neondeck}"
ND_STATE=/var/lib/neondeck
ND_CONF=/etc/neondeck.conf
ND_RUN=/run/neondeck
BOOT_DIR=/boot/firmware
[ -d "$BOOT_DIR" ] || BOOT_DIR=/boot

if [ -t 1 ]; then
  C_MAG=$'\e[95m'; C_CYA=$'\e[96m'; C_GRN=$'\e[92m'; C_YEL=$'\e[93m'
  C_RED=$'\e[91m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_MAG=; C_CYA=; C_GRN=; C_YEL=; C_RED=; C_DIM=; C_B=; C_0=
fi

say()  { printf '%s[»]%s %s\n' "$C_MAG" "$C_0" "$*"; }
ok()   { printf '%s[+]%s %s\n' "$C_GRN" "$C_0" "$*"; }
warn() { printf '%s[!]%s %s\n' "$C_YEL" "$C_0" "$*" >&2; }
die()  { printf '%s[x]%s %s\n' "$C_RED" "$C_0" "$*" >&2; exit 1; }

ask_yes() { # ask_yes "Question" -> 0 si oui (Entrée = oui)
  local a
  read -r -p "$1 [O/n] " a </dev/tty || return 1
  [[ -z "$a" || "$a" =~ ^[oOyY] ]]
}

# ---------- réglages /etc/neondeck.conf ----------
conf_get() { # conf_get CLE [defaut]
  local v
  v="$(sed -n "s/^$1=//p" "$ND_CONF" 2>/dev/null | tail -n1)"
  v="${v%\"}"; v="${v#\"}"
  printf '%s' "${v:-${2-}}"
}
conf_set() { # conf_set CLE VALEUR
  touch "$ND_CONF"
  if grep -q "^$1=" "$ND_CONF"; then
    sed -i "s|^$1=.*|$1=$2|" "$ND_CONF"
  else
    echo "$1=$2" >> "$ND_CONF"
  fi
}

# ---------- utilisateur principal ----------
nd_user() {
  local u="${SUDO_USER:-$(id -un)}"
  if [ -z "$u" ] || [ "$u" = root ]; then
    u="$(getent passwd 1000 | cut -d: -f1)"
  fi
  printf '%s' "$u"
}
user_home() { getent passwd "$1" | cut -d: -f6; }
add_user_groups() { # add_user_groups user groupe...
  local u="$1" g; shift
  for g in "$@"; do
    getent group "$g" >/dev/null && usermod -aG "$g" "$u"
  done
}

# ---------- espace disque ----------
disk_free_mb()  { df -Pm "${1:-/}" | awk 'NR==2{print $4}'; }
disk_total_mb() { df -Pm "${1:-/}" | awk 'NR==2{print $2}'; }
disk_used_pct() { df -P "${1:-/}" | awk 'NR==2{gsub("%","",$5); print $5}'; }
human_mb() { awk -v m="${1:-0}" 'BEGIN{ if (m>=1024) printf "%.1f Go", m/1024; else printf "%d Mo", m }'; }
bar() { # bar POURCENT LARGEUR
  local p="${1:-0}" w="${2:-20}" n i s=""
  n=$(( p * w / 100 ))
  for ((i=0; i<w; i++)); do if (( i < n )); then s+="#"; else s+="-"; fi; done
  printf '[%s]' "$s"
}

# ---------- paquets ----------
APT_OPTS=(-o DPkg::Lock::Timeout=600 -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

pkg_available() { apt-cache show "$1" >/dev/null 2>&1; }
pkg_installed() { dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"; }

resolve_alts() { # "a|b|c" -> premier paquet disponible
  local IFS='|' p
  for p in $1; do
    pkg_available "$p" && { echo "$p"; return 0; }
  done
  return 1
}

apt_lists_fresh() { # vrai si la liste des paquets a moins de 24 h
  [ -n "$(find /var/lib/apt/lists -maxdepth 1 -name '*Packages*' -mmin -1440 2>/dev/null | head -n1)" ]
}
apt_update() {
  local i
  for i in 1 2 3 4 5; do
    apt-get "${APT_OPTS[@]}" update && return 0
    warn "Pas de réponse des serveurs de paquets (essai $i/5), nouvel essai dans 20 s…"
    sleep 20
  done
  return 1
}
apt_update_if_old() { apt_lists_fresh || apt_update; }

apt_estimate() { # apt_estimate paquets... -> "Mo_installés Mo_téléchargés"
  LC_ALL=C apt-get "${APT_OPTS[@]}" install --assume-no --no-install-recommends "$@" 2>/dev/null | awk '
    function mb(v, u) { gsub(",", "", v); sub("/.*", "", u)
      if (u == "kB") return v / 1024; if (u == "MB") return v; if (u == "GB") return v * 1024
      if (u == "B") return v / 1048576; return 0 }
    /^Need to get/          { dl = mb($4, $5) }
    /^After this operation/ { if ($0 ~ /used/) inst = mb($4, $5) }
    END { printf "%d %d\n", inst + 0.5, dl + 0.5 }'
}

apt_install() { # installe sans les paquets "recommandés" (économise la carte SD)
  local rc
  DEBIAN_FRONTEND=noninteractive apt-get "${APT_OPTS[@]}" install -y --no-install-recommends "$@"
  rc=$?
  apt-get clean
  return $rc
}

apt_install_available() { # n'installe que les paquets qui existent (ignore les autres)
  local ok_pkgs=() miss=() line p
  for line in "$@"; do
    if p="$(resolve_alts "$line")"; then ok_pkgs+=("$p"); else miss+=("$line"); fi
  done
  [ ${#miss[@]} -gt 0 ] && warn "Paquets introuvables, ignorés : ${miss[*]}"
  [ ${#ok_pkgs[@]} -eq 0 ] && return 0
  apt_install "${ok_pkgs[@]}"
}

# ---------- bureau : accélération graphique du serveur X ----------
# Sur les Pi 0 à 3 (puce graphique VC4), l'accélération « glamor » du serveur X dessine mal le texte :
# la barre du bureau gardait la place des infos mais sans aucune lettre. Raspberry Pi OS la coupe lui
# aussi sur ces modèles. « msdri3 » = sans glamor, mais en gardant la 3D pour les jeux (sur un serveur X
# qui ne connaît pas ce mode, glamor est simplement coupé). Pas sur Pi 4/5, ni avec un petit écran SPI
# (qui a son propre réglage dans 99-neondeck-spi.conf).
XORG_NOGLAMOR="${XORG_NOGLAMOR:-/etc/X11/xorg.conf.d/20-neondeck-noglamor.conf}"
xorg_accel_apply() {
  local model
  model="${ND_MODEL:-$(tr -d '\0' < /proc/device-tree/model 2>/dev/null)}"
  case "$model" in
    "Raspberry Pi 4"*|"Raspberry Pi 5"*|*"Pi 400"*|*"Pi 500"*|*"Compute Module 4"*|*"Compute Module 5"*|"")
      rm -f "$XORG_NOGLAMOR"; return 0 ;;
  esac
  case "$(conf_get SCREEN hdmi)" in spi*) rm -f "$XORG_NOGLAMOR"; return 0 ;; esac
  # Raspberry Pi OS (version bureau) pose déjà le même réglage : inutile de le doubler
  [ -e /usr/share/X11/xorg.conf.d/20-noglamor.conf ] && { rm -f "$XORG_NOGLAMOR"; return 0; }
  mkdir -p "$(dirname "$XORG_NOGLAMOR")"
  cat > "$XORG_NOGLAMOR" <<'EOF'
# NeonDeck OS : pas d'accélération glamor sur Pi 0 à 3 (texte mal dessiné). Géré par NeonDeck.
Section "Device"
  Identifier "NeonDeck kms"
  Driver "modesetting"
  Option "AccelMethod" "msdri3"
  Option "UseGammaLUT" "off"
EndSection
EOF
}

# ---------- menus whiptail (deck, deck-apps) ----------
export NEWT_COLORS='
root=white,black
border=magenta,black
window=white,black
shadow=black,black
title=brightcyan,black
button=black,magenta
actbutton=black,cyan
compactbutton=white,black
checkbox=cyan,black
actcheckbox=black,cyan
entry=white,black
label=cyan,black
listbox=white,black
actlistbox=black,cyan
sellistbox=black,magenta
actsellistbox=black,cyan
textbox=white,black
acttextbox=black,cyan
helpline=black,magenta
roottext=brightmagenta,black
emptyscale=black,black
fullscale=magenta,black
'

wt_size() { # dimensions adaptées aux petits écrans -> WT_H, WT_W, WT_L
  local r c; read -r r c < <(stty size 2>/dev/null || echo "24 80")
  WT_H=$(( r > 22 ? 20 : r - 2 )); WT_W=$(( c > 66 ? 64 : c - 2 )); WT_L=$(( WT_H - 8 ))
}

# ---------- saison ----------
# « noel » du 1er décembre au 1er janvier inclus, sinon « normal ».
# Forçable dans /etc/neondeck.conf : THEME=auto (défaut), THEME=noel ou THEME=normal.
nd_saison() {
  local t md
  t="$(conf_get THEME auto)"
  case "$t" in noel|normal) echo "$t"; return ;; esac
  md="${NEONDECK_DATE:-$(date +%m%d)}"
  if [[ "$md" == 12* || "$md" == 0101 ]]; then echo noel; else echo normal; fi
}
