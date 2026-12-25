"""Builds assets/map/world_outline.lines, the coastlines and borders the app can
draw without a network.

Source: Natural Earth 1:50m, public domain (https://www.naturalearthdata.com).

    python3 tool/world_outline/build_world_outline.py \
        ne_50m_land.geojson ne_50m_admin_0_boundary_lines_land.geojson

The file is two lists of lines, land first, then borders. All numbers are
little-endian uint16: how many lines, then for each how many points and the
points as x and y in Web Mercator, 0 to 65535 across the world.
`lib/map/world_outline.dart` reads it.
"""

import json
import math
import struct
import sys
from pathlib import Path

OUTPUT = Path(__file__).parents[2] / "assets/map/world_outline.lines"

# In shares of the world: about 2.5 km at the equator, and islands of 15 km.
TOLERANCE = 6e-5
SMALLEST = 4e-4
MAX_LATITUDE = 85.0511

Point = tuple[float, float]


def project(longitude: float, latitude: float) -> Point:
    latitude = max(-MAX_LATITUDE, min(MAX_LATITUDE, latitude))
    y = math.asinh(math.tan(math.radians(latitude)))
    return (longitude + 180) / 360, (1 - y / math.pi) / 2


def simplify(points: list[Point]) -> list[Point]:
    """Douglas-Peucker, without recursion."""
    keep = {0, len(points) - 1}
    spans = [(0, len(points) - 1)]
    while spans:
        first, last = spans.pop()
        (ax, ay), (bx, by) = points[first], points[last]
        length = math.hypot(bx - ax, by - ay)
        far, at = 0.0, first
        for i in range(first + 1, last):
            x, y = points[i]
            # The ends of a closed line are the same point.
            off = (
                abs((bx - ax) * (ay - y) - (ax - x) * (by - ay)) / length
                if length
                else math.hypot(x - ax, y - ay)
            )
            if off > far:
                far, at = off, i
        if far > TOLERANCE:
            keep.add(at)
            spans += [(first, at), (at, last)]
    return [points[i] for i in sorted(keep)]


def lines_of(path: str) -> list[list[Point]]:
    lines = []
    for feature in json.loads(Path(path).read_text())["features"]:
        shape = feature["geometry"]
        parts = shape["coordinates"]
        match shape["type"]:
            case "Polygon" | "MultiLineString":
                lines += parts
            case "MultiPolygon":
                lines += [ring for polygon in parts for ring in polygon]
            case "LineString":
                lines.append(parts)
    return [[project(x, y) for x, y, *_ in line] for line in lines]


def encode(lines: list[list[Point]]) -> bytes:
    data = struct.pack("<H", len(lines))
    for line in lines:
        data += struct.pack("<H", len(line))
        for x, y in line:
            data += struct.pack("<HH", round(x * 65535), round(y * 65535))
    return data


def size(line: list[Point]) -> float:
    xs, ys = zip(*line)
    return max(max(xs) - min(xs), max(ys) - min(ys))


def main() -> None:
    land, borders = (lines_of(path) for path in sys.argv[1:3])
    land = [simplify(line) for line in land if size(line) > SMALLEST]
    borders = [simplify(line) for line in borders]
    OUTPUT.write_bytes(encode(land) + encode(borders))
    points = sum(map(len, land)), sum(map(len, borders))
    print(f"{len(land)} coasts, {len(borders)} borders, {points} points")


if __name__ == "__main__":
    main()
