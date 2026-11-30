# NeonDeck OS - prépare la carte microSD APRÈS l'avoir flashée avec Raspberry Pi Imager.
# Copie le dossier « neondeck » sur la partition de démarrage et programme l'installation
# automatique au premier démarrage (cloud-init). Ne formate rien, n'efface rien.
param(
    [string]$BootPath   # optionnel : chemin de la partition de démarrage (ex. "F:\")
)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $here 'neondeck'
$installCmd = '  - [ bash, /boot/firmware/neondeck/install.sh, --firstboot ]'

function Write-Neon($text, $color = 'Magenta') { Write-Host $text -ForegroundColor $color }

Write-Neon ''
Write-Neon '  N E O N D E C K   //   préparation de la carte microSD'
Write-Neon '  ------------------------------------------------------' 'DarkMagenta'

# --- 0. Espace disque du PC (on surveille) ---
foreach ($d in Get-PSDrive -PSProvider FileSystem) {
    if ($null -eq $d.Free -or ($d.Used + $d.Free) -eq 0) { continue }
    $free = [math]::Round($d.Free / 1GB, 1)
    $color = 'DarkCyan'
    if ($free -lt 5) { $color = 'Yellow' }
    Write-Host ("  Disque {0}: {1} Go libres" -f $d.Name, $free) -ForegroundColor $color
}
Write-Host ''

if (-not (Test-Path (Join-Path $src 'install.sh'))) {
    Write-Neon "  [x] Dossier 'neondeck' introuvable à côté de ce script ($src)." 'Red'
    exit 1
}

# --- 1. Trouver la partition de démarrage du Raspberry Pi ---
if (-not $BootPath) {
    $found = @()
    foreach ($v in Get-Volume | Where-Object { $_.DriveLetter }) {
        $root = "$($v.DriveLetter):\"
        if ((Test-Path (Join-Path $root 'config.txt')) -and (Test-Path (Join-Path $root 'cmdline.txt'))) {
            $found += $root
        }
    }
    if ($found.Count -eq 0) {
        Write-Neon '  [x] Aucune carte Raspberry Pi trouvée.' 'Red'
        Write-Host '      1. Flashe d''abord la carte avec Raspberry Pi Imager (voir LISEZ-MOI.md).'
        Write-Host '      2. Retire puis remets la carte dans le PC.'
        Write-Host '      3. Relance ce script.'
        exit 1
    }
    if ($found.Count -gt 1) {
        Write-Host "  Plusieurs cartes trouvées : $($found -join ', ')"
        $BootPath = Read-Host '  Tape la lettre à utiliser (ex. F:\)'
    } else {
        $BootPath = $found[0]
    }
}
if (-not (Test-Path (Join-Path $BootPath 'cmdline.txt'))) {
    Write-Neon "  [x] $BootPath ne ressemble pas à une carte Raspberry Pi (pas de cmdline.txt)." 'Red'
    exit 1
}
Write-Neon "  [+] Carte Raspberry Pi trouvée : $BootPath" 'Green'

# --- 2. Vérifier la place sur la partition de démarrage ---
$needBytes = (Get-ChildItem $src -Recurse -File | Measure-Object Length -Sum).Sum
$letter = $BootPath.Substring(0, 1)
$vol = Get-Volume -DriveLetter $letter -ErrorAction SilentlyContinue
if ($vol -and $vol.SizeRemaining -lt ($needBytes * 2 + 5MB)) {
    Write-Neon ("  [x] Pas assez de place sur {0} ({1} Mo libres)." -f $BootPath, [math]::Round($vol.SizeRemaining / 1MB)) 'Red'
    exit 1
}

# --- 3. Copier NeonDeck ---
$dest = Join-Path $BootPath 'neondeck'
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Copy-Item $src $dest -Recurse
Write-Neon ("  [+] NeonDeck copié sur la carte ({0} Ko)." -f [math]::Round($needBytes / 1KB)) 'Green'

# --- 4. Programmer l'installation au premier démarrage (cloud-init user-data) ---
$ud = Join-Path $BootPath 'user-data'
$auto = $false
if (-not (Test-Path $ud)) {
    Write-Neon '  [!] Pas de fichier user-data : la personnalisation d''Imager n''a pas été utilisée.' 'Yellow'
} else {
    $lines = [System.Collections.Generic.List[string]]([System.IO.File]::ReadAllLines($ud))
    $text = $lines -join "`n"
    if ($text -match 'neondeck/install\.sh') {
        Write-Neon '  [+] Installation automatique déjà programmée.' 'Green'
        $auto = $true
        $already = $true
    } elseif ($lines.Count -eq 0 -or $lines[0].Trim() -ne '#cloud-config') {
        Write-Neon '  [!] user-data a un format inattendu : je n''y touche pas.' 'Yellow'
    } else {
        $bak = "$ud.avant-neondeck"
        if (-not (Test-Path $bak)) { Copy-Item $ud $bak }
        $idx = -1
        for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^runcmd:\s*$') { $idx = $i; break } }
        $inline = ($lines | Where-Object { $_ -match '^runcmd:\s*\S' }).Count -gt 0
        if ($inline) {
            Write-Neon '  [!] runcmd a une forme que je ne sais pas modifier sans risque : je n''y touche pas.' 'Yellow'
        } else {
            if ($idx -ge 0) {
                # Ajouter notre commande À LA FIN de la liste runcmd existante (après celles d'Imager)
                $indent = '  '
                $end = $idx
                for ($j = $idx + 1; $j -lt $lines.Count; $j++) {
                    $l = $lines[$j]
                    if ($l.Trim() -eq '' -or $l.TrimStart().StartsWith('#')) { continue }
                    if ($l -match '^(\s*)-\s') { if ($end -eq $idx) { $indent = $Matches[1] }; $end = $j; continue }
                    if ($l -match '^\s+\S') { $end = $j; continue }   # suite d'un élément
                    break
                }
                $lines.Insert($end + 1, ($installCmd -replace '^  ', $indent))
            } else {
                $lines.Add('')
                $lines.Add('# NeonDeck OS : installation automatique au premier demarrage')
                $lines.Add('runcmd:')
                $lines.Add($installCmd)
            }
            $utf8 = New-Object System.Text.UTF8Encoding($false)   # sans BOM, sinon cloud-init l'ignore
            [System.IO.File]::WriteAllText($ud, (($lines -join "`n") + "`n"), $utf8)
            Write-Neon '  [+] Installation automatique programmée au premier démarrage.' 'Green'
            $auto = $true
        }
    }
}

Write-Host ''
if ($already) {
    Write-Neon '  MISE À JOUR PRÊTE !' 'Cyan'
    Write-Host '  Si NeonDeck est déjà installé sur le Pi :'
    Write-Host '  1. Éjecte la carte proprement et remets-la dans le Pi.'
    Write-Host '  2. Démarre, connecte-toi, puis tape :  deck update   et ensuite :  sudo reboot'
    Write-Host '  (Sinon, c''est le premier démarrage : attends 15 à 40 min, le Pi s''installe tout seul.)'
} elseif ($auto) {
    Write-Neon '  C''EST PRÊT !' 'Cyan'
    Write-Host '  1. Éjecte la carte proprement (clic droit sur le lecteur > Éjecter).'
    Write-Host '  2. Mets-la dans le Raspberry Pi 3, branche l''écran, le clavier, puis l''alimentation.'
    Write-Host '  3. Attends 15 à 40 min : le Pi installe NeonDeck tout seul puis redémarre.'
    Write-Host '  4. Connecte-toi avec ton nom d''utilisateur et tape :  deck'
} else {
    Write-Neon '  INSTALLATION MANUELLE (une seule commande) :' 'Yellow'
    Write-Host '  Démarre le Pi, connecte-toi, puis tape :'
    Write-Host '      sudo bash /boot/firmware/neondeck/install.sh' -ForegroundColor Cyan
}
Write-Host ''
