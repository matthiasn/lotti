---
type: Feature Module
title: Speech dictionary
description: One synced entry per term, limited to categories, carrying the spellings it is misheard as — how it reaches transcription, how a speech-to-text transcript is corrected against it in the summary call, and how the categories' old lists were carried over.
resource: ../../../lib/features/speech_dictionary
tags: [speech, dictionary, transcription, correction, whisper, sync, migration]
status: draft
generated: { by: claude-code/opus-5.5, at: 2026-11-01T12:00:00Z }
stale_after: 2027-01-31
sources:
  - id: entity
    resource: ../../../lib/classes/entity_definitions.dart
    title: EntityDefinition.speechDictionaryEntry
    last_modified: 2026-10-06
  - id: terms
    resource: ../../../lib/features/speech_dictionary/domain/speech_dictionary_terms.dart
    title: Term identity, scope and misheard forms
    last_modified: 2026-10-06
  - id: repository
    resource: ../../../lib/features/speech_dictionary/repository/speech_dictionary_repository.dart
    title: SpeechDictionaryRepository
    last_modified: 2026-10-06
  - id: migration
    resource: ../../../lib/features/speech_dictionary/services/speech_dictionary_migration.dart
    title: SpeechDictionaryMigration
    last_modified: 2026-10-06
  - id: gate
    resource: ../../../lib/database/database_definitions.dart
    title: JournalDb definition recency gate
    last_modified: 2026-10-06
  - id: recording-tool
    resource: ../../../lib/features/ai/skills/recording_summary_tool.dart
    title: publish_recording_summary
    last_modified: 2026-10-06
  - id: runner
    resource: ../../../lib/features/ai/services/skill_inference_runner_recording.dart
    title: Audio summary and the corrected transcript text
    last_modified: 2026-10-06
  - id: route
    resource: ../../../lib/features/ai/util/speech_to_text_route.dart
    title: routesToSpeechToText
    last_modified: 2026-10-06
  - id: sync-spec
    resource: ../../../specs/tla/SpeechDictionarySync.tla
    title: SpeechDictionarySync TLA+ model
    last_modified: 2026-10-06
  - id: run-spec
    resource: ../../../specs/tla/TranscriptionRun.tla
    title: TranscriptionRun TLA+ model
    last_modified: 2026-10-06
  - id: list-page
    resource: ../../../lib/features/speech_dictionary/ui/pages/speech_dictionary_list_page.dart
    title: The settings list and the add page URL it seeds from the search
    last_modified: 2026-10-07
---

# One entry per term

The dictionary is `EntityDefinition.speechDictionaryEntry`: a term, the
categories it is limited to (`categoryIds`; null or empty means every
category), the spellings it is known to come out as (`misheardAs`), and a
`deletedAt` tombstone. It lives in the journal database's
`speech_dictionary_entries` table and replicates as a whole document through
`SyncMessage.entityDefinition`, like every definition.

**The id is the term.** `speechDictionaryEntryId` derives a v5 UUID from the
normalized term (trimmed, inner whitespace collapsed, lower-cased), so adding
the same word twice — on one device, on two, or by two migrations — writes
one entry. A respelling that only changes case keeps the entry; any other
respelling is another term, and the editor deletes the old one.

A term reaches a recording when it applies to all categories, or to the
recording's category — its own, else its linked task's
(`PromptBuilderHelper.getSpeechDictionaryEntries`). A recording without a
category gets only the global terms. The category filter exists so niche
vocabulary does not "correct" unrelated transcripts.

**The category's people lead the terms.** `withCategoryPeople` puts the names
and nicknames of the people filed in the recording's category
(`categoryPeopleNames`) ahead of its entries, on both paths that build a
category's terms: the skill path above, and dictation and its correction
(`AudioTranscriptionService`). The names therefore reach the request the
route takes — Mistral's `context_bias`, the chat prompt's dictionary block
for contextual Voxtral and other multimodal models, the vocabulary `prompt` —
and the correction that follows a speech-to-text engine, so a family
category's names are corrected in a Whisper transcript even when the category
has no entries of its own. They lead because providers keep only the first
100 terms. A private or deleted person contributes nothing, as the terms
leave the device with the recording, and people that cannot be read add
nothing rather than costing the dictionary. A name is never stored as an
entry, so a correction to one is applied but not learned.

![One entry per term](diagrams/dictionary-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Live"]}
  [*] --> Live: added, or migrated at the epoch stamp
  Live --> Live: categories or misheard spellings edited, a form learned
  Live --> Deleted: deleted (tombstone, kept)
  Deleted --> Live: the same term added again
```

</details>

## Receiving an entry

`JournalDb.upsertSpeechDictionaryEntry` uses the definitions' recency gate
([definition clocks](../sync/definition-clocks.md)): a dominating clock wins,
and concurrent copies are settled by `updatedAt` and then by canonical
content, so devices that receive them in opposite orders keep the same one.
Exact ties are not rare here — every device migrates a legacy term at the same
fixed stamp. The migration's ordering rules are model-checked in
[`SpeechDictionarySync`](../../../specs/tla/README.md); the clocks, and the
sequence-log repair a lost version now gets like every definition, in
`DefinitionClocks`.

**Concurrent edits of one term are last-writer-wins.** One device limiting a
term to a category and another adding a misheard spelling at the same moment
keep one of the two edits. Learning a spelling is such an edit, so it can
overwrite a category change made elsewhere within the same sync window.

# The categories' lists, carried over

`CategoryDefinition.speechDictionary` is no longer written or read for
transcription. `SpeechDictionaryMigration` runs at every start: it turns each
term of every live category's list — private categories included, whatever
the privacy toggle shows — into one entry limited to all the categories
holding it (`legacySpeechDictionaryEntries`), and writes those
**the device holds no entry for** — live or deleted — at the epoch stamp,
through `PersistenceLogic.seedEntityDefinition`.

Each of those choices is a switch in the model, with the counterexample it
prevents:

- **Absent only.** Never merging into an entry it holds means a later run
  cannot widen a term the user limited or bring back one they deleted.
- **Epoch stamp.** Any user edit outranks a migrated entry, however late
  another device migrates.
- **Seeded, not edited.** The local-edit path re-stamps a refused write past
  the stored copy; a seeded write is simply refused, so an entry that arrived
  from another device in between wins.

The lists stay on the categories, so a device that migrates later still finds
them. Two devices holding different lists write different entries at the same
stamp; the content order picks one, and a category only the losing device had
seen drops out of that term — the migration is a one-time carry-over, not a
merge.

# Correcting a speech-to-text transcript

A speech-to-text engine (Whisper and its kin, `routesToSpeechToText`) returns
what it heard; the dictionary reaches it only as a vocabulary hint, which
not every engine honours. A multimodal model reads the dictionary and the
recording's context in its own prompt and spells them as given. So the
correction belongs to the first only.

![Correcting a speech-to-text transcript](diagrams/dictionary-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["A"]}
  T["runTranscription"] --> F{"a summary follows?<br/>_audioSummaryFollowUp"}
  F -->|no| W["save transcript and text"]
  F -->|yes| S{"speech-to-text route?"}
  S -->|no| W2["save transcript and text"] --> Sum["summary call"]
  S -->|yes| H["save transcript and raw text"] --> SumC["summary call with<br/>dictionary + corrections"]
  SumC --> A["apply corrections in code,<br/>learn misheard spellings"]
  A --> Fill["_writeTranscriptText:<br/>corrected text, unless edited since"]
  SumC -->|failed or skipped| Raw["raw text stays<br/>(an empty text gets it)"]
```

</details>

A summary follows every transcription on a speech-to-text engine — either
transcription skill, whether the user asked for it or an automation ran it,
whatever the recording belongs to: recognizing speech with such an engine
*is* this composite step. A multimodal transcription chains one only when the
run was automated and the profile automates the audio summary — the consent
rules of [execution paths](../ai/execution-paths.md#audio-summaries).

**One call, two jobs.** The audio summary publishes through
`publish_recording_summary`: the three summary tiers plus `corrections`, each
the misheard words, the term, and an exact quote locating the occurrence. The
model returns edits rather than a rewritten transcript — retyping a long
transcript costs as many output tokens as it has words, and a model asked to
return one may quietly shorten it. `applyRecordingCorrections` applies only
what a check in code accepts (`applyTranscriptNameCorrections`): the
replacement is a listed term, the occurrence is the quoted one, and a
lower-case phrase is accepted only when the term is known to be misheard that
way. Misheard spellings are hints the model weighs against the context — the
word may be the one the speaker meant — and are never replaced blindly.

Applied corrections are learned: each `from` joins its term's `misheardAs`,
newest kept, capped at `kMaxMisheardForms`. The prompt lists them back on the
next recording.

**The raw text first, the correction after.** The transcript's own write
sets the recording's raw text, so the reader has the words while the summary
runs ([ADR 0168](../../../docs/adr/0168-a-stopped-recording-shows-its-words-at-once.md),
amending ADR 0124's held text). The corrected text then replaces it through
`_writeTranscriptText` — guarded on the version it re-read, and skipped when
the text is no longer what the transcript's write left, so an edit made
meanwhile wins. A failed or skipped summary leaves the raw text.
`TranscriptionRun`'s `Held` configuration models this phase (`RawFirst`,
`TextBeforeSummary`). The summary itself is an `AiResponseEntry` of its own,
linked from the recording. A recording left with a transcript and no text (a
run from before ADR 0168 that the app stopped mid-step) is offered for its
summary by [inference backfill](../ai/inference-backfill.md), and that run
fills the text.

## What the summary sees

The summary prompt is bounded by the recording, not by what it belongs to:
this recording's text; its subject's header and current report — a task's
title, language and report, a person's name and relationship briefing, a
goal's statement and its report for the active spec, a project's or event's
title and report (`RecordingContextResolver`); and the dictionary entries that
reach the recording, plus the names a check-in expects. Never the subject's
log — every other recording's transcript is in it — nor a task's linked
tasks, which grow without limit. A recording that belongs to nothing is
corrected against the dictionary alone and summarized on its own.

## Words handed straight back

Daily OS capture, onboarding and chat voice input transcribe through
`AudioTranscriptionService` and take the words back rather than leaving them
on a recording, so the summary above never runs for them. Dictation into a
goal's or a person's chat, and a goal's charter sheet, also gets the model
correction: `subjectDictationProvider` corrects a speech-to-text engine's
words on the subject profile's post-processing model, like their check-ins. They get the
dictionary there: its entries as the engine's vocabulary hint, the names of
the user's categories ahead of them, a correction of
each chunk by sound and spelling, and — for a Daily OS capture heard by a
speech-to-text engine — the same quoted-edit correction as a model call of
its own, before the capture is stored or shown. See
[batch transcription](../ai/batch-transcription.md#the-speech-dictionary).

# Editing

*Settings → Definitions → Speech dictionary* lists the terms with where each
applies, searchable by term and by misheard spelling. While private entries
are hidden, a term limited only to private categories is hidden with them,
and private categories drop out of every term's scope; transcription still
reads every entry, since a recording in a private category is private itself. An entry's page edits
the term, its categories and its misheard spellings. Both ways into the add
page from the list — the create button and the "Add …" action under an
unmatched search — seed the term with the trimmed search query, carried as
the `term` query parameter of `/settings/speech-dictionary/create`
(`speechDictionaryCreateUrl` in
[speech_dictionary_list_page.dart](../../../lib/features/speech_dictionary/ui/pages/speech_dictionary_list_page.dart));
the shared list shell hands every create button the current query. The
editor's *Add to Dictionary* on a text selection adds the selected word
limited to the entry's category, widens a term limited elsewhere to it, and
without a category adds it for all.

# Related

* [Speech overview](overview.md) — recording, playback, and where transcription
  is handed over.
* [AI execution paths](../ai/execution-paths.md) — the transcription run, its
  consent gates and the audio summary.
* [Entity definitions](../../domain/entity-definitions.md) — the union the
  entry belongs to.
* [ADR 0124](../../../docs/adr/0124-speech-dictionary-entity-and-composite-correction.md)
  — why the dictionary left the categories and why correction rides on the
  summary call.
