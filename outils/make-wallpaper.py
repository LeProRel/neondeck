"""Génère le fond d'écran néon de NeonDeck OS (PNG, sans bibliothèque externe).

Utilisation :  python make-wallpaper.py [sortie.png] [largeur] [hauteur]
"""
import math
import random
import struct
import sys
import zlib

OUT = sys.argv[1] if len(sys.argv) > 1 else 'wallpaper.png'
W = int(sys.argv[2]) if len(sys.argv) > 2 else 1280
H = int(sys.argv[3]) if len(sys.argv) > 3 else 720
HORIZON = int(H * 0.58)

SKY_TOP = (6, 4, 18)
SKY_MID = (34, 8, 64)
SKY_LOW = (120, 20, 110)
GROUND = (8, 4, 20)
MAG = (255, 43, 214)
CYAN = (0, 229, 255)
SUN_TOP = (255, 211, 25)
SUN_BOT = (255, 43, 214)


def mix(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def add(a, b, k):
    return tuple(min(255, int(a[i] + b[i] * k)) for i in range(3))


random.seed(7)
stars = {(random.randrange(W), random.randrange(int(HORIZON * 0.75))): random.uniform(0.3, 1.0)
         for _ in range(W * H // 2500)}

sun_cx, sun_cy, sun_r = W / 2, HORIZON - H * 0.02, H * 0.22

# Montagnes : silhouette par colonne
random.seed(3)
peaks = [(random.uniform(0, W), random.uniform(H * 0.04, H * 0.13), random.uniform(W * 0.05, W * 0.12))
         for _ in range(9)]
mountain = []
for x in range(W):
    h = 0.0
    damp = min(1.0, max(0.3, (abs(x - W / 2) - sun_r * 0.5) / (sun_r * 0.7)))  # plus bas devant le soleil
    for px, ph, pw in peaks:
        h = max(h, ph * damp * max(0.0, 1 - abs(x - px) / pw))
    mountain.append(HORIZON - h)

GH = H - HORIZON
# lignes horizontales du sol : y = horizon + GH / z  (perspective)
hlines = {}
z = 1.0
while z < 45:
    yk = HORIZON + int(GH / z)
    thick = 2 if yk - HORIZON > GH * 0.35 else 1
    for t in range(thick):
        hlines[yk - t] = True
    z += 0.55 * z ** 0.5
SPACING = W / 13  # écart des lignes verticales en bas de l'image
SUN_STRIPE_TOP = sun_cy - sun_r * 0.4

rows = []
for y in range(H):
    row = bytearray([0])  # filtre PNG : aucun
    for x in range(W):
        if y < HORIZON:
            t = y / HORIZON
            c = mix(SKY_TOP, SKY_MID, t * 1.6) if t < 0.6 else mix(SKY_MID, SKY_LOW, (t - 0.6) / 0.4)
            s = stars.get((x, y))
            if s:
                c = mix(c, (255, 255, 255), s)
            # soleil à bandes
            d = math.hypot(x - sun_cx, y - sun_cy)
            if d < sun_r:
                v = (y - (sun_cy - sun_r)) / (sun_r * 1.1)
                band = True
                if y > SUN_STRIPE_TOP:
                    rel = (y - SUN_STRIPE_TOP) / (HORIZON - SUN_STRIPE_TOP)
                    band = ((HORIZON - y) % 18) >= 2 + rel * 9
                if band:
                    c = mix(SUN_TOP, SUN_BOT, v)
            elif d < sun_r * 1.5:
                c = add(c, MAG, 0.35 * (1 - (d - sun_r) / (sun_r * 0.5)) ** 2)
            # montagnes devant le soleil
            if y >= mountain[x]:
                edge = y - mountain[x]
                c = mix((20, 6, 40), (10, 4, 26), edge / (H * 0.1))
                if edge < 1.5:
                    c = CYAN
        else:
            dy = y - HORIZON
            c = GROUND
            c = add(c, MAG, 0.25 * math.exp(-dy / (H * 0.04)))  # lueur à l'horizon
            # lignes verticales qui convergent vers le centre (épaisseur ~1 px à l'écran)
            px_per_unit = SPACING * (dy + 1) / GH
            u = (x - W / 2) / px_per_unit
            dist_px = abs(u - round(u)) * px_per_unit
            line = (y in hlines and dy > GH * 0.04) or (dist_px < 0.8 and px_per_unit > 5)
            if line:
                fade = min(1.0, dy / (GH * 0.15))  # s'efface vers l'horizon (évite le moiré)
                c = mix(c, mix(MAG, CYAN, dy / GH), 0.25 + 0.75 * fade)
            if dy == 0:
                c = (255, 120, 240)
        row += bytes(c)
    rows.append(bytes(row))


def chunk(kind, data):
    return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data) & 0xffffffff)


png = b'\x89PNG\r\n\x1a\n'
png += chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0))
png += chunk(b'IDAT', zlib.compress(b''.join(rows), 9))
png += chunk(b'IEND', b'')
with open(OUT, 'wb') as f:
    f.write(png)
print(f'{OUT} : {W}x{H}, {len(png) // 1024} Ko')
