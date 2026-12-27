# ADR 0229: A Video Is an Entry of Its Own

- Status: Proposed
- Date: 2026-12-27
- Concepts: [Videos](../../knowledge/features/journal/videos.md)

## Context

Photos and voice recordings are entries. Videos could not be kept at all. They
are needed for their own sake, and for posts brought in from social networks.

## Decision

1. **A video is a `JournalEntity` variant, `journalVideo`**, beside photo and
   recording. Its file lies in `/videos/<day>/` and never changes.
2. **`media_kit`, already the audio player, plays it.** `media_kit_libs_video`
   replaces `media_kit_libs_audio`. The controls are Lotti's own, because the
   package's need `flutter/material` ancestors the app does not have.
3. **Each device makes its own preview picture** from the file and keeps it
   beside it. It is neither synced nor part of the entry.
4. **A video syncs like a photo.** One above the server's upload limit stays
   on its device, its entry says so, and the other devices are not offered the
   file.
5. **On Linux the app turns a turned picture, not mpv.** Drawing in software,
   mpv aborts the process on a video whose file says it is turned, as a
   phone's upright recordings do.
6. **No AI reads videos.** They appear in no agent context.

## Consequences

- A build before this one cannot read a `journalVideo` and keeps nothing of it
  until it is updated.
- The app download grows by the video decoders.
- A long video from a phone's camera is often above the limit. Sending such
  files in pieces would lift that and needs a decision of its own.
