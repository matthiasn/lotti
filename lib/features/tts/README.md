# Text-to-speech

Text-to-speech reads task summaries, goal reports and query answers aloud —
with the on-device voice, or with the cloud voice an inference profile names.

By default nothing leaves the machine: the voice model runs locally. A text
goes to a provider only when the profile behind the surface names a
read-aloud model, and only when the user presses play. The coach's two
sessions on Goals (the guided setup and *Go through today*) are the
exception: she says each line by herself while the session's Sound switch
is on, with that same voice. That switch is one setting
(`coachSoundProvider`, `state/coach_sound_controller.dart`), also offered
as *Ask session questions aloud* in the speech settings. The app-wide
switch is **Read aloud** (`enable_ai_summary_tts`) under Settings ›
Advanced Settings › Config Flags; off, the app has no voice.

## What it does for the user

- **Reads the summary aloud.** "Listen" on the border of every agent's card reads
  the whole report — the TL;DR and the rest, without its Markdown — and says
  about how long it runs. Once it plays, the same pill pauses and continues,
  jumps back or forward 15 seconds, changes the speed and shows the time.
  The companion's stage adds a scrub bar and the text to read along. The
  on-device voice starts speaking after its first sentences, not after the
  whole report.
- **Reads a query answer aloud.** Each saved answer has a speak action when
  text-to-speech is enabled; leaving the chat or hiding its content stops it.
- **Works offline and privately.** The on-device model needs no cloud service
  and no API key.
- **Speaks with a profile's cloud voice.** A profile's *Read aloud* slot can
  name Voxtral TTS on Mistral or a model on ElevenLabs (added under
  Settings → AI with its API key); summaries, answers, the Day briefing and the
  companion's spoken replies then speak in the text's language with that
  language's voice — the user's pick in Speech settings (the Voice tab of
  the companion's settings while she is on),
  else its first female voice. Speech settings list the user's own languages
  first, and every voice can be heard before it is picked. The voice list is
  cached, so it still works offline once fetched; speech itself needs the
  network.
- **Uses the app's own audio stack**, so playback behaves like every other sound
  in Lotti.
- **Keeps speaking in the background.** On a phone, a summary being read keeps
  playing when the listener switches to another app; other apps' sound ducks
  under the voice and comes back when it ends.

The control is hidden while the read-aloud flag (`enable_ai_summary_tts`) is
off. It is on by default, because the goal coach and the day briefing speak
through it (ADR 0197).

## What it owns

The engine interface and its on-device implementation, the model assets, the
cloud voice clients (Mistral and ElevenLabs) with their cached voice catalogs, the per-language voice
choices, and the playback wiring for spoken content. Which profile a surface
uses, and its read-aloud slot, belong to the AI feature.

## Where the code lives

```text
lib/features/tts/
```

## How it works

The engine, the platform matrix, and the targeted CocoaPods workaround that lets a
statically linked runtime coexist with dynamic frameworks are documented in the
knowledge bundle:

**→ [knowledge/features/tts.md](../../../knowledge/features/tts.md)**
