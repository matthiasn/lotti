# ADR 0230: Imported Social Media Posts Are Entries of Their Own

- Status: Proposed
- Date: 2026-12-27
- Concepts: [Social import](../../knowledge/features/social_import.md)

## Context

Years of someone's life lie in posts on social networks. The networks hand them
out as a ZIP of some hundred megabytes, each in a format of its own that changes
without notice. The user wants them beside their own entries, to add photos and
voice notes to, and nothing of them may leave their devices.

## Decision

1. **A post is a `JournalEntity` variant, `socialPost`.** Its photos and videos
   are entries of their own, linked from it, so everything the journal does with
   entries works on them. `mediaIds` names what came with the post; what the
   user links later is listed below it.
2. **Ids follow from the export** (`social:<platform>:post:<key>`). A second
   import adds only what is new, changes nothing the user edited and brings
   nothing back that they deleted. For Facebook and Instagram the key is the
   second of the post, because their exports carry no post ids.
3. **One parser per platform behind `SocialExportParser`.** Reading the ZIPs,
   storing, progress and the pages are shared. A field that is missing or odd
   counts as missing; it never stops an import.
4. **The import makes no network call.** Towns come from the city list the app
   ships (GeoNames, CC BY 4.0). The entries then sync like all others, and a
   video above the server's limit stays on its device
   ([ADR 0229](0229-a-video-is-an-entry-of-its-own.md)).
5. **No AI reads imported posts.** A caption goes into the post's text and not
   into its photo's entry, whose text agents and search by meaning may read.
6. **Likes and comments show only where the export has them.** Facebook's has
   neither, Instagram's has likes, and Lotti fetches neither. The user can
   type in the number of likes; an import leaves it as it is.

## Consequences

- A build before this one cannot read a `socialPost` and keeps nothing of it
  until it is updated.
- Two posts of the same second on one platform become one.
- An Instagram story is a post of the kind `story`. It outlives the day it was
  shown for, as the export keeps it.
- A post shared on Facebook and Instagram is there once for each.
- An imported photo is also a row of its own in the Logbook and on the Day page.
- The [time tunnel](../../knowledge/features/time_tunnel.md#imported-posts) begins
  with the first post. It shows at most two cards with posts a week, beside the
  user's own check-ins, and a switch hides them all.
