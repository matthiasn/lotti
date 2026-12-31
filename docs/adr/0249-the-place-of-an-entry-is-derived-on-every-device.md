# ADR 0249: The Place of an Entry Is Derived on Every Device

- Status: Accepted
- Date: 2026-12-31
- Concepts: [Device location](../../knowledge/architecture/device-location.md#the-name-of-the-place)

## Context

An entry knew its coordinates and geohash, but not the town, region or country they are
in. Naming them must not tell a server where the user was, and has to reach the entries
recorded over the past years too.

## Decision

1. **The names come from the bundled GeoNames list** (`assets/map/cities.tsv`, towns with
   15,000 people or more), which already named imported posts. It now holds each town's
   first-level region as well: a state, a province, whatever the country has.
2. **The names are columns of the journal row, not fields of the entry.** Every device
   derives the same ones from the same coordinates. As fields, naming the old entries
   would write each of them with a new vector clock on every device, and those writes
   would be concurrent: a conflict for every entry with a location.
3. **One pass names new and old entries alike.** `PlaceNameService` asks for rows with
   coordinates and no country at start and after every journal write. There is no button
   and no migration that waits for it.
4. **An entry near no town** (none within 50 km) keeps its coordinates and geohash and
   gets empty names, so it is not looked up again.
5. **The geohash stays at twelve characters,** as it has been. A prefix is the same
   place more coarsely, so nothing is gained by storing less.

## Consequences

- The town is the nearest one of weight, not the one whose bounds hold the spot, since
  the list has no bounds. Tried on the places GeoNames knows and the list leaves out,
  country and region are right for 99.8 % and 97 % of the parts of towns, and for 98 %
  and 89 % of the villages of 500 to 1,000 people; about 9 % of those villages are near
  no town. The errors are close to borders.
- The list of towns with 1,000 people or more would bring the villages to 99 % and 93 %
  for 1.3 MB more. Changing it needs a schema step that sets `country` to NULL.
- The names are the English or local ones of GeoNames, whatever the app's language.
