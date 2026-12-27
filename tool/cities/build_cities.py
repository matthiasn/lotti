"""Builds assets/map/cities.tsv, the towns the app names a place by offline.

Source: GeoNames (https://www.geonames.org), CC BY 4.0. Download both files
from https://download.geonames.org/export/dump/ and unpack the first:

    cities15000.zip  countryInfo.txt

    python3 tool/cities/build_cities.py cities15000.txt countryInfo.txt

One block per country: its name after "=", then one line per town with name,
latitude, longitude and thousands of inhabitants. `lib/map/cities.dart` reads
it. Parts of a town and places nobody lives in any more are left out.
"""

import sys
from collections import defaultdict
from pathlib import Path

OUTPUT = Path(__file__).parents[2] / "assets/map/cities.tsv"
LEFT_OUT = {"PPLX", "PPLH", "PPLQ", "PPLW"}


def main(cities: str, countries: str) -> None:
    names = {}
    for line in Path(countries).read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            fields = line.split("\t")
            names[fields[0]] = fields[4]

    towns = defaultdict(list)
    for line in Path(cities).read_text(encoding="utf-8").splitlines():
        f = line.split("\t")
        if f[7] in LEFT_OUT:
            continue
        thousands = max(1, round(int(f[14]) / 1000))
        towns[names[f[8]]].append(
            f"{f[1]}\t{float(f[4]):.2f}\t{float(f[5]):.2f}\t{thousands}"
        )

    with OUTPUT.open("w", encoding="utf-8", newline="\n") as out:
        for country in sorted(towns):
            out.write(f"={country}\n" + "\n".join(sorted(towns[country])) + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:])
