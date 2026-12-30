---
type: Feature Module
title: Shared batch audio transcription
description: Audio model discovery, streaming transcription, the speech dictionary hint and correction proposals, and usage attribution for agent voice input, onboarding and Daily OS processing.
resource: ../../../lib/features/ai/services/audio_transcription_service.dart
tags: [ai, transcription, audio, attribution]
status: stable
generated: { by: claude-code/sonnet-5.6, at: 2026-12-25T13:46:33Z }
stale_after: 2027-03-13
sources:
  - id: service
    resource: ../../../lib/features/ai/services/audio_transcription_service.dart
    title: AudioTranscriptionService
    last_modified: 2026-12-23
  - id: daily-os-correction
    resource: ../../../lib/features/daily_os_next/state/daily_os_inference_providers.dart
    title: The Daily OS capture's correction model and proposeHeardCorrections
    last_modified: 2026-12-22
  - id: provider
    resource: ../../../lib/features/ai/repository/cloud_inference_repository.dart
    title: Audio inference routing
    last_modified: 2026-12-23
---

# Ownership

`AudioTranscriptionService` transcribes an existing local file through configured
AI providers. It is shared by [agent voice input](../agents/chat-input-and-reasoning.md)
and Daily OS outbox processing. It does not record audio, persist journal
transcripts, or own a chat session. `audioTranscriptionServiceProvider` supplies
the service through Riverpod.

# Request flow

![Request flow](diagrams/batch-transcription-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Caller as Recorder or Daily OS
  participant Service as AudioTranscriptionService
  participant Config as AiConfigRepository
  participant Usage as AiInteractionCapture
  participant Provider as CloudInferenceRepository
  Caller->>Service: transcribeStream / transcribe(file, optional target/session)
  alt No explicit target
    Service->>Config: load configured models and providers
    Config-->>Service: model and provider configs
  end
  Service->>Usage: capture attributed interaction when registered
  Service->>Provider: generateWithAudio
  Provider-->>Service: text chunks or failure
  Service-->>Caller: transcript chunks or typed failure
```

</details>

An explicit model/provider target bypasses discovery. Scoped query dictation
supplies one using its [category-default routing
contract](../agents/query-chat.md). Goal and person dictation supply the
subject's transcription profile (`subjectDictationProvider`), and the day
planner chat, the companion chat and goal setup supply the Settings default
(`settingsDefaultDictationTargetProvider`); neither falls back to discovery.
Other callers retain their existing target or discovery behavior. Otherwise
discovery
loads models and providers, keeps audio-capable models, excludes Mistral
realtime-only models, and excludes unavailable embedded speech models. The
selection order is available embedded models, Mistral chat/transcription/batch
candidates, then Melious Whisper/transcription/chat candidates, then the Gemini
fallback match or first remaining model. Provider-specific routing stays in
[provider routing](provider-routing.md).

The file is encoded and submitted with the batch transcription prompt. The
service yields provider text chunks; `transcribe` joins them for callers that
need one string. A provider that says when each part was spoken hands that on
through `onSegments`; for what it is used see
[Best moment](../speech/best-moment.md#times). A successful request containing no non-whitespace transcript
is treated as a transcription failure.

# The speech dictionary

These callers take the words back instead of leaving them on a recording, so
the runner's [post-processing](execution-paths.md#audio-summaries) never sees
them; the speech dictionary reaches them here instead:

- **A vocabulary hint where the engine takes one.** The caller's `knownTerms`,
  then
  the names of the user's categories — every live, active one that is not
  private, as a private name is never sent to an engine — lead the
  [speech dictionary](../speech/dictionary.md) entries that reach
  `dictionaryCategoryId` (with none, the entries that apply to every
  category), and the merged list goes to the engine as `speechDictionaryTerms`.
  With a category, those entries are themselves led by the names and nicknames
  of the people filed there, private and deleted people left out
  (`withCategoryPeople`); they count as entries for the sound and model
  proposals too. Embedded sherpa and TinyASR, Whisper, local Voxtral and oMLX transcription
  routes get no hint; for them the terms only feed the proposals. The names lead
  so a provider's cap on the hint
  (Mistral and Melious keep 100 terms) never drops one: a category is the
  word spoken to the app most ("overdue in Lotti") and no engine knows it.
  Category-scoped dictionary entries reach a caller only through
  `dictionaryCategoryId`; a query chat's category is not threaded through
  yet. An unreadable dictionary or category list gives no terms, never a
  failed request.
- **The words stream as heard.** `transcribeStream` changes nothing. What may
  be misheard is asked for afterwards with `proposeCorrections`, and only the
  user applies it
  ([the life of a correction](../speech/dictionary.md#the-life-of-a-correction)).
- **Proposals by sound and spelling.** The whole transcript is compared with
  the same terms (`proposeTermCorrections`). Free and local, so chat drafts
  get them with no extra latency.
- **A model's proposals where the caller names one.** With a `target`,
  `proposeCorrections` also asks that tool-capable model, in one
  `report_transcript_corrections` call (the only tool offered, and pinned except
  for DeepSeek models), for quoted corrections against the entries; code keeps
  the ones it can place (`proposeRecordingCorrections`).
  Its spend is captured like the transcription's and, given the
  transcription's `attributionSession`, into the same work: the same
  attribution, task and category, finalized with the transcript rather than
  on its own. An empty text proposes nothing; with no entry or a failed call,
  only the sound and spelling proposals remain.
  `subjectDictationProvider` and the Daily OS capture pipeline name one.
  `proposeHeardCorrections` runs on the planner profile's audio
  post-processing route (`dailyOsTranscriptCorrectionTargetProvider` — its
  slot, else its thinking model, when it can call tools and resolves here),
  for words a speech-to-text engine heard, when the outbox attaches a
  capture's transcript to its recording. Without the
  profile's transcription slot the route discovery chose is read back
  (`discoverTarget`, deterministic for one configuration) to decide that. A
  multimodal model spelled the terms as given; its words are left alone.

# Attribution and errors

When `AiInteractionCapture` is registered, it records audio-transcription work
with provider/model, text, usage, and available impact evidence. A caller may
supply an existing attribution session and control failure terminalization;
success is terminalized here only when the service owns the session. A
supplied session's task and category are stamped on every event recorded into
it, so the call counts toward the task the work belongs to.

`AttributedTranscriptionException` distinguishes a recorded provider failure
from an uncertain attribution-publication outcome. Callers can therefore avoid
terminalizing the same attributed failure twice. Without capture, provider
failures retain their underlying exception/state-error behavior. See
[AI work attribution](attribution.md) for the ledger contract.

# Invariants

- Discovery does not select realtime-only Mistral models for batch requests.
- The speech dictionary improves the words and never costs them: an unreadable
  dictionary, a missing correction model or a failed call never fails the
  request; the proposals fall back to whatever sound and spelling can still
  find.
- Explicit targets do not silently fall back to another model.
- Transcription yields text; source persistence and timed transcript alignment
  are responsibilities outside this service.
