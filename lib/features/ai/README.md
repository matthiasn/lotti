# AI

This feature is what makes Lotti's AI work: connecting to a provider, choosing a
model, turning a recording into text, describing a photo, and giving agents
something to think with.

Nothing here happens without the user setting it up. There is no bundled API key
and no default provider — a fresh install has no AI at all until someone connects
one.

## What it does for the user

- **Connects to AI providers.** Cloud services (Gemini, OpenAI, Anthropic,
  Mistral, Melious, Alibaba) and local ones (Ollama, oMLX, Whisper, Voxtral)
  are set up the same way. Connecting a provider automatically offers a matching
  ready-made setup, so nobody has to assemble one model slot at a time.
  ElevenLabs connects the same way but only speaks: its voices fill a profile's
  *Read aloud* slot.
- **Works without a key where a Lotti account includes AI.** Signing in adds it
  beside the user's own providers; see the
  [account feature](../account/README.md).
- **Tells you when a provider lists a new model.** A switch on the provider's
  page, off by default and shared with your other devices, has Lotti look at
  that provider's model list after start and every few hours. A model that
  was not there before gets a banner, a count on the provider's card and a
  "New" mark in its model list, until you mark it as seen. Each device looks
  for itself: what it has seen, and what it shows as new, stays on it.
- **Transcribes voice notes**, using a cloud service, a local server, or
  a downloaded speech model running directly on the device: sherpa-onnx in many
  languages, or the small and fast TinyASR, one download for each of 78 languages.
- **Summarises a recording in three depths** — a one-line label, a short TLDR,
  and a full organised summary — written in the context of the task the
  recording belongs to, at the moment it was summarised.
- **Describes and reads images** — a short summary, or full text extraction from
  a screenshot or document, in the same three depths as a recording when the
  vision model supports it.
- **Generates prompts** for coding, design and research work, and cover art for
  tasks.
- **Powers agent thinking.** Which model an agent uses is a setting, not
  something baked into the code.
- **Finds things by meaning**, not just by keyword, through semantic search
  that runs on the device: the model is downloaded once, and no text leaves
  the device to be embedded. With sync of embeddings switched on, the
  vectors one device makes reach the user's other devices, so a phone can
  search what a desktop embedded without embedding it again.
- **Keeps automation opt-in.** Automatic transcription, image analysis and
  recording summaries are off until switched on per area, because choosing a
  model is not the same as agreeing to spend tokens on every recording.
- **Catches up on what automation missed.** Photos and recordings of a task
  that never got their analysis, transcript or summary are offered back as one
  suggestion each, in the task's proposed changes, when its area has automatic
  inference switched on.
- **Shows what was used.** Every AI result records which model produced it and
  what it cost.

## What it owns

Provider, model, prompt and inference-profile configuration; the built-in skill
catalog; prompt assembly and context injection; routing a request to the right
provider endpoint; the multi-turn conversation and tool-calling loop; local
embeddings and vector search; shared batch audio transcription for agent voice
input and Daily OS processing; and the AI settings surfaces.

It does **not** decide when an agent wakes or what an agent's lifecycle looks
like — that is the [agents feature](../agents/README.md). It also does not own
the consumption ledger, which belongs to
[ai_consumption](../ai_consumption/README.md).

## Where the code lives

```text
lib/features/ai/
├── model/          # AiConfig variants
├── repository/     # config persistence, provider routing, vector search
├── backfill/       # suggestions for inference a task's media never got
├── services/       # skill execution, profile automation
├── skills/         # the built-in skill catalog (code, not data)
├── conversation/   # multi-turn loop and tool calling
├── helpers/        # prompt building and context injection
├── util/           # profile resolution, seeding, locality
├── database/       # AiConfigDb, embedding stores
├── model_watch/    # which models each watched provider has listed, and the checks
├── model_files/   # verified downloads of pinned model files
├── on_device_embedding/  # EmbeddingGemma: download, tokenizer, ONNX embedder
├── embedding_sync/ # sharing vectors with the user's other devices
└── ui/             # provider, model and profile editors
```

## How it works

The runtime architecture — the configuration model, execution paths, profile
resolution, the provider routing table, conversations, seeding and lifecycle,
embeddings, attribution and the eval findings behind the shipped model routing —
is documented in the knowledge bundle:

**→ [knowledge/features/ai/](../../../knowledge/features/ai/)**
