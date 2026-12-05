"""Fond d'écran de Noël de NeonDeck OS : nuit étoilée, collines enneigées, sapins avec guirlandes,
neige et « JOYEUX NOËL » en pixels néon. PNG écrit sans bibliothèque externe.

Utilisation :  python make-wallpaper-noel.py sortie.png [largeur] [hauteur] [--anime]
  --anime : socle du fond animé (sans flocons, ampoules éteintes) + sortie.json, qui donne à
            deck-fond-anime la position des ampoules, de l'étoile du grand sapin et du sol.
"""
import json
import math
import random
import struct
import sys
import zlib

ANIME = '--anime' in sys.argv
ARGS = [a for a in sys.argv[1:] if a != '--anime']
OUT = ARGS[0] if len(ARGS) > 0 else 'wallpaper-noel.png'
W = int(ARGS[1]) if len(ARGS) > 1 else 1280
H = int(ARGS[2]) if len(ARGS) > 2 else 720
px = bytearray(W * H * 3)
random.seed(12)
COULEURS = [(255, 43, 214), (0, 229, 255), (255, 211, 25), (255, 64, 64)]   # magenta, cyan, jaune, rouge
NUIT = (10, 12, 20)
ampoules = []          # pour le fond animé : [x, y, rayon, couleur, numéro du sapin, rang, nombre]
etoile_sapin = None


def put(x, y, c, a=1.0):
    if 0 <= x < W and 0 <= y < H:
        i = (y * W + x) * 3
        for k in range(3):
            px[i + k] = int(px[i + k] * (1 - a) + c[k] * a)


def mix(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def disque(cx, cy, r, c, a=1.0):
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                put(x, y, c, a)


def triangle(cx, haut, bas, demi_largeur, c, neige=0.0):
    """Étage de sapin : sommet (cx, haut), base de largeur 2*demi_largeur à la ligne bas."""
    for y in range(int(haut), int(bas) + 1):
        t = (y - haut) / max(1, bas - haut)
        w = demi_largeur * t
        for x in range(int(cx - w), int(cx + w) + 1):
            couleur = (235, 245, 255) if t < neige else mix(c, (4, 30, 22), abs(x - cx) / max(1, w) * 0.6)
            put(x, y, couleur)


# Ciel nuit, du bleu nuit au violet
for y in range(H):
    c = mix((4, 4, 16), (42, 22, 80), y / (H * 0.75))
    for x in range(W):
        put(x, y, c)
for _ in range(W * H // 1800):                         # étoiles
    put(random.randrange(W), random.randrange(int(H * 0.6)), (255, 255, 255), random.uniform(0.3, 1))
disque(W * 0.84, H * 0.16, H * 0.07, (250, 246, 220))  # lune
disque(W * 0.84 + H * 0.025, H * 0.16 - H * 0.01, H * 0.06, (12, 10, 34))

# Collines enneigées
def sol(x, phase, haut, ampl):
    return H * haut + math.sin(x / W * 6.3 + phase) * H * ampl + math.sin(x / W * 17 + phase) * H * ampl * 0.3

for couche, (haut, ampl, c1, c2) in enumerate([(0.66, 0.03, (150, 165, 215), (110, 120, 180)),
                                              (0.76, 0.025, (225, 235, 255), (170, 185, 230))]):
    for x in range(W):
        y0 = int(sol(x, couche * 2.1, haut, ampl))
        for y in range(y0, H):
            put(x, y, mix(c1, c2, (y - y0) / (H * 0.35)))

# Sapins (le plus grand au centre, avec étoile) : tous ont une guirlande en spirale
sapins = [(0.08, 0.80, 0.16), (0.19, 0.74, 0.11), (0.30, 0.81, 0.14), (0.70, 0.80, 0.15),
          (0.80, 0.73, 0.10), (0.92, 0.82, 0.17), (0.50, 0.86, 0.38)]
for num, (fx, fy, fh) in enumerate(sapins):
    cx, base, h = W * fx, H * fy, H * fh
    for y in range(int(base), int(base + h * 0.08)):    # tronc
        for x in range(int(cx - h * 0.04), int(cx + h * 0.04)):
            put(x, y, (80, 45, 25))
    for i, (t0, t1, l) in enumerate([(0.0, 0.42, 0.20), (0.22, 0.70, 0.30), (0.45, 1.0, 0.40)]):
        triangle(cx, base - h + h * t0, base - h + h * t1, h * l, (18, 110, 60), neige=0.28)
    grand = fh > 0.3
    n, tours, rayon = (46, 22, 3.2 * H / 720) if grand else (max(10, round(46 * fh / 0.38 * 1.3)), 15, 2.3 * H / 720)
    for k in range(n):                                  # guirlande : allumée, ou éteinte pour le socle animé
        t = k / (n - 1)
        y = base - h * 0.85 + t * h * 0.8
        x = cx + math.sin(t * tours) * h * 0.34 * t
        c = COULEURS[k % len(COULEURS)]
        disque(x, y, rayon, mix(c, NUIT, 0.72) if ANIME else c)
        ampoules.append([round(x, 1), round(y, 1), round(rayon, 2), list(c), num, k, n])
    if grand:                                           # étoile en haut du grand sapin
        etoile_y = base - h - 6
        etoile_sapin = [round(cx, 1), round(etoile_y, 1)]
        for a in range(5):
            ang = -math.pi / 2 + a * 2 * math.pi / 5
            for r in range(0, 16):
                disque(cx + math.cos(ang) * r, etoile_y + math.sin(ang) * r, 2.6, (255, 220, 60))
        disque(cx, etoile_y, 6, (255, 240, 150))

# « JOYEUX NOËL » en pixels néon
police = {
    'J': ["00111", "00010", "00010", "00010", "10010", "10010", "01100"],
    'O': ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    'Y': ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
    'E': ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    'U': ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    'X': ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
    'N': ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    'L': ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    'Ë': ["01010", "00000", "11111", "10000", "11110", "10000", "11111"],
    ' ': ["00000"] * 7,
}
texte, p = "JOYEUX NOËL", max(4, W // 160)
x0, y0 = (W - (len(texte) * 6 - 1) * p) // 2, int(H * 0.09)
for halo, coul, a in [(p * 0.9, (255, 43, 214), 0.25), (0, (255, 120, 230), 1.0)]:
    for i, ch in enumerate(texte):
        for r, ligne in enumerate(police[ch]):
            for c, bit in enumerate(ligne):
                if bit == "1":
                    bx, by = x0 + (i * 6 + c) * p, y0 + r * p
                    for y in range(int(by - halo), int(by + p + halo)):
                        for x in range(int(bx - halo), int(bx + p + halo)):
                            put(x, y, coul, a)

# Neige qui tombe (dans le socle animé, ce sont les vrais flocons qui tombent)
if not ANIME:
    for _ in range(W * H // 900):
        disque(random.uniform(0, W), random.uniform(0, H), random.choice([0.8, 1.2, 1.6, 2.2]), (255, 255, 255), random.uniform(0.5, 0.95))
else:
    geo = {
        'taille': [W, H],
        'ampoules': ampoules,
        'etoile_sapin': etoile_sapin,
        'sol': [round(sol(x, 0, 0.66, 0.03), 1) for x in range(0, W + 8, 8)],   # haut des collines, tous les 8 px
        'sol_pas': 8,
    }
    with open(OUT.rsplit('.', 1)[0] + '.json', 'w', encoding='utf-8', newline='\n') as f:
        json.dump(geo, f, separators=(',', ':'))
        f.write('\n')

lignes = b''.join(b'\x00' + bytes(px[y * W * 3:(y + 1) * W * 3]) for y in range(H))


def bloc(kind, data):
    return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data) & 0xffffffff)


png = b'\x89PNG\r\n\x1a\n' + bloc(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0)) + \
      bloc(b'IDAT', zlib.compress(lignes, 9)) + bloc(b'IEND', b'')
open(OUT, 'wb').write(png)
print(f'{OUT} : {W}x{H}, {len(png) // 1024} Ko')
