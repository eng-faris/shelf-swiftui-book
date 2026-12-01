#!/usr/bin/env python3
"""Draws the Shelf app icon (1024x1024, no transparency) with Pillow.
Usage: python3 scripts/make_icon.py   -> chapters/ch16/assets/icon-1024.png"""
from PIL import Image, ImageDraw
S = 1024
im = Image.new("RGB", (S, S))
d = ImageDraw.Draw(im)
for y in range(S):
    t = y / S
    d.line([(0, y), (S, y)], fill=(int(30 + 20 * t), int(80 + 40 * t), int(160 + 30 * t)))
d.rounded_rectangle([140, 700, 884, 740], radius=20, fill=(245, 245, 245))
books = [(190, 330, 90, (255, 200, 70)), (300, 260, 110, (240, 100, 90)), (430, 360, 85, (255, 255, 255)),
         (535, 300, 100, (120, 220, 170)), (655, 380, 80, (255, 160, 60)), (755, 310, 100, (210, 230, 255))]
for x, top, w, c in books:
    d.rounded_rectangle([x, top, x + w, 700], radius=14, fill=c)
    d.rectangle([x + 12, top + 40, x + w - 12, top + 52], fill=tuple(int(v * 0.7) for v in c))
im.save("chapters/ch16/assets/icon-1024.png")
