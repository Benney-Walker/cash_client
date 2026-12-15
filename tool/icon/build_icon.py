"""Turns icon C (pin on the spot) into one filled outline on the 108x108 adaptive-icon canvas.

Writes the Android vector drawables, the source SVG and a preview SVG for the PNG renders.
"""
import math
import os
from shapely.geometry import LineString, Polygon, Point
from shapely import affinity
from shapely.ops import unary_union

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
YELLOW, BLACK = "#FFCC00", "#111111"
CX, CY, R, TIP = 54.0, 46.0, 21.0, 80.0


def pin():
    t = math.acos(R / (TIP - CY))
    tx, ty = R * math.sin(t), CY + R * math.cos(t)
    start = math.atan2(ty - CY, tx)            # right tangent point, below centre
    end = math.pi - start                       # left tangent point
    pts = []
    steps = 96
    # Over the top: from the right point anticlockwise on screen to the left point.
    for i in range(steps + 1):
        a = start - (start + (2 * math.pi - end)) * i / steps  # decreasing angle goes up
        pts.append((CX + R * math.cos(a), CY + R * math.sin(a)))
    pts.append((CX - 2, TIP - 2))
    for i in range(1, 12):
        u = i / 12
        x = (1 - u) ** 2 * (CX - 2) + 2 * (1 - u) * u * CX + u * u * (CX + 2)
        y = (1 - u) ** 2 * (TIP - 2) + 2 * (1 - u) * u * (TIP + 0.8) + u * u * (TIP - 2)
        pts.append((x, y))
    pts.append((CX + 2, TIP - 2))
    return Polygon(pts).buffer(0)


def cedi():
    r, a = 10.0, math.radians(42)
    arc = [(CX + r * math.cos(t), CY + r * math.sin(t))
           for t in (-a - (2 * math.pi - 2 * a) * i / 80 for i in range(81))]
    stroke = LineString(arc).buffer(2.3, quad_segs=12)
    bar = LineString([(CX, CY - 15), (CX, CY + 15)]).buffer(1.84, quad_segs=12)
    return stroke.union(bar)


def ring():
    unit = Point(0, 0).buffer(1, quad_segs=48)
    outer = affinity.translate(affinity.scale(unit, 16 + 1.8, 4.6 + 1.8, origin=(0, 0)), 54, TIP + 1)
    inner = affinity.translate(affinity.scale(unit, 16 - 1.8, 4.6 - 1.8, origin=(0, 0)), 54, TIP + 1)
    return outer.difference(inner)


def glyph():
    p = pin()
    shape = unary_union([p.buffer(-1.5, quad_segs=12).difference(cedi()),
                         ring().difference(p.buffer(1.5, quad_segs=12))])
    shape = affinity.translate(shape, 0, -4)
    return affinity.scale(shape, 0.9, 0.9, origin=(54, 54))


def path_data(geom):
    polys = getattr(geom, "geoms", [geom])
    parts = []
    for poly in polys:
        for ring_coords in [poly.exterior.coords, *[i.coords for i in poly.interiors]]:
            c = list(ring_coords)[:-1]
            parts.append("M" + " ".join(f"{x:.2f},{y:.2f}" for x, y in c) + "Z")
    return "".join(parts)


def vector(fill, d, comment):
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- {comment} -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="{fill}"
        android:fillType="evenOdd"
        android:pathData="{d}" />
</vector>
'''


def splash_vector(d):
    return f'''<?xml version="1.0" encoding="utf-8"?>
<!-- The app icon as a black circle with the yellow pin, shown on the splash
     screen before Android 12. Android 12 and later draw the launcher icon. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="96dp"
    android:height="96dp"
    android:viewportWidth="72"
    android:viewportHeight="72">
    <group android:translateX="-18" android:translateY="-18">
        <path
            android:fillColor="{BLACK}"
            android:pathData="M54,18 A36,36 0 1 1 53.99,18 Z" />
        <path
            android:fillColor="{YELLOW}"
            android:fillType="evenOdd"
            android:pathData="{d}" />
    </group>
</vector>
'''


if __name__ == "__main__":
    g = glyph()
    print("bounds", [round(v, 2) for v in g.bounds], "max dist from centre",
          round(max(Point(54, 54).distance(Point(x, y)) for poly in getattr(g, "geoms", [g])
                    for x, y in poly.exterior.coords), 2))
    d = path_data(g)
    print("path chars", len(d))
    res = os.path.join(ROOT, "android/app/src/main/res")
    open(f"{res}/drawable/ic_launcher_foreground.xml", "w").write(vector(
        YELLOW, d, "Launcher icon foreground: the yellow pin with the cedi sign, standing on a\n"
        "     ring. Generated from assets/icon/app_icon.svg; see assets/icon/README.md."))
    open(f"{res}/drawable/ic_launcher_monochrome.xml", "w").write(vector(
        "#FFFFFFFF", d, "Themed icon (Android 13+): the same shape in one colour; Android tints it."))
    open(f"{res}/drawable/splash_mark.xml", "w").write(splash_vector(d))
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="1080" height="1080">\n'
           f'  <!-- Adaptive canvas 108x108: the launcher shows the middle 72x72 (18 to 90). -->\n'
           f'  <rect width="108" height="108" fill="{BLACK}"/>\n'
           f'  <path fill="{YELLOW}" fill-rule="evenodd" d="{d}"/>\n</svg>\n')
    open(os.path.join(ROOT, "assets/icon/app_icon.svg"), "w").write(svg)
    open(os.path.join(ROOT, "tool/icon/glyph.d"), "w").write(d)
