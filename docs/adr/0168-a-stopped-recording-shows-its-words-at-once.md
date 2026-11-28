# ADR 0168: A Stopped Recording Is Committed at Stop, and Its Raw Transcript Shows Before the Summary

- Status: Accepted
- Date: 2026-11-28
- Amends: [ADR 0124](./0124-speech-dictionary-entity-and-composite-correction.md) (the held transcript)
- Concepts: [Recording UI](../../knowledge/features/speech/recording-ui.md), [Speech dictionary](../../knowledge/features/speech/dictionary.md), [AI execution paths](../../knowledge/features/ai/execution-paths.md)

## Context

Two waits stood between Stop and the first word on screen.

- **The receipt.** Stop replaced the recording strip with a five-second card
  (*Saved · 0:42*, **Undo**, **Open**), and nothing ran until it went: the
  take's transcription was held back so an Undo never paid for inference.
  The card was taller than the strip and inset above the safe area, so the
  shell padded the page by more than the strip had. On a task page, whose
  sticky action bar draws the take itself, the bar was pushed up as Stop
  flew back into the mic, and dropped back five seconds later. The strip's
  *saving* placeholder did the same for the moment of the save, under a bar
  that had shown no strip at all.
- **The held transcript.** ADR 0124 held a speech-to-text engine's transcript
  out of the recording's text until the summary call had corrected it, so
  the text "appeared once". On a slow connection the summary call is the
  long one, and the reader saw nothing until both were back.

## Decision

- **Stop commits the take.** It is saved, its caller hears the id, and its
  automatic prompts start at once. There is no receipt, no Undo and no
  deferred commit (`RecordingReceiptController`, `deferAutomation`,
  `commitAutomation` and `dropAutomation` are gone). A take is deleted the
  way any entry is.
- **The strip's place is held only where the strip was showing.** A take
  drawn by its home's action bar or by a check-in sets no saving state.
- **The raw transcript is written at once.** The transcript's own write sets
  the recording's text, as for every other engine. The summary's corrections
  then replace that text — only while it is still what that write left, so
  an edit made during the transcription or the summary wins. A failed or
  skipped summary leaves the raw text; it fills a text only when it is still
  empty (a run from before this change that never finished).
- **A consumer that keeps the words waits for the run, not the first text.**
  A person check-in's `CheckInTranscriptionService.transcribe` sorts and caches
  the transcript, so it answers once its own `runTranscription` returns —
  after the correction — and reads the text back then.
- **The summary stays its own entry.** It is saved as an `AiResponseEntry`
  linked from the recording, as before, and shows when it lands.

## Consequences

- The page under a task's action bar no longer moves at Stop.
- A recording's words show as soon as the engine returns; a dictionary term
  the engine misheard can change in place a moment later, when the
  correction lands.
- An accidental take costs a transcription before the user can delete it.
- `specs/tla/TranscriptionRun.tla` gains `RawFirst` and `TextBeforeSummary`;
  `NoLostEdit` and `HeldTextLands` hold with it, and `RawFirst = FALSE`
  fails `TextBeforeSummary` in five states.
