"""Dort ana karakter icin duz (flat) avatar uretir."""
from PIL import Image, ImageDraw
import pathlib

OUT = pathlib.Path("avatars")
OUT.mkdir(exist_ok=True)
S = 512          # cizim cozunurlugu
FINAL = 256

def base(bg, ring):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([0, 0, S, S], fill=bg)
    d.ellipse([10, 10, S-10, S-10], outline=ring, width=12)
    return img, d

def face(d, skin, cx, cy, rw, rh):
    d.ellipse([cx-rw, cy-rh, cx+rw, cy+rh], fill=skin)

def eyes(d, col, cx, cy, dx=46, r=13):
    d.ellipse([cx-dx-r, cy-r, cx-dx+r, cy+r], fill=col)
    d.ellipse([cx+dx-r, cy-r, cx+dx+r, cy+r], fill=col)

def shoulders(d, col, cy):
    d.ellipse([S*0.14, cy, S*0.86, cy + S*0.55], fill=col)

DARK = (16, 22, 30)

def mert():
    """Vizyoner CEO: jolesiz geri taranmis sac, kibirli gulus."""
    img, d = base((44, 31, 18), (245, 185, 66))
    shoulders(d, (62, 44, 24), S*0.70)
    face(d, (232, 190, 150), S/2, S*0.46, 108, 120)
    # Geri taranmis sac
    d.chord([S/2-112, S*0.46-130, S/2+112, S*0.46+40], 180, 360,
            fill=(58, 40, 24))
    d.rectangle([S/2-112, S*0.30, S/2+112, S*0.36], fill=(58, 40, 24))
    eyes(d, DARK, S/2, S*0.44)
    # Kendinden emin gulus
    d.arc([S/2-48, S*0.50, S/2+48, S*0.60], 10, 170, fill=DARK, width=9)
    # Yaka
    d.polygon([(S/2-70, S*0.76), (S/2, S*0.90), (S/2+70, S*0.76)],
              fill=(245, 185, 66))
    return img

def zeynep():
    """Senior Architect: topuz sac, gozluk, ciddi ifade."""
    img, d = base((16, 44, 34), (63, 224, 143))
    shoulders(d, (24, 62, 48), S*0.70)
    # Topuz
    d.ellipse([S/2-44, S*0.16, S/2+44, S*0.26], fill=(42, 30, 22))
    face(d, (226, 184, 146), S/2, S*0.47, 106, 118)
    # Sac cercevesi
    d.chord([S/2-110, S*0.47-128, S/2+110, S*0.47+30], 180, 360,
            fill=(42, 30, 22))
    eyes(d, DARK, S/2, S*0.45, r=11)
    # Gozluk
    for sx in (-1, 1):
        d.ellipse([S/2 + sx*46 - 36, S*0.45-34, S/2 + sx*46 + 36, S*0.45+34],
                  outline=(63, 224, 143), width=9)
    d.line([S/2-10, S*0.45, S/2+10, S*0.45], fill=(63, 224, 143), width=8)
    # Duz agiz
    d.line([S/2-34, S*0.57, S/2+34, S*0.57], fill=DARK, width=9)
    d.polygon([(S/2-70, S*0.76), (S/2, S*0.88), (S/2+70, S*0.76)],
              fill=(63, 224, 143))
    return img

def can():
    """Stajyer: ters sapka, buyuk heyecanli gozler."""
    img, d = base((17, 35, 56), (86, 182, 194))
    shoulders(d, (26, 50, 76), S*0.70)
    face(d, (236, 196, 158), S/2, S*0.48, 104, 116)
    # Ters sapka
    d.chord([S/2-118, S*0.48-140, S/2+118, S*0.48+10], 180, 360,
            fill=(86, 182, 194))
    d.rectangle([S/2-118, S*0.315, S/2+118, S*0.355], fill=(70, 160, 172))
    # Arkaya bakan siperlik
    d.ellipse([S/2-60, S*0.27, S/2+60, S*0.33], fill=(70, 160, 172))
    eyes(d, DARK, S/2, S*0.47, r=17)
    # Parlama
    d.ellipse([S/2-52, S*0.455, S/2-42, S*0.468], fill=(255, 255, 255))
    d.ellipse([S/2+40, S*0.455, S/2+50, S*0.468], fill=(255, 255, 255))
    # Genis gulus
    d.arc([S/2-44, S*0.52, S/2+44, S*0.63], 15, 165, fill=DARK, width=9)
    d.polygon([(S/2-70, S*0.77), (S/2, S*0.89), (S/2+70, S*0.77)],
              fill=(86, 182, 194))
    return img

def elif_():
    """QA & DevOps: at kuyrugu, kulaklik, odaklanmis."""
    img, d = base((40, 20, 48), (198, 120, 221))
    shoulders(d, (58, 30, 68), S*0.70)
    # At kuyrugu
    d.ellipse([S/2+78, S*0.34, S/2+134, S*0.60], fill=(48, 26, 20))
    face(d, (230, 186, 148), S/2, S*0.47, 104, 116)
    d.chord([S/2-108, S*0.47-126, S/2+108, S*0.47+26], 180, 360,
            fill=(48, 26, 20))
    eyes(d, DARK, S/2, S*0.45, r=12)
    # Kulaklik
    for sx in (-1, 1):
        d.rounded_rectangle(
            [S/2 + sx*118 - 26, S*0.40, S/2 + sx*118 + 26, S*0.54],
            radius=22, fill=(198, 120, 221))
    d.arc([S/2-120, S*0.24, S/2+120, S*0.60], 180, 360,
          fill=(198, 120, 221), width=16)
    # Hafif gulumseme
    d.arc([S/2-32, S*0.53, S/2+32, S*0.60], 15, 165, fill=DARK, width=8)
    d.polygon([(S/2-70, S*0.76), (S/2, S*0.88), (S/2+70, S*0.76)],
              fill=(198, 120, 221))
    return img

for name, fn in [("mert", mert), ("zeynep", zeynep), ("can", can),
                 ("elif", elif_)]:
    img = fn().resize((FINAL, FINAL), Image.LANCZOS)
    img.save(OUT / f"{name}.png")
print("avatarlar uretildi")
