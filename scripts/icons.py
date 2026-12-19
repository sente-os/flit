#!/usr/bin/env python3
"""Writes data/icons: icons.py HAIKU, Haiku's source. Stop and the stars are
Haiku's own, from WebPositive and HaikuDepot. Haiku has no icon to reload, so
that one is drawn here, with the outline and the green of its back and forward
arrows."""

import math
import re
import sys
from pathlib import Path

haiku, out = Path(sys.argv[1]), Path(__file__).parent.parent / "data/icons"


def resource(file, name):
    text = (haiku / "src/apps" / file).read_text()
    body = re.search(rf'"{name}"\) #\'VICN\' array {{(.*?)}}', text, re.S).group(1)
    return bytes.fromhex("".join(re.findall(r'\$"([0-9A-Fa-f]*)"', body)))


def reload(forward):
    """The forward arrow's icon, with its one path another: styles, a count of
    paths, then the path's flags, its count of points, and the points."""
    start = forward.index(bytes.fromhex("010a07"))
    styles, shapes = forward[:start], forward[start + 3 + 14:]
    middle, outer, inner = 22, 18, 10.5
    turn = lambda radius, degrees: (middle + radius * math.cos(math.radians(degrees)),
                                    middle + radius * math.sin(math.radians(degrees)))
    first, last = 10, 285
    angles = [first + (last - first) * i / 20 for i in range(21)]
    head = [turn(outer + 6, last), turn((outer + inner) / 2, last + 52), turn(inner - 6, last)]
    points = [turn(outer, a) for a in angles] + head + [turn(inner, a) for a in reversed(angles)]
    path = b"\x01\x0a" + bytes([len(points)])
    for point in points:
        for c in point:
            path += (round((c + 128) * 102) | 0x8000).to_bytes(2, "big")
    return styles + path + shapes


icons = {
    "stop": resource("webpositive/WebPositive.rdef", "kActionStop"),
    "reload": reload(resource("webpositive/WebPositive.rdef", "kActionForward")),
    "star": resource("haikudepot/HaikuDepot.rdef", "starblue"),
    "no-star": resource("haikudepot/HaikuDepot.rdef", "stargray"),
}
for name, icon in icons.items():
    (out / f"{name}.hvif").write_bytes(icon)
