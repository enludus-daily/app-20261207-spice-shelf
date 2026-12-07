#!/usr/bin/env python3
"""かくし味のアイコン：クリームのタイルの壁・木の棚に 3 つの瓶・手前に湯気の立つ小鉢（1024×1024、透過なし）"""
import os
from PIL import Image, ImageDraw

S = 1024
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "App", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon.png")
img = Image.new("RGB", (S, S), (248, 239, 225))
d = ImageDraw.Draw(img)
# タイルの目地
for i in range(0, S, 128):
    d.line([(i, 0), (i, S)], fill=(230, 211, 182), width=6)
    d.line([(0, i), (S, i)], fill=(230, 211, 182), width=6)
ink = (58, 36, 20)
# 棚板
d.rectangle([60, 610, 964, 650], fill=(217, 168, 103))
d.rectangle([60, 650, 964, 700], fill=(178, 120, 64))
d.rectangle([60, 700, 964, 712], fill=(122, 74, 34))
# 瓶 3 つ（唐辛子の赤・ターメリックの黄・バジルの緑）
def jar(x, color, lid=(138, 90, 50)):
    d.rounded_rectangle([x, 300, x + 220, 612], radius=56, fill=(255, 255, 255), outline=ink, width=10)
    d.rounded_rectangle([x + 12, 370, x + 208, 600], radius=46, fill=color)
    d.rounded_rectangle([x + 22, 240, x + 198, 310], radius=16, fill=lid, outline=ink, width=10)
    d.rounded_rectangle([x + 30, 330, x + 46, 440], radius=8, fill=(255, 255, 255))
    d.rounded_rectangle([x + 20, 470, x + 200, 540], radius=10, fill=(255, 249, 239), outline=ink, width=6)
jar(110, (211, 48, 30))
jar(402, (227, 162, 26))
jar(694, (63, 138, 58))
# 手前の小鉢と湯気
d.chord([280, 700, 744, 980], 0, 180, fill=(196, 85, 43), outline=ink, width=10)
d.ellipse([280, 796, 744, 884], fill=(255, 249, 239), outline=ink, width=10)
d.ellipse([304, 808, 720, 872], fill=(232, 160, 74))
for k, x in enumerate((420, 512, 604)):
    pts = [(x + (18 if (j % 2) else -18), 790 - j * 28) for j in range(0, 8)]
    d.line(pts, fill=(255, 255, 255), width=22, joint="curve")
img.save(OUT)
print("書き出しました:", OUT)
