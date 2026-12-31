# ADR 0249: The Place of an Entry Is Derived on Every Device

- Status: Accepted. Since 2026-12-31 imported posts use the downloaded files too, and no list comes with the app.
- Date: 2026-12-31
- Concepts: [Device location](../../knowledge/architecture/device-location.md#the-name-of-the-place)

## Context

An entry knew its coordinates and geohash, but not the town, region or country they are
in. Naming them must not tell a server where the user was, and has to reach the entries
recorded over the past years too.

## Decision

1. **The country and the region come from real borders, not from the closest town.**
   `borders.bin.gz` holds the land borders of all countries, exact to 20 m, and
   of their first-level regions (a state, a province, whatever the country has), to 200 m,
   from Overture Maps. The way from the closest town to the entry is followed: the last
   border on it says where the entry is. So coastlines are not needed.
2. **The town comes from GeoNames** (`cities.tsv.gz`), down to 1,000 people. Only a town of the
   entry's own region counts, so the three names always fit together.
3. **Both files are downloaded once and kept,** from public storage (R2), when a device first
   has an entry to name. The lookup has to work offline; a device need not have been offline
   forever. The files are too large for the repository (each new version would stay in its
   history) and for the app. Every device gets the same ones, so the server learns nothing
   about where anybody was. Imported posts keep the small list that comes with the app.
4. **The names are columns of the journal row, not fields of the entry.** Every device
   derives the same ones from the same coordinates. As fields, naming the old entries
   would write each of them with a new vector clock on every device, and those writes
   would be concurrent: a conflict for every entry with a location.
5. **One pass names new and old entries alike.** `PlaceNameService` asks for rows with
   coordinates and no country at start and after every journal write. There is no button
   and no migration that waits for it.
6. **Every entry on land has a country**, and a region where the country has them: the list
   holds nameless spots where no town is near. Only the town can be missing then. More
   than 50 km out at sea all names are empty, and the entry is not looked up again.
7. **The geohash stays at twelve characters,** as it has been. A prefix is the same
   place more coarsely, so nothing is gained by storing less.

## Consequences

- Checked against the borders in full detail: the country was right for all of 19,938
  places people live in and all of 17,243 random spots on land. It was right for 99 % of
  the spots 100 m from a border and 89 % of those 10 m from one, which is closer than a
  phone knows its place.
- Going by the closest town was tried first. Within 10 km of a border it named the wrong
  country for one place in four.
- **Whose a disputed area is, is Overture's answer**: Crimea is in Ukraine, and Kosovo, the
  West Bank and the Golan have names of their own.
- An entry made before the first download has coordinates and a geohash, and gets its names
  once the 6 MB are there.
- A version of the files is never changed or deleted: an older app still asks for it.
- The borders are under the ODbL, the towns under CC BY 4.0; the credit is on the line that
  shows the names.
- Changing the data needs a schema step that sets `country` to NULL.
- The names are English where the sources have it and local otherwise, whatever the
  app's language.
