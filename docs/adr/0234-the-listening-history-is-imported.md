# ADR 0234: The Listening History Is Imported, One Entry per Play

- Status: Proposed
- Date: 2026-12-29
- Concepts: [Social import](../../knowledge/features/social_import.md#what-was-listened-to)

## Context

Songs belong to the memory of a day. Spotify offers two ways to them: its Web
API, which has the last 50 plays and forbids keeping what it returns for good,
and the "Extended streaming history", a ZIP with every play since the account
was made, which the user can ask for.

## Decision

1. **The export is the source.** There is no sign-in, no key and no polling, and
   Lotti makes no request to Spotify.
2. **A play is a `JournalEntity` variant, `listen`.** It holds the title, the
   artist, the album and Spotify's address of it. When it began and ended are
   its dates. The user can write a note on it.
3. **Ids follow from the address and the end of the play.** A second import adds
   only what is new and brings nothing back that was deleted.
4. **What the export says about the user is not read**: user name, IP address,
   device and country.
5. **A play counts from 30 seconds on.** Shorter ones are left out and counted.
6. **The Logbook leaves listens out until they are chosen** (`quietEntryTypes`).
   The Day page and the time tunnel show a sitting or a day of them as one row.
7. **No AI reads them.**

## Consequences

- A history of 100,000 plays takes about 130 MB in the database and one sync
  message per play. The user chooses the first year to import.
- A build before this one cannot read a `listen` and keeps nothing of it until
  it is updated.
- What is played after the export was made is missing until the next one.
- There are no covers, as the export has none.

## Related

- [ADR 0230](0230-imported-social-posts-are-entries.md)
