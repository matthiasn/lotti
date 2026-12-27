---
type: Feature Module
title: Videos
description: How a video is brought in, given a preview picture, played, synced and purged, and what differs from a photo.
resource: ../../../lib/features/journal/ui/widgets/entry_video_widget.dart
tags: [journal, video, media, sync]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-27T17:00:00Z }
stale_after: 2027-06-27
sources:
  - id: widget
    resource: ../../../lib/features/journal/ui/widgets/entry_video_widget.dart
    title: The video in its entry
    last_modified: 2026-12-27
  - id: import
    resource: ../../../lib/logic/video_import.dart
    title: Video import
    last_modified: 2026-12-27
  - id: facts
    resource: ../../../lib/logic/media/video_facts.dart
    title: Length and preview picture
    last_modified: 2026-12-27
---

A `JournalVideo` is an entry of its own beside photo and recording
([ADR 0229](../../../docs/adr/0229-a-video-is-an-entry-of-its-own.md)).

# Bringing one in

[`video_import.dart`](../../../lib/logic/video_import.dart) copies the file, never
reading it into memory, to `/videos/<day>/<entry id>.<type>` under a `.part` name
that is renamed when complete. The entry's id follows from the gallery's asset id,
or from the file's name, size and date, so importing it the same way again adds
nothing; from the gallery and from a file it is two entries. It
is flagged `import`, as photos are. The gallery serves phones and macOS, a file
dialog Linux and Windows, and a video can be dropped on an entry.

On Android 13 and newer the gallery opens only with `READ_MEDIA_IMAGES` **and**
`READ_MEDIA_VIDEO`, whichever of the two is asked for.

# What lies beside the file

| File | Meaning |
|------|---------|
| `<video>.jpg` | Preview picture, made on this device by `ensureVideoPoster`. Never synced |
| `<video>.local` | The video is above the server's upload limit and stays here. Never synced |

Both are derived per device, so a device that receives a video makes its own
picture the first time the video is shown. One picture is made at a time, and a
file that yields none is not tried again until the next start.

# Playing

At most one video has a player: [`OpenVideo`](../../../lib/logic/media/open_video.dart)
closes the last when another starts, and when the app or the profile closes,
because mpv's native thread must not outlive the Dart VM.

![Playing](diagrams/videos-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> Away: no file on this device
  [*] --> Preview: file is here
  Away --> Preview: the file arrives
  Preview --> Playing: tapped
  Playing --> Paused: tapped, folded away, covered, or a recording starts
  Paused --> Playing: tapped
  Playing --> Preview: another video starts
  Paused --> Preview: another video starts
  Playing --> Failed: no picture was ever decoded
  Failed --> Playing: tapped again
```

</details>

- **Hidden means paused.** `TickerMode` is off while an entry is folded away or an
  opaque page covers it. The full-screen page is not opaque for that reason, and
  both draw from one native texture.
- **mpv reports faults it plays past.** Only a video that never had a width failed.
- **On Linux mpv is told not to turn the picture**, and `TurnedVideo` does, from
  `demux-rotation`. In software mpv otherwise aborts the whole app.
- **The directory and file name arrive by sync.** A path outside the documents
  directory is neither read nor written beside.

# Sync and purge

A video travels as photos do
([one decision, two places](../sync/send-path.md#media-attachments-one-decision-two-places)).
`fitsServer` asks the server for its limit before an upload. A larger video gets the
`.local` marker and only its entry is sent. Deep backfill lists no size for a
marked file, so no device asks for it in vain. A purge deletes the video, its
picture, its marker and its JSON.

# Where it shows

The Logbook and its type filter, linked entries, the Day page, the timelines of
events and people, and check-ins. Not in the [time tunnel](../time_tunnel.md), and in no
agent's context.
