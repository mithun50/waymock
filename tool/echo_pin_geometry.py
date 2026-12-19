"""Builds the Waymock "echo pin" geometry.

Prints the ghost pin (real position) with a gap cut where the front pin
(simulated position) overlaps it, as SVG / VectorDrawable path data.
"""
import math

from shapely.affinity import translate
from shapely.geometry import Polygon

CX, CY, R = 54, 46, 18
TIP = (54, 80)


def pin(n=96):
    # Tangent points from the tip to the head circle.
    d = math.dist(TIP, (CX, CY))
    a = math.asin(R / d)
    left = (CX - R * math.cos(a), CY + R * math.sin(a))
    right = (CX + R * math.cos(a), CY + R * math.sin(a))
    a0 = math.atan2(left[1] - CY, left[0] - CX)
    a1 = math.atan2(right[1] - CY, right[0] - CX)
    if a1 < a0:
        a1 += 2 * math.pi  # the long way, over the top (y grows downward)
    arc = [
        (CX + R * math.cos(a0 + (a1 - a0) * i / n), CY + R * math.sin(a0 + (a1 - a0) * i / n))
        for i in range(n + 1)
    ]
    return Polygon([TIP] + arc)


p = pin()
ghost = translate(p, -7, -5)
front = translate(p, 5, 3.5)
cut = ghost.difference(front.buffer(2.5, join_style="round", quad_segs=16))
polys = [cut] if cut.geom_type == "Polygon" else list(cut.geoms)
out = []
for poly in polys:
    coords = list(poly.exterior.coords)[:-1]
    out.append("M" + " L".join(f"{x:.2f},{y:.2f}" for x, y in coords) + "Z")
print("".join(out))
