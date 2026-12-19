#!/usr/bin/env python3
"""Flit's icon: a bird flitting past the globe. Drawn with
app_icons.py, as every app's of Sente's is: python3 scripts/icon.py <its folder>
writes package/Icon.rdef, and package/pictures/icon.hvif, which the store and
the website show."""
import os
import sys

sys.path.insert(0, os.path.expanduser(sys.argv[1]))
from app_icons import INK, SHADOW, Icon, curve, ellipse, linear, rdef  # noqa: E402

i = Icon()
i.fill(ellipse(39, 35, 23), SHADOW)
i.fill(ellipse(32, 35, 24), INK)
i.fill(ellipse(32, 35, 22), linear((18, 18), (46, 54), "#b8e4ff", "#4a9bd8", "#1c4f86"))
land = linear((14, 20), (46, 54), "#c8e89a", "#6fa34c", "#3f6b28")
i.fill(curve("M 14 24 C 18 18 25 14 31 14 C 33 18 28 20 28 24 C 27 29 21 28 20 33 C 18 36 13 34 11 31 Z"), land)
i.fill(curve("M 20 39 C 25 36 32 38 34 42 C 35 47 30 50 29 56 C 24 55 22 51 22 47 C 19 45 18 42 20 39 Z"), land)
i.fill(curve("M 44 44 C 48 41 52 42 53 41 C 52 47 49 51 45 53 C 42 50 42 47 44 44 Z"), land)
body = curve("M 60 15 L 53 12 C 50 8 44 8 41 12 C 37 18 31 21 22 21 L 27 25 L 22 29"
             " C 34 33 48 31 52 20 C 53 18 54 17 60 15 Z")
wing = curve("M 44 20 C 40 12 34 5 24 3 C 25 13 30 22 39 26 C 43 26 45 23 44 20 Z")
for path in (body, wing):
    i.outline(path)
i.fill(body, linear((38, 10), (44, 30), "#fff3a8", "#ffc62e", "#d9860c"))
i.fill(wing, linear((26, 5), (42, 25), "#ff9c5a", "#e8541c", "#9c2a08"))
i.fill(ellipse(48, 13.5, 1.5), INK)
data = i.data()
with open(os.path.join(os.path.dirname(__file__), "..", "package", "Icon.rdef"), "w") as f:
    f.write(rdef("flit", data).replace("scripts/app_icons.py", "scripts/icon.py"))
with open(os.path.join(os.path.dirname(__file__), "..", "package", "pictures", "icon.hvif"), "wb") as f:
    f.write(data)
print(len(data), "bytes")
