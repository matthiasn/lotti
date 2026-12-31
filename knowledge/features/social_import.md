---
type: Feature Module
title: Social import
description: How a social media export or a Spotify history becomes journal entries - reading ZIPs from disk, one parser per platform, ids that make a second import harmless, and what they show.
resource: ../../lib/features/social_import/
tags: [social, import, media, privacy]
status: stable
generated: { by: claude-code/opus-5, at: 2026-12-31T17:00:00Z }
stale_after: 2027-06-28
sources:
  - id: controller
    resource: ../../lib/features/social_import/state/social_import_controller.dart
    title: Where an import stands
    last_modified: 2026-12-27
  - id: service
    resource: ../../lib/features/social_import/service/social_import_service.dart
    title: Planning and storing
    last_modified: 2026-12-27
  - id: facebook
    resource: ../../lib/features/social_import/logic/facebook_export_parser.dart
    title: Facebook's export
    last_modified: 2026-12-27
  - id: instagram
    resource: ../../lib/features/social_import/logic/instagram_export_parser.dart
    title: Instagram's export
    last_modified: 2026-12-27
  - id: x
    resource: ../../lib/features/social_import/logic/x_export_parser.dart
    title: X's archive
    last_modified: 2026-12-28
  - id: spotify
    resource: ../../lib/features/social_import/logic/spotify_history_parser.dart
    title: Spotify's listening history
    last_modified: 2026-12-29
  - id: spotify-service
    resource: ../../lib/features/social_import/service/spotify_import_service.dart
    title: Comparing and storing plays
    last_modified: 2026-12-29
---

*Settings → Import social media* turns the export of a network into
`SocialPostEntry` entries, with their photos and videos linked from them
([ADR 0230](../../docs/adr/0230-imported-social-posts-are-entries.md)). It reads
Facebook, Instagram and X (Twitter), also several in one go.

# The way of an import

![The way of an import](diagrams/social_import-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Start
  Start --> Reading: files chosen
  Reading --> Start: none chosen, or no export
  Reading --> Preview: posts read and compared
  Preview --> Reading: another file added
  Preview --> Running: import
  Running --> Finished: complete, stopped or broken off
  Finished --> Running: go on
  Finished --> Start: import another export
```

</details>

`SocialImportController` is not disposed with its page, so the user can leave
while an import runs. Every post counts as progress, and *Stop* takes effect after the
photo at hand: the next run adds the photos its post still lacks. *Finished* says whether it was complete, stopped or broke off,
as on a full disk; the last two can go on, and the counts add up over the runs.

# Nothing large in memory

- [`SocialArchive`](../../lib/features/social_import/service/social_archive.dart)
  reads the ZIPs from disk and checks their checksums. An export can come in several,
  which count as one.
- Parsing and unpacking run in isolates, 50 posts at a time. A file is unpacked to a
  `.part` name and renamed when complete.
- **Android has its own picker**, `ZipPickerPlugin.kt`. The `file_selector` plugin
  loads each chosen file whole. It copies the ZIPs into the cache, and
  `ZipPicker.forget` deletes the copies: those of a social import after it is complete,
  those of a Spotify history as soon as it is read, as it is in memory from then on. A new
  choice deletes all copies it does not keep, and both imports share the folder. So each
  keeps the files the other still reads from (`filesInUse`), and the plugin deletes none
  while it is still copying for one of them.
- **On iOS the system's picker makes a copy too**, in the app's temporary folder.
  `forget` does not delete it; the system does in its own time.

# Importing twice

The id of a post and of each photo follows from the platform and a key its parser gives.
`plan` and `store` look the ids up, deleted ones included, and only an id that was never
there is written. So a later ZIP adds the photos an earlier one lacked, a stopped import
goes on where it was, and a photo two posts share is stored once and linked to both. Of
a post that is here, an import changes nothing but `mediaIds`, when its album has grown,
and builds on what the user wrote meanwhile (`updateEntity`).

**A photo and its link are two writes.** An app that is closed between them leaves a
photo that is part of no post. `_isUnattached` finds it, or one that `mediaIds` lacks:
`plan` counts it as a new photo, so that the preview offers the import, and `store`
attaches it.

Another device can sync during an import, so what a batch looked up is asked again:

- The writes of entries and links have a `precondition` in their transaction. A deleted
  entry is not written again, a photo is not stored for a post that was deleted
  meanwhile, and a link the user removed stays removed: only a pair that never had one
  gets it.
- `moveUnlessThere` never replaces a photo file that is there, except an empty one. An
  import deletes only files it made itself (`made`), and the AVIF or WebP file it
  converts, which no entry ever names.

# Adding a platform

Implement `SocialExportParser` and add it to `_parsers` in
[`social_export_reader.dart`](../../lib/features/social_import/service/social_export_reader.dart).
It gets the open archive and returns posts that name their platform. `matches` decides
whether an export is its own; every parser that matches runs, so ZIPs of two platforms
chosen together are both read. It runs in an isolate, so it can hold no services.

## What Facebook's holds

| File under `your_facebook_activity/posts/` | Becomes |
|---|---|
| `your_posts…_N.json` | Posts, keyed by their second: there are no post ids |
| `album/N.json` | One post per album and day (UTC), without photos already in a post. An album is told by its first photo, as its name can change |
| `your_uncategorized_photos.json`, `your_videos.json` | One post per day |
| `profile_information.json` (elsewhere) | The day the user joined |

- **Text is encoded twice**: UTF-8 bytes written as Latin-1.
  [`repairMetaText`](../../lib/features/social_import/logic/meta_text.dart) undoes it.
- **It has no likes and none of other people's comments**, in JSON or HTML.
- Photos can be AVIF or WebP. Both become JPEG
  (`pictureToJpeg`), because Flutter shows neither everywhere. The system reads them
  where it can, else the player. Both have a time limit, closing the player included:
  it answers its calls one after the other, so one that hangs would hold up the import.

## What Instagram's holds

| File | Becomes |
|---|---|
| `your_instagram_activity/media/posts_N.json` | Posts with their likes, keyed by their second |
| `your_instagram_activity/media/stories.json` | One post of the kind `story` per story, shown as "Instagram story" |
| `signup_details.json`, in some exports | The day the user joined |

- **`posts.json` beside it is not read.** It holds the same posts in another form,
  without likes, a second copy of each first picture, and those the user archived.
  Archived posts are left out.
- A story is written down like the photo of a post of one, so both are read the same way.
  Its key is `story:` with the name of its file and its second, as several can be posted at
  once.
- A post of one photo has its time and words with the photo; only one of several has
  them itself.
- Places are the photos' coordinates, never names.
- Texts are encoded like Facebook's. What both share is in
  [`meta_export.dart`](../../lib/features/social_import/logic/meta_export.dart).

## What X's holds

| File under `data/` | Becomes |
|---|---|
| `tweets.js`, `tweets-partN.js`, `tweet.js` in archives up to about 2022 | Posts and replies, keyed by their id |
| `tweets_media/<post id>-<name>`, `tweet_media/` in older ones | The photos and videos of that post |
| `account.js` | The day the user joined, where `createdAt` reads as a date |

- **The data files are JavaScript**, a JSON list assigned to a variable:
  `window.YTD.tweets.part0 = […]`. `SocialArchive.readText` reads them, and the parser
  drops what stands before the `=`. A post is wrapped in `tweet`, or stands there itself.
  A file that holds no list counts as damaged, like one that is cut off: read as empty, its
  posts would be left out without a word.
- **Every value is text**, numbers too: `favorite_count` is `"12"`. Both are read.
- **Reposts are left out.** They are somebody else's words, cut off. One is told by
  `retweeted_status`, or by a text that begins with `RT @`: the `retweeted` flag is false
  on them, too.
- The text has short `t.co` links. A link gets its real address back, and the one that
  stands for the post's own pictures is removed. `&amp;`, `&lt;` and `&gt;` are unescaped.
- Likes are `favorite_count`, and the people are those the post mentions.
- The place is `coordinates`, longitude first as in GeoJSON, or `geo`, latitude first. A
  latitude past 90 is a longitude in the wrong place, and the two are swapped.
- **A file is its post's by the id its name begins with.** A photo is named after its
  address, a video after the largest of its versions. What a post names and no chosen ZIP
  holds counts as missing. Of videos, as many as the post names more than are held: a
  video held under another name stands for one of them, as a video's name is less sure.
- An id is text in the archive, and a number is read as the same id. A post without one
  is keyed `at:` with its second and a hash of its words, which no id can be taken for,
  so that two posts of one second stay two.
- **A post longer than 280 characters is cut off** in `tweets.js`. Whatever else of the
  archive holds its whole text is not read.
- The archive holds a web page (`Your archive.html`) beside the data. It is read all the
  same: only an export no parser matches is refused as HTML.

The page says how to ask for the archive apart from Meta's export, as the two have
nothing in common: *Settings and privacy → Your account → Download an archive of your
data*, the password, and a wait for X's email.

# What a post shows

`SocialPostHeading` stands above the text (platform, town, who was tagged) and
`SocialPostAttachments` below it (photos, videos, links, likes, comments).
**Likes can be typed in** (`SocialPostLikes`), as Facebook's export has none: one number for all
reactions. An import never changes the likes of a post that is there already.
`SocialPostData.mediaIds` says what came with the post, so the linked entries below
list only what the user added. The town is looked up on the
device ([Device location](../architecture/device-location.md#the-name-of-the-place)), and
stands next to the place's own name where there is one. Without those files a post is
imported without its town.
Instagram names no place, and its coordinates are only those of the town. Such a place gets
the town's size as its `accuracy`, estimated from how many people live there (`City.radius`),
so [maps draw a ring](../architecture/shared-widgets.md#the-trail) instead of claiming a spot. An
import adds that to a post from before, too.

A post can be made an [event](events.md#from-a-post), which it is then linked from. It stays as it was imported,
and another import still finds it.

Posts show in the Logbook, where they have a type filter, in search, and in the
[time tunnel](time_tunnel.md#imported-posts). Not on the Day page, where only their photos
and videos do.

# What was listened to

*Settings → Import Spotify history* turns Spotify's "Extended streaming history" into one
`ListenEntry` per play ([ADR 0234](../../docs/adr/0234-the-listening-history-is-imported.md)).
It has its own page and state (`SpotifyImportController`, with the states of the diagram
above), and shares the archive, the file picker and the parts of the page
([`import_sections.dart`](../../lib/features/social_import/ui/widgets/import_sections.dart)).

| In a row of `Streaming_History_*.json`, older `endsong_*.json` | Becomes |
|---|---|
| `ts` (UTC), when the play **ended** | `dateTo` |
| `ts` less `ms_played` | `dateFrom` |
| track, album artist, album, `spotify_track_uri` | `ListenData` |
| `episode_name`, `episode_show_name`, `spotify_episode_uri` | `ListenData`, the show as its artist |
| user name, IP address, device, country | not read |

- **Left out and counted**: plays under 30 seconds (`shortestListen`), and rows that lack a
  name, a date or an address, as those of videos and audiobooks do.
- **The id is the address and the end of the play** (`SpotifyPlay.key`), so files that
  overlap and later exports name a play once. What was deleted stays deleted. A play that is
  here is never changed.
- **The other package, "Account data", is refused** and named: it covers one year, without
  albums or addresses.
- **The user chooses the first year.** An entry costs about 1.3 KB in the database and is
  its own message to the other devices, and a long history has tens of thousands.
- There are no covers and no request to Spotify. *Open in Spotify* is a link.

A listen has a note, like any entry. It is on the [Day
page](daily_os_next/ui-surfaces.md#the-map-tab), on the tunnel's sheet of a day, in search,
and in the Logbook once [its type is chosen](journal/browse-and-linking.md). It is no
tracked time.

# No AI

No agent, chat or embedding reads a `socialPost` or a `listen`. **A caption goes into the post's text,
never into its photo's `entryText`**: the companion's search reads the text of photos. The photos
of a post that became an event are photos of the event, and its agent may see them.
