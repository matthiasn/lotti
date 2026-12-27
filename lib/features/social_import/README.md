# Social import

Brings the posts of a social network into the journal, from the export the
network makes of an account. Facebook and Instagram today; TikTok and X are to
follow.

## What it does for the user

- **Settings → Import social media** says how to get the export, takes its ZIP
  files, shows what they hold (posts per year, places, photos, the day the user
  joined) and imports them into a category of their choice, or none.
- **Each post is an entry at its own date**, with its text, photos, videos,
  place, the people tagged in it, and likes and comments where the export has
  them. The user can edit it and add photos, voice notes and more to it.
- **It can stop and go on**, and the page can be left while it runs. What could
  not be imported is counted at the end, with the reason.
- **Importing again is safe.** Only what is new is added. Edits stay, and what
  the user deleted stays deleted.
- **Everything is read on the device.** The import uses no network and no AI.
  The entries sync to the user's other devices like all others.

## What it owns

The page, the import's state, reading the ZIPs, one parser per platform, storing
the entries, and the Android file picker (`ZipPickerPlugin.kt`).

It does not own the entry itself (`SocialPostData` in `lib/classes`), nor how a
post looks on its page and in the Logbook, which the
[journal](../journal/README.md) does. Town names come from the city list in
`lib/map`.

## How it runs

See [Social import](../../../knowledge/features/social_import.md).
