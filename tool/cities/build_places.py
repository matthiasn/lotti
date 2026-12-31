# /// script
# requires-python = ">=3.11"
# dependencies = ["duckdb", "numpy", "shapely>=2.1"]
# ///
"""Builds what the app names an entry's place by: towns, and borders.

    uv run tool/cities/build_places.py cities1000.txt division_area.parquet \\
        division_boundary.parquet division.parquet

- Towns: GeoNames (https://www.geonames.org), CC BY 4.0. `cities1000.zip` from
  https://download.geonames.org/export/dump/, unpacked.
- Borders: Overture Maps divisions (https://docs.overturemaps.org), made from
  OpenStreetMap, ODbL 1.0. So is `borders.bin.gz`. Where a file is missing, it is
  fetched from the release below: about 1 GB. Overture keeps the latest two.

The files go to `build/places`. They do not come with the app, which downloads
them from R2: put them there as `map/places/<version>/`, under a new version, and
the version and what this prints into `lib/map/place_files.dart`. Never change or
delete a version, older apps still ask for it. Entries keep the place they were
given: for new data to reach those, the journal schema needs a step that sets
their `country` to NULL.

`cities.tsv.gz`: one block per country, its name after "=". In it one per region,
the state, province or whatever the country calls its first level: its name after
"+", empty for what is in none. Then one line per town: name, latitude,
longitude, thousands of inhabitants. Parts of a town and places nobody lives in
any more are left out. A line without a name is a spot on land that is far from
any town, for its region.

`borders.bin.gz`: varints. Two times, for the borders of countries (exact to 20 m)
and those inside of them (to 200 m): how many units make a degree, how many
lines, and per line the "+" blocks to its left and right, counted from 0, how many
points, and the way from each point to the next, zigzag, longitude first.
`lib/map/cities.dart` and `lib/map/borders.dart` read them.
"""

import gzip
import hashlib
import math
import sys
from pathlib import Path

import duckdb
import numpy as np
import shapely

RELEASE = "2026-12-16.0"
OUTPUT = Path(__file__).parents[2] / "build/places"
LEFT_OUT = {"PPLX", "PPLH", "PPLQ", "PPLW"}
KM = 1 / 111.2


def fetch(db, areas, lines, divisions):
    """What the build needs of the Overture release, once."""
    source = f"s3://overturemaps-us-west-2/release/{RELEASE}/theme=divisions"
    wanted = "subtype IN ('country', 'dependency', 'region')"
    for path, kind, columns in (
        (areas, "division_area", "names.common['en'] AS en, class,"),
        (lines, "division_boundary", "division_ids, class,"),
        (divisions, "division", ""),
    ):
        if Path(path).exists():
            continue
        name = "" if kind == "division_boundary" else "names.primary AS name,"
        db.execute(
            "INSTALL httpfs; LOAD httpfs; INSTALL spatial; LOAD spatial; "
            "SET s3_region = 'us-west-2'"
        )
        db.execute(
            f"COPY (SELECT id, subtype, country, {name} {columns} "
            f"ST_AsWKB(geometry) AS wkb FROM read_parquet('{source}/type={kind}/*') "
            f"WHERE {wanted}) TO '{path}' (FORMAT parquet)"
        )


class Units:
    """The regions of the world, and the countries themselves.

    A country comes before its regions, for what lies in none of them: all of
    Monaco, and the national park that is half of Greenland.
    """

    def __init__(self, db, areas):
        rows = db.execute(
            "SELECT subtype = 'region', country, trim(coalesce(en, name)), wkb "
            f"FROM '{areas}' WHERE class = 'land'"
        ).fetchall()
        country_names = {code: name for sub, code, name, _ in rows if not sub}
        divided = {code for sub, code, _, _ in rows if sub}
        units = sorted(
            (country_names[code], name if sub else "", code, wkb)
            for sub, code, name, wkb in rows
        )
        self.names = [(country, region) for country, region, _, _ in units]
        self.codes = np.array([code for _, _, code, _ in units])
        self.shapes = shapely.from_wkb([bytes(wkb) for *_, wkb in units])
        self.is_rest = np.array(
            [not region and code in divided for _, region, code, _ in units]
        )
        parts, self.part_unit = shapely.get_parts(self.shapes, return_index=True)
        self.parts = shapely.simplify(parts, 0.1 * KM)
        # What is a little off the coast belongs to a region.
        self.named = np.nonzero(~self.is_rest[self.part_unit])[0]
        self.part_tree = shapely.STRtree(self.parts[self.named])

    def at(self, spots):
        """The unit each spot is in, or -1."""
        found = np.full(len(spots), -1)
        tree = shapely.STRtree(shapely.points(spots))
        # Regions last: where two countries share a river, they win.
        for unit in np.argsort(~self.is_rest, kind="stable"):
            shape = self.shapes[unit]
            shapely.prepare(shape)
            found[tree.query(shape, predicate="contains")] = unit
            shapely.destroy_prepared(shape)
        return found

    def closest(self, spots, codes=None):
        """The unit closest to each spot, of its country where one is given."""
        points = shapely.points(spots)
        if codes is None:
            index, part = self.part_tree.query_nearest(points, all_matches=False)
            return self.part_unit[self.named[part]]
        found = []
        for point, code in zip(points, codes):
            own = self.named[self.codes[self.part_unit[self.named]] == code]
            nearest = own[shapely.distance(self.parts[own], point).argmin()]
            found.append(self.part_unit[nearest])
        return np.array(found, dtype=int)


def towns_of(path, units):
    rows = [line.split("\t") for line in Path(path).read_text("utf-8").splitlines()]
    rows = [f for f in rows if f[7] not in LEFT_OUT]
    exact = np.array([(float(f[5]), float(f[4])) for f in rows])
    unit = units.at(exact)
    lost = unit < 0
    unit[lost] = units.closest(exact[lost])
    # As few digits as keep a town on its own side of the border.
    digits = np.full(len(rows), 2)
    for more in (3, 4, 5):
        short = np.nonzero(units.at(exact.round(more - 1)) != unit)[0]
        digits[short[digits[short] == more - 1]] = more
    return [
        (int(u), f[1], round(y, int(d)), round(x, int(d)), max(1, round(int(f[14]) / 1000)))
        for u, f, (x, y), d in zip(unit, rows, exact, digits)
    ]


def on_sphere(spots):
    x, y = np.radians(np.asarray(spots, dtype=float)).T
    return np.stack([np.cos(y) * np.cos(x), np.cos(y) * np.sin(x), np.sin(y)], 1)


def far_from(spots, others, km):
    """Which spots have none of the others within reach."""
    far = np.ones(len(spots), bool)
    limit = math.cos(km / 6371)
    others = on_sphere(others)
    order = others[:, 2].argsort()
    others = others[order]
    for i, spot in enumerate(on_sphere(spots)):
        reach = km / 6371
        a, b = np.searchsorted(others[:, 2], (spot[2] - reach, spot[2] + reach))
        far[i] = not (others[a:b] @ spot > limit).any()
    return far


def empty_land(units, towns):
    """Spots on land without a town, so that some spot of a region is near."""
    taken = [(x, y) for _, _, y, x, _ in towns]
    grid, unit = np.empty((0, 2)), np.empty(0, dtype=int)
    # Then a finer one for narrow land between the lines of the first.
    for tenths, km in ((4, 15), (2, 35)):
        spots = np.array(
            [
                (round(x, 1), y / 10)
                for y in range(-900, 840, tenths)
                for x in np.arange(
                    -180, 180, tenths / 10 / max(0.02, math.cos(math.radians(y / 10)))
                )
            ]
        )
        spots = spots[far_from(spots, np.vstack([taken, grid]), km)]
        found = units.at(spots)
        grid = np.vstack([grid, spots[found >= 0]])
        unit = np.concatenate([unit, found[found >= 0]])
    # Islands between the lines of the grid, and regions without any spot yet.
    inner = shapely.get_coordinates(shapely.point_on_surface(units.parts)).round(4)
    inner_unit = units.at(inner)
    inner_unit = np.where(inner_unit < 0, units.part_unit, inner_unit)
    lone = far_from(inner, np.vstack([taken, grid]), 25)
    known = set(unit) | {u for u, *_ in towns}
    for at, u in enumerate(inner_unit):
        if u not in known and not units.is_rest[u]:
            lone[at] = True
            known.add(u)
    spots = [(int(u), "", y, x, 0) for (x, y), u in zip(grid, unit)]
    return spots + [
        (int(u), "", y, x, 0)
        for (x, y), u in zip(inner[lone], inner_unit[lone])
    ]


def border_lines(db, units, lines, divisions):
    rows = db.execute(
        "SELECT b.subtype = 'region', b.class = 'land', b.wkb, l.country, r.country "
        f"FROM '{lines}' b JOIN '{divisions}' l ON l.id = b.division_ids[1] "
        f"JOIN '{divisions}' r ON r.id = b.division_ids[2] "
        "WHERE b.subtype <> 'region' OR b.class = 'land' ORDER BY b.id"
    ).fetchall()
    # A country's border is cut where a border inside of it ends.
    ends = {
        tuple(xy)
        for inner, _, wkb, *_ in rows
        if inner
        for line in shapely.get_parts(shapely.from_wkb(bytes(wkb)))
        for xy in shapely.get_coordinates(line)[[0, -1]]
    }
    pieces = []
    for inner, land, wkb, *codes in rows:
        for line in shapely.get_parts(shapely.from_wkb(bytes(wkb))):
            xy = shapely.get_coordinates(line)
            cuts = [0, len(xy) - 1]
            if not inner:
                cuts += [i for i, at in enumerate(xy) if tuple(at) in ends]
            cuts = sorted(set(cuts))
            pieces += [(inner, land, codes, xy[a : b + 1]) for a, b in zip(cuts, cuts[1:])]

    # What is 2 m to the left and right of a piece, asked for at five of its points.
    asked, owner = [], []
    for at, (_, _, _, xy) in enumerate(pieces):
        for i in np.unique(np.linspace(0, len(xy) - 2, 5).astype(int)):
            way = xy[i + 1] - xy[i]
            wide = max(0.02, math.cos(math.radians(xy[i][1])))
            normal = np.array([-way[1], way[0] * wide])
            normal *= 0.002 * KM / max(1e-12, np.hypot(*normal))
            normal[0] /= wide
            for side, sign in enumerate((1, -1)):
                asked.append((xy[i] + xy[i + 1]) / 2 + sign * normal)
                owner.append((at, side))
    votes = [[{}, {}] for _ in pieces]
    for (at, side), unit in zip(owner, units.at(np.array(asked))):
        if unit >= 0:
            votes[at][side][unit] = votes[at][side].get(unit, 0) + 1

    found = ([], [])
    guessed = 0
    for (inner, land, codes, xy), sides in zip(pieces, votes):
        both = []
        for code, vote in zip(codes, sides):
            if vote:
                both.append(int(max(vote, key=vote.get)))
            else:
                guessed += land
                both.append(int(units.closest([xy[len(xy) // 2]], [code])[0]))
        # The same on both sides: the line of a claim, not of a border.
        if both[0] != both[1]:
            found[inner].append((*both, xy))
    print(f"{guessed} sides of {2 * len(pieces)} named by the closest region")
    return found


def packed(groups):
    out = bytearray()

    def put(value):
        while value > 127:
            out.append(value & 127 | 128)
            value >>= 7
        out.append(value)

    for lines, km, scale in groups:
        put(scale)
        put(len(lines))
        for left, right, xy in lines:
            line = shapely.simplify(shapely.LineString(xy), km * KM, preserve_topology=False)
            points = np.round(shapely.get_coordinates(line) * scale).astype(np.int64)
            put(left)
            put(right)
            put(len(points))
            for step in np.diff(points, axis=0, prepend=0).ravel().tolist():
                put(step * 2 if step >= 0 else -step * 2 - 1)
    return bytes(out)


def write(name, data):
    packed_data = gzip.compress(data, 9, mtime=0)
    OUTPUT.mkdir(parents=True, exist_ok=True)
    (OUTPUT / name).write_bytes(packed_data)
    print(name, len(packed_data), "bytes, sha256", hashlib.sha256(packed_data).hexdigest())


def main(cities, areas, lines, divisions):
    db = duckdb.connect()
    fetch(db, areas, lines, divisions)
    units = Units(db, areas)
    towns = towns_of(cities, units)
    spots = sorted(towns + empty_land(units, towns))
    print(f"{len(units.names)} regions, {len(towns)} towns, {len(spots) - len(towns)} spots")

    text = []
    at = 0
    country = None
    for unit, (name, region) in enumerate(units.names):
        if name != country:
            text.append(f"={name}")
            country = name
        text.append(f"+{region}")
        while at < len(spots) and spots[at][0] == unit:
            _, town, y, x, thousands = spots[at]
            text.append(f"{town}\t{y:.10g}\t{x:.10g}\t{thousands}")
            at += 1
    write("cities.tsv.gz", "\n".join(text).encode())

    outer, inner = border_lines(db, units, lines, divisions)
    data = packed(((outer, 0.02, 100000), (inner, 0.2, 10000)))
    write("borders.bin.gz", data)


if __name__ == "__main__":
    main(*sys.argv[1:])
