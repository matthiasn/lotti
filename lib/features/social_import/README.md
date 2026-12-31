# Social import

Brings the posts of a social network into the journal, from the export the
network makes of an account. Facebook, Instagram and X today; TikTok is to
follow. Also what the user listened to, from Spotify's export of it.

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
- **Settings → Import Spotify history** does the same with every song and podcast
  episode played for at least 30 seconds, from a year the user chooses. The Day
  page and the time tunnel show them, and the Logbook when Music is chosen in
  its filter.
- **Everything is read on the device,** without any AI. Nothing of an export is
  sent anywhere. Only the towns and borders of the world are downloaded, once,
  if the device does not have them yet. The entries sync to the user's other devices like all others.

## What it owns

The two pages, the state of each import, reading the ZIPs, one parser per platform, storing
the entries, and the Android file picker (`ZipPickerPlugin.kt`).

It does not own the entries themselves (`SocialPostData` and `ListenData` in
`lib/classes`), nor how one looks on its page and in the Logbook, which the
[journal](../journal/README.md) does. Town names come from
`lib/map`.

## How it runs

See [Social import](../../../knowledge/features/social_import.md).
