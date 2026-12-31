---
type: Feature Module
title: Embedded speech recognition
description: Device-local sherpa-onnx and TinyASR model installation, background decoding, cancellation, and native packaging.
resource: ../../../lib/features/ai/speech
tags: [ai, speech, asr, sherpa, tinyasr, onnx, offline]
status: stable
generated: { by: claude-code/opus-5.6, at: 2026-12-31T09:28:00Z }
stale_after: 2027-03-30
sources:
  - id: models
    resource: ../../../lib/features/ai/speech/sherpa_model_repository.dart
    title: Pinned model artifacts and device-local installation
    last_modified: 2026-10-30
  - id: catalog
    resource: ../../../lib/features/ai/speech/sherpa_model_catalog.dart
    title: Multilingual export manifest and native artifact roles
    last_modified: 2026-10-30
  - id: availability
    resource: ../../../lib/features/ai/speech/installed_speech_models_provider.dart
    title: Verified device availability and selectable model projection
    last_modified: 2026-12-30
  - id: worker
    resource: ../../../lib/features/ai/speech/sherpa_worker.dart
    title: Isolate protocol and native recognition
    last_modified: 2026-09-06
  - id: adapter
    resource: ../../../lib/features/ai/speech/sherpa_transcription_repository.dart
    title: Transcription stream adapter
    last_modified: 2026-09-06
  - id: downloads
    resource: ../../../lib/features/ai/ui/settings/widgets/sherpa_models_section.dart
    title: Explicit model download controls
    last_modified: 2026-10-06
  - id: pinned-files
    resource: ../../../lib/features/ai/model_files/pinned_model_files.dart
    title: Pinned model downloads, verification and the verification cache
    last_modified: 2026-10-30
  - id: shared-models
    resource: ../../../lib/features/ai/speech/speech_model_repository.dart
    title: Model installation shared by the embedded engines
    last_modified: 2026-12-30
  - id: shared-worker
    resource: ../../../lib/features/ai/speech/speech_worker.dart
    title: Isolate protocol shared by the embedded engines
    last_modified: 2026-12-30
  - id: shared-adapter
    resource: ../../../lib/features/ai/speech/embedded_transcription_repository.dart
    title: Transcription stream shared by the embedded engines
    last_modified: 2026-12-30
  - id: tinyasr-model
    resource: ../../../lib/features/ai/speech/tiny_asr_model.dart
    title: Pinned TinyASR model files
    last_modified: 2026-12-30
  - id: tinyasr-languages
    resource: ../../../lib/features/ai/speech/tiny_asr_languages_part.dart
    title: TinyASR languages and the pack each comes from
    last_modified: 2026-12-31
  - id: tinyasr-pauses
    resource: ../../../lib/features/ai/speech/tiny_asr_pauses.dart
    title: Shorter pauses for packs that hear no sentence end
    last_modified: 2026-12-31
  - id: tinyasr-worker
    resource: ../../../lib/features/ai/speech/tiny_asr_worker.dart
    title: TinyASR recognition of a recording
    last_modified: 2026-12-30
  - id: tinyasr-live
    resource: ../../../lib/features/ai/speech/tiny_asr_follower.dart
    title: TinyASR recognition while speaking
    last_modified: 2026-12-30
  - id: tinyasr-build
    resource: ../../../third_party/tinyasr/hook/build.dart
    title: TinyASR engine compilation
    last_modified: 2026-12-30
  - id: linux-build
    resource: ../../../linux/CMakeLists.txt
    title: Shared native runtime packaging
    last_modified: 2026-11-20
---

# Two engines, one flow

Two provider types run speech recognition inside the app
(`InferenceProviderType.isEmbedded`):

| | sherpa-onnx (`sherpa`) | TinyASR (`tinyAsr`) |
|---|---|---|
| Models | 22 multilingual exports to choose from | One per language, 78 in all: 33 to 43 MB in three files |
| Language | Detected by the model | The model's own, whatever is spoken |
| Recording | Whole waveform in memory, windows of at most 28 s | Read from disk 10 s at a time |
| Paragraphs | None | Set by the engine |
| Native code | Prebuilt packages | Rust, compiled by a build hook |

They share model installation (`SpeechModelRepository`), the isolate protocol
(`runSpeechWorker`) and the transcription stream
(`EmbeddedTranscriptionRepository`). Each brings its models, its folder and its
worker entry point. A model id is unique across the engines, because
`installedSpeechModelIdsProvider` holds the ids of both in one set.

Sections below that name sherpa describe sherpa alone. What is particular to
TinyASR is under [TinyASR](#tinyasr).

# Installation and configuration

`InferenceProviderType.sherpa` is an embedded ASR provider. It requires neither
an API key nor a server URL. Its catalog contains 22 multilingual INT8 exports:
eight Whisper variants (Large v3, Turbo, Medium, Small, Base, Tiny, Large v2 and
Large v1), Parakeet TDT v3, SenseVoice, two Dolphin sizes, three Omnilingual
variants, FireRed ASR2 and ASR2 CTC, bilingual and trilingual Paraformer, WeNet
Cantonese/Chinese/English, Qwen3 ASR and FunASR Nano. Single-language exports are
excluded. The catalog is the source for both download manifests and known model
configurations; each entry identifies its publisher, recognizer architecture,
artifact roles, pinned revision, sizes and SHA-256 checksums.

Model files are downloaded only after the user presses Download. Search reuses
`AiSettingsSearchBar`, also used by Melious, and matches model identity, family,
publisher and declared language metadata. A single family dropdown narrows the
catalog, with a result count and localized empty state. Filtering preserves row
state; busy operations and errors remain visible even when the query excludes
them. Short language sets are shown explicitly. Model and family names are
upstream product metadata; surrounding controls are localized. Sherpa appears in
both the first-run and full provider pickers without a desktop-only restriction.

The model section groups compact download actions beside model identity and
localized download size/language metadata. Actions wrap below the metadata on
narrow screens. Installation shows a named progress bar and percentage; removal
has its own busy action. Downloaded status describes device files, while inference
profiles select the model to use.

![Installation and configuration](diagrams/embedded-speech-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Installing"]}
  [*] --> Idle
  Idle --> Installing: download
  Installing --> Idle: success or error
  Idle --> Removing: remove local files
  Removing --> Idle: success or error
  Idle --> Configuring: retry configuration
  Configuring --> Idle: success or error
```

</details>

While an operation runs, that model's other actions are disabled. A failed
removal preserves any outstanding configuration error and its retry action.

Text, image-input, and multi-turn chat calls reject this ASR-only provider
before constructing an HTTP client, including when stale configuration carries
an old server URL.

Configuration rows sync normally; downloaded files do not. Files live below
application support in `sherpa_models/<model>/<revision>/`. Downloading,
verification and the verification cache below are `PinnedModelFiles`, which
the on-device embedding model uses too; sherpa supplies its catalog and folder. The manifest pins
Hugging Face revisions, byte lengths, and SHA-256 digests. Unknown model ids
cannot become paths or download URLs. Installation verifies every artifact's
checksum. Readiness checks cache verification in memory against each file's size,
modification time and change time; unchanged files need only a metadata probe.
Concurrent cold probes share verification, and a successful installation seeds
the cache without reading the published weights again. Changed files are hashed
again, missing files are unavailable, and install/remove invalidate cached
verification. A fresh process verifies existing files once. This cache avoids
repeated gigabyte-scale reads during settings, discovery and transcription; it
is not protection against modifications that preserve all cached metadata. Availability probes treat unknown synced
ids as unavailable; explicit installation rejects them.

![Installation and configuration](diagrams/embedded-speech-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Installed"]}
  [*] --> Missing
  Missing --> Downloading: explicit download
  Downloading --> Installed: every artifact verified
  Downloading --> Missing: failure or interrupted stream
  Installed --> Missing: remove device files
  Installed --> Downloading: corrupted artifact is repaired
```

</details>

Downloads stream into `.part` files, verify size and digest, then rename into
place. Concurrent requests for the same model share one download, and a caller
that joins one hears its progress from where it is. A download that waits too
long for the server's answer or its next bytes is aborted and fails, so it can
be tried again. Partial files
are deleted on failure; valid completed artifacts can be reused on retry.
Removing files preserves synced model configurations and profile references.
Provider creation and startup backfill never seed sherpa catalog rows. A model
configuration is created after a verified download, preserving existing synced
identities. Already-installed files without a configuration offer Add model,
which restores the provider association without downloading again. Sherpa's
installed section has no manual model-add or configuration-only delete action;
local file removal remains in the catalog.

Provider cards, detail headers, installed sections, the Models tab and model
selection all use verified device availability. The on-demand skill picker asks
for it only when a slot-capable candidate routes through an embedded provider
(`needsSpeechModelAvailability`), so a text or image skill never waits on the
first-per-process verification hash. Provider identity must be
resolved before admitting a saved row, including while streams load in either
order. Raw configurations remain available for profile reference mapping and
sync; a missing local assignment is displayed as unavailable without deleting
its stored ID. Counts and candidates refresh after downloads and removals. Both operations also republish changed sync-node
capabilities without requiring an app restart. A failed broadcast does not undo
the successful local file operation. If model configuration persistence fails
after installation, the row retains its downloaded state and shows a separate
configuration error. Retry saves only the missing configuration, reusing verified
files and preserving existing model identities and edits. During retry, the Retry
button stays busy and removal is disabled; deletion remains available afterward.
Removing a model during its download is rejected.

# Runtime flow

![Runtime flow](diagrams/embedded-speech-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Worker"]}
  Request[Selected embedded model] --> Installed{Verified files on this device?}
  Installed -->|No| Error[Fail without downloading or changing provider]
  Installed -->|Yes| Format{WAV input?}
  Format -->|No| Convert[Existing native M4A decoder]
  Format -->|Yes| Scratch[Temporary WAV]
  Convert --> Scratch
  Scratch --> Worker[Worker isolate loads the engine]
  Worker --> Window[Next stretch of the recording]
  Window --> Decode[Native recognition]
  Decode --> Chunk[Chat-compatible text chunk, no invented token usage]
  Chunk --> More{Consumer requests more?}
  More -->|Yes| Window
  More -->|Complete or cancelled| Free[Free stream and recognizer, exit isolate]
  Free --> Cleanup[Delete temporary WAV]
```

</details>

The archived source remains unchanged. Each request owns its worker and native
recognizer. In sherpa, long recordings are covered by contiguous windows with no omitted
or duplicated samples. For non-final windows the boundary prefers the quietest
100 ms region in the final five seconds. This reduces mid-word cuts; it is not
a voice activity detector. The decoded waveform still occupies memory for the
whole recording.

Native decoding is synchronous inside the worker, never on Flutter's UI isolate.
The consumer requests one segment at a time. Cancellation sends a stop command;
the active segment finishes before native resources are freed. The caller waits
for worker exit before deleting the WAV. Force-killing the isolate would leak
native allocations. Empty results and worker failures propagate as errors.

The adapter transcribes rather than translates. The native configuration is
built from the catalog's artifact roles. NeMo transducers declare their model
type explicitly; Qwen3 ASR and FunASR Nano use tokenizer directories rather than
a tokens file. Nested tokenizer artifacts retain their upstream relative paths.
Qwen3 ASR allows up to 512 output tokens in a 1024-token total sequence per
window. The adapter does not currently supply task context or speech-dictionary
hotwords. It emits text with no fabricated token usage or cloud charges.

Families that require an explicitly selected spoken language (Canary and Cohere
Transcribe) are not in this automatic-recognition catalog. Adding them requires
a persisted language control and propagation to each recognition request; an
English default must not masquerade as multilingual automatic detection.

# Selection and sync

Installed sherpa models precede HTTP providers in automatic transcription
selection; model names break ties. Uninstalled models are excluded from direct
fallback and capture discovery. Explicit profile targets remain explicit: a
missing local model fails instead of sending the recording elsewhere.

TinyASR is the last resort among the user's own models: any other goes first,
since it would write down speech in another language as words of its own. Among
several TinyASR languages the one its seeded profile names is taken. Only the
Lotti account's model comes after it, so signing in does not start sending
recordings off the device. Chosen in a profile, it is used like any other model.

Both engines count as local for profile locality and remain available on mobile.
The sync-node probe advertises `NodeCapability.sherpa` and
`NodeCapability.tinyAsr` only after finding at least one verified local model of
that engine. A capability identifies a runner, not proof that
every model in an incoming profile has been downloaded on that node.

# TinyASR

[TinyASR](https://github.com/dkaraush/tinyasr) is Telegram's recognizer, vendored
in `third_party/tinyasr`. Its provider page, `TinyAsrModelSection`, lists one
download per language in the same `SpeechModelDownloadTile` as sherpa's catalog
rows, with the device's language first. A download holds three gzipped files: the
recognizer, a voice activity detector, and a model that places paragraph breaks.
They stay compressed on disk and are unpacked in memory for each recording.

[Onboarding](../onboarding.md) offers it too, with the download in the place of
a key. Saving the provider seeds a TinyASR profile that transcribes
automatically and does
[nothing else](profile-resolution.md#speech-only-profiles). Both downloads share
`speech_model_setup.dart` for the model row and for telling paired devices.

## Languages

The engine takes one language per recognition and never guesses it, so **each
language is a model of its own** and a profile picks the language by picking the
model. `tinyAsrModels` lists them: `tag` is the BCP 47 tag names are shown for,
`code` the engine's own spelling, which has to match the file exactly
(`ku-Sorani`, `no-Bokmål`, `sr_latn`). English keeps the id `tinyasr` it had when
it was the only one; the others are `tinyasr-<tag>`.

Upstream ships packs of up to seven languages. Each model keeps its own copy of
the files, so removing one never breaks another, but `PinnedModelFiles` copies a
file that another model already has instead of downloading it again. Spanish
after English costs disk space and no download.

The seeded profile names English. `useTinyAsrLanguage` points it at the first
language downloaded, as long as the one it names was never downloaded anywhere.
Onboarding, where the user says what they speak, replaces the language outright.
Slots that name another provider's model are never touched.

Removing a language keeps its synced model row, so the profile would go on
naming it. `leaveRemovedTinyAsrLanguage` moves the profile to a language this
device has and has a model row for. It writes the removal to `SettingsDb` first and forgets it once
the profile is settled, so a removal that left no language, or could not move
the profile, is made good by the next download. A language that is only missing here stays, because another device
may be using it.

Two things differ between packs:

- **Sentence ends.** Only the English and Russian packs can hear whether a pause
  ends a sentence (`TinyAsrPack.hearsSentenceEnds`). The others read on through
  it, and after a pause of one to three seconds they can leave out whole
  sentences with no sign of it. `TinyAsrPauses` therefore shortens pauses to
  320 ms for them before the engine hears them. After about half a minute of
  background noise it forgets how loud the speech was and lets the noise
  through 10 seconds at a time, as it does before the first word; the engine
  ends the sentence at a pause that long by itself. It cuts only the middle of a stretch far
  below the speech around it. Lengthening the pauses would also keep every
  sentence, but puts a full stop at each hesitation.
- **Spaces.** Chinese characters and Korean and Khmer syllables come as words
  marked `join`, which are written without a space. `speechTextGap` leaves out
  the space between Chinese or Japanese sentences.

## Reading a recording

The worker reads the WAV with `WavReader`, 10 seconds at a time, resamples it to
16 kHz with `AudioResampler`, and pushes it to the engine's file mode, which
returns finished pieces as it goes. Reading waits for the consumer, so memory
does not grow with the length of the recording. Half a second of silence goes
in first: file mode can lose the opening words of a recording that starts in
the middle of speech. A piece that opens a new paragraph starts with a line
break, which the transcription stream keeps instead of the space it puts
between other chunks.

`hook/build.dart` compiles the crate for the target being built. The Rust
toolchain is therefore a build dependency on every platform. Without it, debug
builds and tests go on and only a TinyASR transcription fails; release builds
stop. The crate has no dependencies, so the build needs no network, except to
add a missing target through rustup. 32-bit Android needs NEON switched on
explicitly, which the hook does.

## Live words

The engine can also follow speech while it is being spoken. That is a second
way in, for the [chat recorder](../agents/chat-input-and-reasoning.md#live-words)
only; recordings are read as above. `liveTranscriberProvider` answers whether a
provider's model can do it: a TinyASR language that is on this device, and
nothing else. Live words keep the pauses as they are; the finished recording is
read again and replaces them.

`runTinyAsrLive` runs a worker isolate of its own for the length of a take. It
takes raw 16-bit PCM and answers each piece with the whole text so far: settled
words, which stay, and open ones after them, which the engine still changes.
One piece is under way at a time, and everything recorded meanwhile goes as the
next one. So a slow device updates less often instead of falling behind, and
cancelling waits for one step at most. The worker frees its models before it
ends and is never killed.

# Native packaging

This section is about sherpa and the ONNX Runtime it shares; TinyASR does not
use ONNX.

`sherpa_onnx` is pinned to 1.13.4, and its native platform packages are pinned
to the same version in `dependency_overrides` — the package itself only
constrains them to `^1.13.4`, which resolves higher and silently swaps the
binaries out. Those packages supply the C API and binaries for Linux x64/ARM64,
Apple platforms, Android and Windows. The ONNX plugin (`flutter_onnxruntime`,
vendored in `third_party/`) owns Supertonic TTS and the on-device embedding
model.

ONNX Runtime exports its C API under **ELF symbol versioning**, and a version
node must match exactly: a `libonnxruntime.so` tagged `VERS_1.27.1` does not
satisfy a consumer that asks for `VERS_1.27.0`. Sharing one runtime between
sherpa and TTS therefore demands a single ORT *release*, not merely a compatible
1.27 API level.

Linux packages one ONNX Runtime from sherpa. Its `libonnxruntime.so` also has a
`libonnxruntime.so.1` symlink for the plugin's SONAME dependency. The plugin's
headers come from Microsoft's NuGet package (`Microsoft.ML.OnnxRuntime`), since
ORT's GitHub release downloads are gone: `ONNXRUNTIME_VERSION` and
`ONNXRUNTIME_NUPKG_SHA256` in `linux/CMakeLists.txt` pin the matching 1.27.0
release, and Flatpak declares the same package as a source, which keeps its
build offline. Android packages
one `libonnxruntime.so` shared by sherpa's `libsherpa-onnx-c-api.so` and by the
`libonnxruntime4j_jni.so` that TTS loads, so `android/build.gradle` forces the
Java/JNI artifact to the published 1.27.0 release and the duplicate
`libonnxruntime.so` inputs are merged into one packaged library. Apple's sherpa
frameworks hide their internal ORT symbols.

sherpa 1.13.5 and later ship a `VERS_1.27.1` runtime, and Maven Central
publishes no `onnxruntime-android:1.27.1`. Taking that bump without a matching
Java artifact leaves the JNI bridge unsatisfiable: `OrtEnvironment`'s static
initialiser throws `UnsatisfiedLinkError` out of
`GeneratedPluginRegistrant.registerWith`, so *no* plugin registers and the app
hangs on a white screen rather than crashing. That shipped as 1.1.5+4380. Bump
the `sherpa_onnx_*` pins, the forced Maven version in `android/build.gradle`,
`ONNXRUNTIME_VERSION` and its NuGet hash in `linux/CMakeLists.txt` and the
Flatpak ORT source only in lockstep, and only to a release Maven Central actually publishes.

Flatpak copies the bundle with `--remove-destination`: its build-time ORT
installation links `.so` to `.so.1`, while the bundle links `.so.1` to `.so`.
Following existing destination links during the copy would create a cycle.
