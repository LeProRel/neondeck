"""Aperçu du fond de Noël animé sur un PC (sans Raspberry Pi) : fabrique un GIF animé.

Il fait tourner exactement la même scène que neondeck/bin/deck-fond-anime, et imite ce que fait le
serveur X : effacer les morceaux de l'image précédente (en recopiant le fond), puis dessiner.

Utilisation :  python apercu-fond-anime.py sortie.gif [largeur hauteur] [secondes] [images_par_seconde] [largeur_gif]
  largeur hauteur : l'écran imité (1920 1080 par défaut, comme un téléviseur) ;
  largeur_gif     : le GIF est réduit à cette largeur (960 par défaut) pour rester léger.
Il faut Pillow (pip install pillow), seulement pour cet aperçu : le Pi n'en a pas besoin.
Pour l'aperçu, les programmes de guirlande durent 5 s (15 s sur le Pi) et les étoiles filantes
passent plus souvent.
"""
import importlib.machinery
import importlib.util
import json
import os
import random
import sys
import time

from PIL import Image, ImageDraw

ICI = os.path.dirname(os.path.abspath(__file__))
ND = os.path.join(ICI, '..', 'neondeck')
chargeur = importlib.machinery.SourceFileLoader('fond_anime', os.path.join(ND, 'bin', 'deck-fond-anime'))
spec = importlib.util.spec_from_loader('fond_anime', chargeur)
fa = importlib.util.module_from_spec(spec)
chargeur.exec_module(fa)

sortie = sys.argv[1] if len(sys.argv) > 1 else 'apercu-fond-anime.gif'
W = int(sys.argv[2]) if len(sys.argv) > 3 else 1920
H = int(sys.argv[3]) if len(sys.argv) > 3 else 1080
SECONDES = float(sys.argv[4]) if len(sys.argv) > 4 else 16
IPS = int(sys.argv[5]) if len(sys.argv) > 5 else 12
LARGEUR_GIF = int(sys.argv[6]) if len(sys.argv) > 6 else 960
TAILLE_GIF = (LARGEUR_GIF, round(H * LARGEUR_GIF / W))

with open(os.path.join(ND, 'config', 'wallpaper-noel-anime.json'), encoding='utf-8') as f:
    geo = json.load(f)
img = Image.open(os.path.join(ND, 'config', 'wallpaper-noel-anime.png')).convert('RGB')
iw, ih = img.size
s = max(W / iw, H / ih)                                  # comme « feh --bg-fill » : remplir puis centrer
grand = img.resize((round(iw * s), round(ih * s)), Image.LANCZOS)
ox, oy = (grand.width - W) // 2, (grand.height - H) // 2
fond = grand.crop((ox, oy, ox + W, oy + H))


class Apercu:
    def __init__(self):
        self.image = fond.copy()
        self.d = ImageDraw.Draw(self.image)

    def executer(self, effacer, ops):
        for x, y, w, h in effacer:
            x0, y0, x1, y1 = max(0, x), max(0, y), min(W, x + w), min(H, y + h)
            if x1 > x0 and y1 > y0:
                self.image.paste(fond.crop((x0, y0, x1, y1)), (x0, y0))
        for op in ops:
            if op[0] == 'segs':
                for x1, y1, x2, y2 in op[3]:
                    self.d.line([(x1, y1), (x2, y2)], fill=op[1], width=op[2])
            elif op[0] == 'arcs':
                for x, y, w, h in op[2]:
                    self.d.ellipse([x, y, x + w - 1, y + h - 1], fill=op[1])
            else:
                for x, y, w, h in op[2]:
                    self.d.rectangle([x, y, x + w - 1, y + h - 1], fill=op[1])


scene = fa.Scene(geo, W, H, hasard=random.Random(7), duree_programme=5.0,
                 premiere_filante=1.5, intervalle_filante=(3.0, 5.0))
ecran = Apercu()
images, calcul = [], 0.0
n = int(SECONDES * IPS)
for i in range(n):
    t0 = time.perf_counter()
    effacer, ops = scene.image(i / IPS, 1 / IPS)
    calcul += time.perf_counter() - t0
    ecran.executer(effacer, ops)
    images.append(ecran.image.resize(TAILLE_GIF, Image.LANCZOS) if TAILLE_GIF != (W, H) else ecran.image.copy())
images[0].save(sortie, save_all=True, append_images=images[1:], duration=round(1000 / IPS), loop=0)
print(f'{sortie} : écran {W}x{H} réduit à {TAILLE_GIF[0]}x{TAILLE_GIF[1]}, {n} images, '
      f'{os.path.getsize(sortie) // 1024} Ko')
print(f'calcul de la scène : {calcul / n * 1000:.2f} ms par image sur ce PC '
      f'({len(scene.flocons)} flocons, {len(scene.ampoules)} ampoules)')
