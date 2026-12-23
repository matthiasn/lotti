---
type: Feature Module
title: Best moment of a recording
description: The one passage of a recording worth hearing again — how it is chosen in the call that summarizes the recording, checked against the spoken words, timed, stored on the recording, and swapped or taken away by the user.
resource: ../../../lib/utils/spoken_passage.dart
tags: [speech, recording, highlight, transcript, goals, relationships, daily-os]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-23T12:00:00Z }
stale_after: 2027-04-03
sources:
  - id: highlight
    resource: ../../../lib/classes/audio_highlight.dart
    title: AudioHighlight — the passage, its times and who chose it
    last_modified: 2026-12-23
  - id: passage
    resource: ../../../lib/utils/spoken_passage.dart
    title: The prompt wording, the word-for-word check and the times
    last_modified: 2026-12-23
  - id: repository
    resource: ../../../lib/logic/repositories/speech_repository.dart
    title: SpeechRepository.setBestMoment
    last_modified: 2026-12-23
  - id: keeper
    resource: ../../../lib/features/daily_os_next/services/day_recap_keeper.dart
    title: DayRecapKeeper — the audio of a day's recap
    last_modified: 2026-12-23
---

# What it is

`AudioData.highlight` holds one passage of a recording in the speaker's own
words, with where it starts and ends in the audio when that is known. The
[time tunnel](../time_tunnel.md) shows and plays it. The decision behind it is
[ADR 0209](../../../docs/adr/0209-a-recording-keeps-its-best-moment.md).

# Who chooses it

No call is made for it alone. `bestMomentPrompt` is one more field in a call
that reads the recording anyway:

| Recording | Call | Where it is saved |
|-----------|------|-------------------|
| Check-in on a goal | `GoalCheckInCompactor`, key `bestMoment` | `setBestMoment`, beside the summary |
| Check-in with a person | `PersonRecordingSummarizer`, argument `bestMoment` | `setBestMoment`, beside the summary |
| What was told about a day | `write_day_summary`, argument `bestMoment` | `DayRecapKeeper`, with the recording itself |

A summary that is saved stands whether or not its best moment does.

![Who chooses it](diagrams/best-moment-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> None
  None --> ByAgent: the summary names a passage that was spoken
  None --> ByUser: Choose a passage
  ByAgent --> ByUser: Choose a passage
  ByAgent --> NoneWanted: Remove this quote
  ByUser --> ByUser: Choose a passage
  ByUser --> NoneWanted: Remove this quote
  NoneWanted --> ByUser: Choose a passage
```

</details>

*None* is an absent `highlight`. *None wanted* is one from the user without a
quote. `setBestMoment` writes only from *None*, on the recording as it is
stored at that moment, so a choice the user made meanwhile stays.

# Word for word

`verbatimPassage` looks for the words of a quote in the text of the recording,
without regard to case and punctuation, and returns the passage as the text has
it. Words that are not there in that order give no best moment, and neither
does a passage over `spokenHighlightMaxChars`.

# Times

A recording can be transcribed again and its text edited, so times are kept
beside the text they belong to: `AudioData.transcriptTimings`, keyed by the
hash of that text. `spokenHighlight` reads them with `timedPassage`, from the
text as it stands or, when that was edited by hand, the newest transcript, and
never from an older one. A passage
that was said twice, or whose words the timed parts do not have, has no times;
it can be read and not played.

`MistralTranscriptionRepository` asks for timed segments with every transcript
and hands them on through `onSegments`. For an ordinary transcript they are
optional: missing or broken ones never cost the words. The Whisper models
behind Melious return none, whatever is asked for (tried on 2026-12-23).

# Pitfalls

- **An edit to the text of a recording leaves its best moment.** The passage
  was spoken, whatever the text says now.
- **A segment is a phrase, not a word.** A passage starts with the segment that
  holds its first word, so a few words more can be heard at either end.
- **Recordings from before this existed have none**, and nothing goes back to
  choose one. A goal's check-in gets one if its summary is written again.
