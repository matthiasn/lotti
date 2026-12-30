---
type: Feature Module
title: Provider routing
description: The routing table behind CloudInferenceRepository, per-provider catalogs and quirks, the audio transcoding pipeline, Gemini thinking modes, reasoning on the other providers, and local HTTP transcription.
resource: ../../../lib/features/ai/repository/cloud_inference_repository.dart
tags: [ai, providers, routing, audio, gemini, reasoning, thinking]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-18T12:30:00Z }
stale_after: 2027-03-13
sources:
  - id: ollama-client
    resource: ../../../lib/features/ai/repository/ollama_api_client.dart
    title: Ollama chat client and its thinking switch
    last_modified: 2026-10-03
  - id: mistral-stream-content
    resource: ../../../lib/features/ai/repository/mistral_stream_content.dart
    title: Mistral thinking chunks to think tags
    last_modified: 2026-10-28
  - id: think-blocks
    resource: ../../../lib/features/ai/util/think_blocks.dart
    title: Stripping reasoning from stored text
    last_modified: 2026-10-28
  - id: sampling-temperature
    resource: ../../../lib/features/ai/util/sampling_temperature.dart
    title: Reasoning temperature rule
    last_modified: 2026-12-18
  - id: mistral
    resource: ../../../lib/features/ai/repository/mistral_inference_repository.dart
    title: Mistral request shaping
    last_modified: 2026-12-18
  - id: unified-repo
    resource: ../../../lib/features/ai/repository/unified_ai_inference_repository.dart
    title: Prompt execution and its reasoning temperature
    last_modified: 2026-10-03
  - id: melious
    resource: ../../../lib/features/ai/repository/melious_inference_repository.dart
    title: Melious request shaping and response parsing
    last_modified: 2026-10-16
  - id: image-format
    resource: ../../../lib/utils/image_format.dart
    title: Image data URIs labelled by their magic bytes
    last_modified: 2026-10-16
  - id: term-corrector
    resource: ../../../lib/utils/transcript_term_corrector.dart
    title: Post-transcription correction against known terms
    last_modified: 2026-09-19
  - id: router
    resource: ../../../lib/features/ai/repository/cloud_inference_repository.dart
    title: CloudInferenceRepository facade
    last_modified: 2026-07-21
  - id: usage-parser
    resource: ../../../lib/features/ai/repository/completion_usage_parser.dart
    title: Usage normalization
    last_modified: 2026-07-07
  - id: pubspec
    resource: ../../../pubspec.yaml
    title: Shader and native dependency registration
    last_modified: 2026-07-26
  - id: known-models
    resource: ../../../lib/features/ai/util/known_models.dart
    title: Known model constants and the curated static catalog
    last_modified: 2026-12-18
  - id: known-models-data
    resource: ../../../lib/features/ai/util/known_models_data.dart
    title: The curated provider catalogs
    last_modified: 2026-12-18
  - id: temporary-mp3
    resource: ../../../lib/features/ai/util/temporary_mp3_encoder.dart
    title: Temporary audio encoding and segment lifecycle
    last_modified: 2026-09-05
---

# One facade, two collaborators

`CloudInferenceRepository` is the central router despite its name — it also
handles local providers such as Ollama, Whisper, Voxtral and oMLX.

It is a thin **facade**: every public method delegates to
`CloudInferenceGenerate` (text + image) or `CloudInferenceGenerateMore` (audio,
multi-turn, image generation, model install/cleanup), both sharing one
`CloudInferenceRequestHelpers`. The facade remains the mockable surface. Its `generate` method can request
streaming while keeping an impact collector for buffered fallback.

| Operation | Dedicated branches | Fallback |
|-----------|--------------------|----------|
| `generate()` | Ollama, Gemini, Mistral, Melious | OpenAI-compatible chat streaming; reasoning effort forwarded where supported (Mistral: adjustable-reasoning models only, see below) |
| `generateWithImages()` | Ollama, Melious, Mistral OCR (`/v1/ocr` for `mistral-ocr-*`), Mistral vision chat | OpenAI-compatible multimodal chat; Gemini receives `reasoning_effort` |
| `generateWithAudio()` | embedded sherpa and TinyASR, Whisper, Voxtral, oMLX/OpenAI/Mistral/Melious transcription endpoints, temporary-MP3 Mistral and Melious Voxtral chat audio | OpenAI-compatible audio chat completions; Gemini receives `reasoning_effort` |
| `generateWithMessages()` | Gemini, Ollama, Mistral, Melious | OpenAI-compatible full-history chat; reasoning effort as for `generate()` |
| `generateImage()` | Gemini, Alibaba DashScope, Melious | Unsupported — throws for every other provider type |

Speech synthesis is not routed here. A profile's read-aloud model reaches
Mistral's `/v1/audio/speech` or ElevenLabs' `/v1/text-to-speech/{voice}`
through the text-to-speech feature's own clients — see
[text-to-speech](../tts.md#cloud-voices). An ElevenLabs provider is
speech-only: its curated models are text in / audio out, so no other slot
offers them, and it has no chat, transcription or image route here. Its
connection check refuses a plain-HTTP base URL off loopback before sending
the `xi-api-key`, and follows no redirect, which could carry the key on. The catalog side is shared:
Voxtral ships transcription and TTS models under one prefix, and
`isSpeechSynthesisModelId` (a `tts` segment, separated by `-`, `_`, `.`, `/`
or `:`) maps the TTS rows
of the live Mistral catalog to text in / audio out — checked before the
`voxtral` transcription heuristic and the `audio` capability flag — and
excludes them from `MistralTranscriptionRepository.isMistralTranscriptionModel`,
so they are offered in the Read aloud slot and never sent to
`/audio/transcriptions`.

**This routing is implemented in code, not inferred.** A provider type not
branched explicitly for an operation falls through to the compatibility client or
throws `UnsupportedError`.

Vision-capable prompts started from the AI popup — the design and research
prompts since the coding prompt became a task document (ADR 0190), which sends
no images — reuse `generateWithImages()`. The skill runner
sends the system message normally and builds the user message as multipart text
plus `data:` URI image parts; this is the OpenAI-compatible vision shape used by
Melious (including Kimi K3) and the generic fallback.

With no selected images the runner stays on `generate()`, preserving the exact
text-only request path. The model must also be chat-capable: dedicated Mistral
OCR models are filtered from coding-prompt selection, and the runner drops any
stale image payload before provider routing if the resolved target is OCR-only.

Coding-prompt images are re-encoded to JPEG first (`processReferenceImage`), but
image analysis sends the stored file's raw bytes, so a pasted screenshot goes
out as a PNG and demo media as WebP — unless the image is too large. One whose
longer side exceeds `kMaxReferenceDimension` (2,000 px) or whose file exceeds
`kMaxImageUploadBytes` (5 MiB) is scaled to fit 2,000 px and re-encoded as JPEG
in memory for that upload (`downscaleImageForUpload`); the stored file is never
changed, and an image that cannot be decoded is sent as it is. The engine
decodes straight to the target size and the pure-Dart `image` package encodes
the JPEG in a background isolate, so it works on Linux and Windows too —
flutter_image_compress, which `processReferenceImage` uses, has no
implementation there. `imageDataUri` labels each part with the
format its magic bytes are (PNG, JPEG, GIF or WebP); bytes of no recognised
format keep `image/jpeg`. The label is not cosmetic: on 2026-10-16 Melious
answered a PNG or WebP labelled `image/jpeg` with `400 The request was rejected
as malformed` for `kimi-k3`, while `glm-5.3-flash` accepted the same request.
Mistral OCR's `document.image_url` uses the same helper.

# Usage normalization

Gemini's single-turn and multi-turn streams and buffered fallback share
[`GeminiUsage`](../../../lib/features/ai/repository/gemini_chunk_factories.dart).
Within one response it retains the latest integer for each field in
[`usageMetadata`](https://ai.google.dev/api/generate-content).
`cachedContentTokenCount` maps to `prompt_tokens_details.cached_tokens`.
An explicit zero survives. Omitted cache metadata leaves the detail absent.
When a single-turn stream has usage but no content, Gemini publishes
that measurement before starting the buffered fallback. Cancellation
retains the stream's counts. On completion the cumulative snapshot replaces
the first one in the same consumption record. A missing cache count on
either measured request leaves the combined count unknown. If the stream
reports no usage, the fallback supplies the only measurement.

[`createBaseRequest`](../../../lib/features/ai/repository/cloud_inference_request_helpers.dart)
sets [`stream_options.include_usage`](https://developers.openai.com/api/reference/resources/chat)
for streaming chat completions at the configured default OpenAI URL, with
or without its trailing slash. Other URLs keep their original request shape,
even when configured as OpenAI. Missing metrics never trigger a replay.

Audio transcription responses are normalized into chat-completion stream chunks,
so downstream consumers collect text and `usage` identically for every provider.

`completion_usage_parser.dart` accepts the common OpenAI-compatible token shapes
— `prompt_tokens`/`completion_tokens`, input/output aliases, cached and reasoning
token details. **Duration-only audio usage is intentionally ignored** because it
cannot be represented as token consumption, so Whisper-style
`/audio/transcriptions` responses carry token usage only when the endpoint
actually reports it. Voxtral's streaming adapter emits final usage-only SSE
frames, which lets AI Consumption record tokens even when the accounting chunk
has no text delta.

Mistral chat streams are parsed by hand (array-shaped content, thinking
chunks), but their `usage` goes through the same parser. Mistral reports it on
the final chunk as `prompt_tokens`, `completion_tokens`, `total_tokens`,
`prompt_tokens_details.cached_tokens` and
`completion_tokens_details.reasoning_tokens`; a chunk that carries usage but no
choices is kept rather than dropped. **Cached tokens are a subset of
`prompt_tokens`, never added on top.** A live probe on 2026-11-03 with a
repeated 9k-token system prompt reported 8,992 of 9,014 prompt tokens cached on
`mistral-small-latest` and 8,832 of 9,002 on `mistral-large-latest`. This measures
a repeated prefix in the probe. Actual agent reuse depends on which parts of
the request change between wakes.

# Live catalogs

Melious, Mistral, oMLX, Gemini and OpenAI settings use live catalogs
(`ProviderConfig.supportsDynamicCatalog`). The provider detail page and edit form
render the same `AvailableModelsSection`, so endpoint-backed rows can be installed
from the screen that shows the configured `Models · N` count. On the detail page
the installed list renders **above** the searchable catalog, so users see what
they have before scrolling to add more. Between the two sits the switch that
has Lotti watch the catalog for
[new models](settings-ui.md#new-model-notices).

**A failed live fetch renders an inline error banner with a retry control — there
is no silent fall back to the curated list.**

The five catalog repositories share their parsing and formatting primitives
through
[`ModelCatalogMapping`](../../../lib/features/ai/repository/model_catalog_mapping.dart):
- loose JSON coercion (`truthy`, `integerValue`, `asMap`)
- modality lists (`modalitiesFrom`, `addUniqueModality`)
- display names (`humanizeModelId`, with each provider's own acronym set)
- the log-safe `redactedEndpoint`
- `extractErrorMessage`, which reads `{error: {message}}`, `{error: "…"}` and
  `{message}`, and otherwise returns the raw body clipped to 160 characters
  (240 for Melious and the temporary-MP3 transcription path)

The Mistral OCR repository and the connection verifier use the same error
extractor. Those five repositories (oMLX, Melious, OpenAI, Gemini, Mistral OCR)
also report failures as one type,
[`InferenceHttpException`](../../../lib/features/ai/repository/inference_http_exception.dart),
carrying the provider's display name, the HTTP status and the cause; its
`(HTTP n)` text is what `AiErrorUtils` classifies by, and the provider
settings page shows its message and status for every one of them. Mistral
chat and Voxtral keep their own message-only exceptions, the Ollama install
path its typed failure kinds. What stays per provider is deliberate policy: the `_looksLike*`
id heuristics, the payload-to-`KnownModel` mapping, and how each wraps a
malformed base URL.

## Melious

![Melious](diagrams/provider-routing-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Map"]}
  Provider["Saved Melious provider"] --> Catalog["GET /models?include_meta=true"]
  Catalog --> Map["Map _meta to KnownModel"]
  Map --> Install["Save AiConfig.model rows"]
  Install --> Route{"Runtime request"}
  Route -->|chat / vision| Chat["OpenAI-compatible /chat/completions"]
  Route -->|Whisper / STT ID| Audio["/audio/transcriptions"]
  Route -->|Voxtral audio input| ChatAudio["buffered /chat/completions"]
  Route -->|image output| Image["/images/generations"]
```

</details>

Melious uses a self-contained provider repository because its OpenAI-compatible
surface also exposes provider-specific model metadata. Settings fetch
`GET /models?include_meta=true` and map `_meta.type`, `_meta.input_modalities`,
`_meta.output_modalities`, `_meta.capabilities` and `_meta.reasoning_type` into
`KnownModel` rows at runtime (Melious marks reasoning only in `reasoning_type`:
`reasoning` and `hybrid` set `isReasoningModel`, `non_reasoning` does not), preserving chat, vision, reasoning, function-calling, audio-input,
image-generation, embedding and rerank models in the installable catalog rather
than relying on a static list.

Whisper-class ids (`whisper`, `transcribe`, `asr`, `stt`) route to
`POST /audio/transcriptions`; Voxtral audio-input ids route to
`POST /chat/completions`; image-output models route to `POST /images/generations`
and decode the returned `b64_json` bytes. Chat callers may opt into an
OpenAI-compatible `reasoning_effort`; leaving it unset preserves the provider's
model default.

Melious's [transcription endpoint](https://melious.ai/docs/reference/audio)
limits an uploaded file to 25 MB. Sources within that limit retain the original
M4A upload. Larger sources are decoded once, then
`encodeAudioBytesToTemporaryMp3Segments` prepares consecutive twenty-minute PCM
ranges as independently playable 64 kbps MP3 files (about 9.6 MB each). Encoding
uses bounded sample blocks, but the decoded WAV still occupies memory for the
whole recording. No archived bytes are modified.

![Melious](diagrams/provider-routing-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Size"]}
  Source[Archived audio bytes] --> Size{Within upload limit?}
  Size -->|Yes| Original[Upload original M4A]
  Size -->|No| Decode[Decode WAV once]
  Decode --> Encode[Encode next temporary MP3 segment]
  Encode --> Upload[Check size and upload segment]
  Upload --> Clean[Delete temporary segment]
  Clean --> More{More audio?}
  More -->|Yes| Encode
  More -->|No| Combine[Combine transcript and usage]
  Upload -->|Failure or cancellation| Cleanup[Delete segment and stop]
```

</details>

Each segment is uploaded sequentially and deleted before the next is prepared.
The caller receives one combined transcript only after every part succeeds;
usage and additive environmental/billing quantities include every successful
part. If a later part fails, the exception carries the already incurred usage
and impact so the skill runner can record a failed attempt without saving a
partial transcript. Cancellation aborts the active multipart request and stops further parts,
including when a late successful response races cancellation. The request
timeout covers both headers and response body. An unexpectedly oversized encoded
part or unavailable decoder fails explicitly instead of sending an invalid
upload. No automatic provider switch changes where private audio is sent.

A subscriber that explicitly cancels cannot receive the terminal accounting
exception. The runner currently has no cancellation-accounting hook, so charges
incurred before such a cancellation are not persisted through this path.

Buffered and streaming requests use the same tool-choice policy, independent
of impact collection. Tool schemas are preserved. **DeepSeek V4.1 Flash has a
narrow exception:** `resolveToolChoice` changes a named choice to `auto` only
when exactly one tool is advertised and its name matches the requested tool.
This avoids Melious returning malformed DSML instead of summary arguments.
The caller still validates structured output, since automatic choice permits
prose. Other models, mode choices, missing/mismatched schemas, and multiple-tool
requests keep the caller's choice; the workaround never makes another tool
callable. Explicit `required` mode also failed in the diagnostic but is not
rewritten by this named-choice workaround.

Lotti sends OpenAI-compatible JSON to the provider; it does not install chat
templates, decode DSML, or configure model-specific stop tokens. The controlled
live comparison and reproduction commands are in the
[DeepSeek image probe](../../../tool/deepseek_image_probe.md).

**Reference-image generation is rejected explicitly** rather than silently
ignored, because Melious currently documents only text-to-image generation.

Buffered chat requests use an owned `AbortableRequest`. Cancelling the synthetic
stream aborts that request without closing the shared client or cancelling a
sibling chat. This lets a shorter query deadline stop waiting for the longer
HTTP timeout; it does not change request payloads or enable incremental text.

## Melious reports cost and impact only off the streaming path

Alone among the providers, Melious returns per-call billing and environmental
figures — `billing_cost` and `environment_impact` at the top level of the
response body. They are **absent from streamed responses**, which carry only
token `usage`, so they cannot ride the typed stream. They travel out of band
instead: the caller passes an `InferenceImpactCollector` down the call, and
whichever repository buffers the response parses `MeliousCallImpact` into it.

That makes the collector's reach a per-endpoint property, and each buffered
endpoint has to opt in:

| Endpoint | How it buffers | Impact captured |
|----------|----------------|-----------------|
| `POST /chat/completions` | `_nonStreamingChat` when a collector is supplied, unless `generateText` requests `preferStreaming` | Buffered responses only |
| `POST /audio/transcriptions` (whisper-class ids) | Always one buffered POST | Yes, via `executeTranscription`'s `onSuccessResponse` hook |
| `POST /chat/completions` with temporary-MP3 audio (Voxtral ids) | Always buffered | Yes |
| `POST /images/generations` | Always buffered | Yes |

A collector reaching `generateWithAudio` is routed by model id, so an endpoint
that ignores the parameter silently records nothing — the call still succeeds
and the transcript still arrives, which is why the gap is invisible until the
consumption charts come up short. Fields Melious omits leave the collector
untouched rather than writing zeros.

Scoped query synthesis opts into `preferStreaming` and requests a trailing token
usage event. Its collector remains available, but the streamed responses tested
with GLM-5.3 and DeepSeek Flash v4.1 omit billing and environmental impact.
Streaming cost/energy therefore remains unavailable. An initial HTTP 400/422
whose structured error names `stream` or `stream_options` permits one buffered
fallback with identical model and reasoning settings. Authentication, overload,
timeout, unrelated malformed requests and streams that already emitted data do
not trigger fallback. Buffered fallback retains returned usage and impact.

The ping filter subscribes lazily and owns upstream cancellation. The Melious
SDK adapter and generic text compatibility route also close their own client
on cancellation/completion; an injected caller-owned compatibility client is
not closed. Cancelling the last broadcast listener cancels its owned upstream
subscription, including while waiting for the first token.

A small curated static catalog exists for immediate setup before live-catalog
rows are installed: `deepseek-v4-pro`, `glm-5.2`, `gemma-4-26b-a4b`,
`kimi-k3`, `minimax-m2.7`, `mistral-small-4-119b-instruct`,
`qwen3.5-122b-a10b`, `deepseek-v4-flash-0731`, `flux-2-klein-9b`,
`voxtral-small-24b-2507`, `whisper-large-v3`, `whisper-large-v3-turbo`.

## Gemini

`GeminiModelsRepository.listModels()` fetches Google's **native** catalog
`GET /v1beta/models` rather than the OpenAI-compatible `/openai/models` surface,
because the native listing carries `displayName`, `description`,
`inputTokenLimit`/`outputTokenLimit`, `supportedGenerationMethods` and a
`thinking` flag that the compatible surface flattens away.

The catalog and native generation paths preserve the configured scheme, host,
and port while replacing only the path with the native Gemini endpoint. They
authenticate with the `x-goog-api-key` **header** so the key never appears in a
request URL. Streaming, non-streaming fallback, multi-turn, and image generation
diagnostics log only the endpoint host and path. The catalog rejects a host-less
base URL up front, follows `nextPageToken` pagination (capped at
`maxCatalogPages`), skips and logs malformed rows instead of failing the whole
fetch, and drops rows not advertising `generateContent`.

Ids in the curated `geminiModels` list are returned verbatim; unknown ids are
derived from metadata plus id heuristics — `*image*` → image in/out, `*tts*` →
text→audio, `gemini-*` → natively multimodal chat with tools that reasons when
`thinking:true` or the id looks like a 2.5/3 model, any other family → a
conservative text-only chat model with no tools.

## OpenAI

`GET /v1/models` with bearer auth returns bare ids with **no capability
metadata**, so capabilities are derived from the id: the `gpt-4o-transcribe`
family → audio-to-text, `gpt-image` → image in+out, `dall-e` and other `*image*`
→ text→image, legacy completions ids → plain text-only, `o1`/`o3`/`o4` (and
`reasoning`/`thinking`) → reasoning, everything else a vision-capable text chat
model with tools.

Embedding, moderation, TTS, realtime **and unrouted transcription models** (such
as `whisper-1`, which the app cannot send to `/v1/audio/transcriptions`) are
dropped as non-installable.

## Mistral

`GET /v1/models` with bearer auth maps each row's `capabilities` object into
`KnownModel`. Modalities are inferred from capability flags plus conservative id
heuristics: `vision`/`ocr` add image input; Voxtral and other
transcription-shaped ids (or an `audio` flag) map to audio-to-text;
`magistral`/`reasoning` ids are flagged as reasoning models. Curated
`mistralModels` rows keep their hand-tuned names and descriptions, refined by
live capability metadata when present.

**Mistral OCR models are not chat-completion models.** `mistral-ocr-*` lives on
`POST /v1/ocr` and rejects `/v1/chat/completions` with `invalid_model`.
`generateWithImages` therefore special-cases Mistral + `isMistralOcrModel` and
routes to `MistralOcrRepository.extractText`, which posts each image as a base64
`image_url` document, concatenates the per-page Markdown, and emits it as a
single streamed chat-completion chunk so the existing image-analysis runner
appends the text unchanged.

**Every other Mistral image request goes to `MistralInferenceRepository`, never
openai_dart.** Vision models such as Mistral Large 4 stream `delta.content` as a
list of chunks (`[{"type": "text", "text": "…"}]`), and openai_dart's
stream-delta parser (0.6 and 13 alike) casts `content` as `String?`, so the
shared fallback fails on the first chunk before any app code sees it. `generateWithImages` on the Mistral
repository sends the text plus `data:` URI `image_url` parts through the same
hand-parsed SSE loop as `generateText`, where `MistralStreamContent` flattens
either shape; tools and the row's thinking mode are forwarded as for text.

Figure regions the model detects are referenced as placeholders like
`![img-0.jpeg](img-0.jpeg)`, resolved by `pages[].images[]`. The request sets
`include_image_base64: false` and those entries are never processed, so the
repository **strips the placeholders** instead of leaking broken image links into
the journal. The OCR endpoint ignores the skill's prompt entirely — it only
extracts text.

## The Lotti account

`InferenceProviderType.lotti` is the AI of a [Lotti account](../account.md): the
account service takes Mistral's requests, checks the sign-in and passes them on.
Code that shapes a request asks `speaksMistral`, which is true for both types,
rather than comparing with `mistral`. What differs:

- **It offers fewer models** (`lottiAiModels`): no OCR, no realtime
  transcription, nothing the service has no price for.
- **A bare model id never resolves to it**, even when nothing else can answer.
  Mistral serves the same ids, and a slot that names one was set up for the
  user's own key (`resolveInferenceProviderWithModel`).
- **It is not in the list of providers to add.** Signing in adds it, and its
  card in AI settings opens Settings → Account.
- **It refuses in its own words**, `{"error": "<code>"}`. `LottiAiRefusal`
  recognizes a used-up month and an ended sign-in, tags the exception with
  them, and `lottiAiRefusalMessage` says what to do.

## oMLX

`GET /models` on the configured local OpenAI-compatible base URL, mapping ids
into installable `KnownModel` rows. Ids matching the bundled oMLX catalog keep
curated modality and reasoning metadata; Whisper/ASR/STT-looking ids are treated
as audio-to-text; unknown local ids remain installable as text models.

The audio branch is **model-sensitive**: regular oMLX Qwen and Gemma rows use
OpenAI-compatible chat or vision chat routes, while Whisper/ASR/STT-shaped ids
use the provider base URL plus `/audio/transcriptions` with multipart audio and
bearer auth. The static catalog includes `openai/whisper-large-v3`,
`whisper-large-v3-mlx` and `whisper-large-v3-turbo` as audio-input/text-output
models so they can fill transcription slots on Apple Silicon.

Default base URL: `http://127.0.0.1:8003/v1`.

# The audio transcoding pipeline

Melious' chat adapter stalls on the archived M4A bytes Lotti produces. Sending
decoded PCM WAV fixed short recordings but exceeded the provider request-size
limit for longer ones. The provider route therefore decodes a temporary copy to
PCM WAV, streams normalized samples through LAME in one-second chunks, and sends
a **64 kbps temporary MP3** through buffered `/chat/completions`.

![The audio transcoding pipeline](diagrams/provider-routing-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Archive as M4A master
  participant Scratch as Temporary files
  participant Decoder as Native decoder
  participant LAME as Bundled LAME worker
  participant ChatProvider as Melious or Mistral Voxtral chat
  Archive->>Scratch: copy bytes to unique .m4a
  Scratch->>Decoder: decode .m4a to PCM .wav
  Decoder-->>Scratch: write RIFF/WAVE output
  Scratch->>LAME: normalized PCM chunks (one second/channel)
  LAME-->>Scratch: write 64 kbps .mp3
  Scratch->>Scratch: delete decoder .m4a and .wav
  Scratch->>ChatProvider: provider-shaped MP3 block + task/dictionary context
  ChatProvider-->>Scratch: contextual transcript or provider error
  Scratch->>Scratch: delete .mp3 in finally
```

</details>

**The original M4A is never modified.** Decoder scratch files are removed as soon
as decoding finishes, and the MP3 is deleted after success, provider failure,
transport failure or timeout. The audio block precedes the text block so the task
prompt and the speech dictionary terms that reach the recording guide
recognition.

Mistral's instruction-following Voxtral models use the same lifecycle and
buffered chat route. `temporary_mp3_chat_audio_transcriber.dart` owns the
deadline, conversion, cleanup, request errors and response normalization for both
providers. **Only the JSON audio part differs**: Melious uses the
OpenAI-compatible `input_audio: {data, format: mp3}` object, while Mistral's
native API expects `input_audio` to contain the base64 MP3 string directly.
The `voxtral-mini-latest` alias now identifies Transcribe 2, so it uses
`/audio/transcriptions` with diarization, timestamps and native `context_bias`.
It is not a chat-audio alias. Dictionary phrases use repeated `context_bias`
multipart text fields, matching the official SDK, rather than one comma-joined
phrase; embedded commas and multi-word names remain intact. The fixed 25.07 Mini/Small models and
`voxtral-small-latest` retain chat audio. This distinction follows the
[Mistral transcription contract](https://docs.mistral.ai/studio/audio/speech_to_text/offline_transcription)
and applies to existing stored model IDs without a profile migration.

## Platform decoders

| Platform | Decoder |
|----------|---------|
| iOS, macOS | AVFoundation |
| Android | MediaCodec |
| Windows | Media Foundation |
| Linux | Lotti's GStreamer pipeline — writes PCM WAV directly and monitors the pipeline bus so missing codecs cannot leave transcription waiting indefinitely |

AAC/M4A decoding on Linux requires `gstreamer1.0-libav` (Ubuntu/Debian),
`gstreamer1-plugin-libav` (Fedora) or `gst-libav` (Arch); the Flatpak runtime
already includes it. When the decoder is absent the native channel returns an
immediate installation hint, surfaced by the transcription request.

MP3 encoding uses the LAME C source bundled by `flutter_lame` on Android, iOS,
Linux, macOS and Windows, with synchronous native encoding kept on a worker
isolate. **No FFmpeg binary is bundled.** Conversion failure aborts the request
and surfaces decoder or encoder detail, because a transcription-endpoint fallback
cannot apply task context during recognition. Requests reject empty responses,
share one 15-minute long-audio deadline across preparation and HTTP, and surface
structured provider detail with a correlation id.

# Gemini thinking mode

Effort is set **per model slot of an inference profile**
(`AiConfigInferenceProfile.thinkingLevels`, keyed by `ProfileThinkingSlot`), so
one model row can think in one profile and answer straight away in another.
`ProfileResolver` copies a slot's level onto that slot's resolved model as
`AiConfigModel.geminiThinkingMode`, which is what every call site reads; a slot
without a level keeps the row's saved value, defaulting to `low` so older rows
without the JSON key deserialize to the faster setting. An agent's own
thinking-model override is not a profile slot and keeps its row's value.
Popup-triggered skills can still override the level for one invocation. The
model edit page no longer edits it: its *Capable of thinking* switch is the
`isReasoningModel` flag. The profile form shows a level control under a slot
only for a model whose thinking Lotti sets (`thinkingLevelsFor`): Gemini 3
Flash (all four levels), Gemini 3 Pro (low, high; the levels `effectiveMode`
sends), Mistral Large 4 (low, medium, high), and a *Think before answering*
switch (low or high) for Mistral Small, Medium and DeepSeek V4.1 Flash and for
DeepSeek V4.1 Flash on Melious. A saved level the model does not take shows as
the one it is sent. Choosing another model for a slot drops its level; the
picker handing back the same model keeps it.

![Gemini thinking mode](diagrams/provider-routing-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Override"]}
  Settings["InferenceProfileForm<br/>level per slot"] --> Profile["AiConfig.inferenceProfile<br/>AiConfigModel.id slot + thinkingLevels"]
  Profile --> Resolver["ProfileResolver / resolveInferenceProviderForProfileSlot"]
  Row["AiConfig.model<br/>saved geminiThinkingMode"] --> Resolver
  Resolver --> ModelRow["Resolved slot model<br/>slot level, else row's"]
  Popup["AI popup skill run"] --> ModelPick["Model picker"]
  ModelPick --> EffortPick{"Gemini provider?"}
  EffortPick -->|yes| Override["Per-run thinking mode"]
  EffortPick -->|no| NoOverride["Use model-row default"]
  ModelRow --> CallSite["Chat, skill, prompt, and agent call sites"]
  Override --> CallSite
  NoOverride --> CallSite
  CallSite --> Cloud["CloudInferenceRepository"]
  Cloud --> IsGemini{"provider.type == gemini?"}
  IsGemini -->|yes| Config["GeminiThinkingConfig.fromMode(mode ?? low)"]
  IsGemini -->|no| Other["Provider-specific or OpenAI-compatible path"]
  Config --> Gemini3{"modelId starts with gemini-3?"}
  Gemini3 -->|yes| Level["thinkingConfig.thinkingLevel<br/>Flash: minimal / low / medium / high<br/>Pro: low / high"]
  Gemini3 -->|no| Budget["thinkingConfig.thinkingBudget<br/>mapped fallback"]
```

</details>

Runtime routing uses the **resolved `AiConfigModel`**, not a provider-model-name
lookup table. `minimal` maps to no captured thought summaries
(`includeThoughts=false`); `low`, `medium` and `high` capture thought summaries so
the response modal can show the Thoughts tab. The old per-model Gemini default
helper was removed — Flash 2.5 no longer receives a special compatibility preset.

Gemini-backed transcription uses the OpenAI-compatible audio chat-completions
path. Gemini audio requests set `reasoning_effort` **only** when the provider is
Gemini and the model is a Gemini-3 variant, defaulting to `low` unless a
per-invocation mode is passed. Non-Gemini providers and non-Gemini-3 models leave
reasoning effort unset.

# Reasoning on the other providers

There is no app-wide reasoning setting. Each provider's API accepts a different
field, or none, so each repository decides on its own, and **that is deliberate
policy, not drift waiting to be unified**: a shared knob would have to either
send fields some APIs reject or silently mean different things per provider.
Gemini 3, above, Mistral's adjustable-reasoning models and DeepSeek V4.1 Flash
on Melious, below, are the only ones with a user-facing control: the profile
slot's thinking level, carried on the resolved model's `geminiThinkingMode`.

| Provider | What is sent | Where |
|----------|--------------|-------|
| Gemini | `thinkingConfig` on every native request; `reasoning_effort` on the audio and image paths for Gemini 3 only | Section above |
| Ollama | `think: true` for model ids starting with `gemma4`, nothing otherwise; the separate `thinking` field comes back wrapped in `<think>` tags so the shared parser can split it out | `OllamaApiClient.shouldEnableThinking` |
| Melious | The caller's effort unchanged, except for `qwen3.8-27b` and `qwen3.8-max`, which reject a request without one: those get `low` when the caller set nothing and `medium` in place of `high`. DeepSeek V4.1 Flash (alias and dated snapshots) reasons on every turn unless told otherwise, so when the caller set no effort it gets `none` at a level of minimal or low and nothing (Melious' default, thinking) at medium or high; measured 2026-12-17, `none` took a task-agent wake from 4.8–7.6 s to 1.4–3.5 s | `MeliousInferenceRepository.resolveReasoningEffort`, `thinkingSwitchEffort` |
| Mistral | `reasoning_effort` only for the [adjustable-reasoning models](https://docs.mistral.ai/studio-api/conversations/reasoning) (`mistral-small-latest`, `mistral-medium-3-5`, `mistral-large-4-0`) and DeepSeek V4.1 Flash (`deepseek-v4-1-flash-1017`, probed 2026-12-17; it does not reason unless asked), each of which rejects any value it does not list with a 400: the caller's effort, else the model's level (its profile slot's, else the row's). Small, Medium and DeepSeek take just `none` (minimal, low) and `high` (medium, high); Large 4 (`mistralGradedReasoningModelIds`) takes `low` (minimal, low), `medium` and `high`, and rejects `none`. Value sets probed on the live API on 2026-10-31. Mistral 5 Nano and Flash (`mistralAlwaysReasoningModelIds`: `mistral-5-0-nano`, `mistral-5-0-flash` and their `mistral-5-nano`/`mistral-5-flash` aliases, probed 2026-12-18) always reason and take only `low`, `high` and `max`, so they get `low` (none, minimal, low) and `high` (medium, high); they also refuse every temperature but 1.0 (HTTP 400 code 3051, "temperature is controlled by reasoning_effort"), so `mistralRequestTemperature` always leaves theirs out (see the [evaluation](../../../docs/evaluations/2026-12-18_mistral_5_nano_flash.md)). An assistant turn with neither text nor tool calls (one that was only thinking) is left out of the request, since Mistral refuses it with HTTP 400 code 3240 (`MistralInferenceRepository.convertMessages`, probed 2026-12-18). Other Mistral models get nothing. Large 4 always reasons and refuses greedy sampling while it does (HTTP 400 `invalid_request_greedy_sampling`, code 3054, seen 2026-11-02), so a requested temperature of 0 is left out for it and the server's default applies (`mistralRequestTemperature`) Streamed `thinking` chunks come back wrapped in `<think>` tags, as Ollama's do | `MistralInferenceRepository.reasoningEffortWireValue`, `MistralStreamContent` |
| OpenAI, OpenRouter, Anthropic, Alibaba, Nebius, oMLX, generic | The caller's `reasoningEffort` unchanged on the OpenAI-compatible path, except that `minimal` is left out for `gpt-5.1` and later: they refuse it ([GPT-5.2](https://developers.openai.com/api/docs/models/gpt-5.2)) and do not think unless asked; Anthropic's native `thinking` block is never sent, and oMLX's catalog only flags which models reason | `CloudInferenceGenerate`, `CloudInferenceRequestHelpers.createBaseRequest` |

Every reasoning trace travels inside `<think>` tags in the streamed content, so
live views (agent internals, the chat) can show it. Whatever is *stored* drops
it through `stripThinkBlocks`: conversation history, so past reasoning is never
resent, one-shot results (`OneShotTextGeneration`), which callers persist
and display as is — tomorrow's note, for one — and every skill run's collected
text (`SkillInferenceRunner._collectStream`), so an image analysis or summary
from a reasoning model is saved without its trace.

Skill runs resolve the mode per target (`_thinkingModeForTarget`): Gemini 3 as
above, and Mistral adjustable-reasoning models and DeepSeek V4.1 Flash on Melious
from the model's level (off is the default `low`), which
`reasoningEffortWireValue` or `thinkingSwitchEffort` turns into a value the model
accepts. Other targets get no mode.

On the pass-through providers the effort is whatever the call site asks for, and
only a few call sites ask: goal setup, the day briefing, the goal check-in
compactor and digest, the agents' observation digest, the GitHub pull-request
summary and person capture, all for `minimal`, to keep short answers cheap and
whole. Everything else sends no effort and gets the provider's
default.

A model row's `isReasoningModel` flag (*Capable of thinking* on the model page;
filled from Melious' `reasoning_type`), combined with a prompt's `useReasoning`,
changes only the temperature in `UnifiedAiInferenceRepository` — `1.0` instead
of `0.6`, because OpenAI's reasoning models reject any other value — except on
Mistral, which recommends 0.0–0.7 for every model and keeps `0.6`
(`samplingTemperature`). It sends no effort of its own.

# Speech dictionaries

`UnifiedAiInferenceRepository` and `SkillInferenceRunner` resolve category
dictionary terms through `PromptBuilderHelper.getSpeechDictionaryTerms()`.

| Path | How terms are delivered |
|------|-------------------------|
| Chat-audio (including temporary-MP3 Mistral and Melious Voxtral) | Appended as a dictionary block to the user message |
| Mistral transcription-only models | The dedicated `context_bias` parameter |
| OpenAI `gpt-4o(-mini)-transcribe` | Appended as a dictionary block to the `prompt` field |
| Melious `/audio/transcriptions` (Whisper) | The OpenAI-standard `prompt` field, comma-joined — **accepted and ignored** |
| Local Whisper, sherpa, TinyASR | Not delivered |

Melious' Whisper endpoints take the `prompt` field and do nothing with it:
probed live on 2026-09-18, `whisper-large-v3`, `whisper-large-v3-turbo` and
`faster-whisper-large-v3` returned byte-identical transcripts with and without
it, even when the prompt was the spoken sentence itself; `initial_prompt` and
`hotwords` are ignored too, and only `language` changes the output. A green
unit test proves the field is *sent*, not that it is used.

Recognition bias is therefore not something every route can offer, and a
caller that knows which names a recording should contain corrects the result
instead. `SkillInferenceRunner.runTranscription(knownTerms:)` puts those terms
ahead of the category dictionary in whatever the provider receives, then runs
[`correctTranscriptTerms`](../../../lib/utils/transcript_term_corrector.dart)
over the finished text against both lists: a capitalised word that sounds the
same (Kölner Phonetik) and is spelled almost the same becomes the known term,
unless it is itself known, is an everyday German or English word (a capital at
a sentence start does not turn "Dann" into a misheard "Dan"), or more than one
term fits.

What sound and spelling cannot reach — "Frostbite" for "Frostbeak", a name
split into pieces — goes to the profile's **thinking model** in a second,
text-only call on the phonetic result: the Whisper model transcribes, it never
corrects. The model gets the caller's `knownTerms` — not the category
dictionary, which is vocabulary rather than names — and the transcript, and
must answer through the pinned
[`correct_misheard_names`](../../../lib/features/ai/skills/transcript_name_correction_tool.dart)
tool with `heard → term` proposals, each quoting a few words of its
occurrence; the model proposes, the code decides.
`applyTranscriptNameCorrections` keeps a proposal only when the term is one of
the listed names (or one word of one), and what it replaces is written in the
transcript as at most three whole words, starts with a capital and is not
itself a known name. Only the occurrence inside the quote changes ("May
called" becomes "Mae called", "in May" stays); a quote not in the transcript
rejects the proposal, and without a quote a repeated word is left alone. A
failed or malformed call leaves the phonetic result.
The call is recorded as a `textGeneration` interaction under the
transcription's own attribution, before its completion is prepared, so its
spend counts with the transcription's.

The audio's transcript
history keeps the provider's words; `entryText` carries the correction.
Without `knownTerms` the transcript is stored as returned, so ordinary task
audio is unaffected. Spoken check-ins are the caller today — see
[relationships](../relationships.md#voice-check-ins-plan-v2-phase-6).

Decoder-level dictionary/G2P integration remains a separate native-bridge
follow-up, pending a stable SDK surface.

# Embedded recognition

Sherpa and TinyASR branch before HTTP client construction in `generateWithAudio`. Model
installation, background decoding, cancellation, and platform packaging are
documented in [embedded speech recognition](embedded-speech.md).
