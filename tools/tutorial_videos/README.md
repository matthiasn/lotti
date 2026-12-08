# Tutorial Video Workbench

Fully automated generation of localized onboarding/tutorial videos. One
command drives the **real Linux desktop app** through a scripted flow while
the screen is recorded: a task is created from scratch, speech is played into
the app's microphone, the live Voxtral transcript appears on screen, the task
agent proposes a title and checklist items, the proposals are confirmed, and
an item is checked off. Off-screen narration explains every step, pure waits
are fast-forwarded (with a real-time clock on screen proving they happened),
and everything is composed into one MP4 per locale.

Design history: `docs/implementation_plans/2026-07-21_tutorial_video_workbench.md`.
Agent-facing runbook: `.claude/skills/tutorial-videos/SKILL.md`.

## One command

```sh
make tutorial_video TUTORIAL_LOCALE=de     # one locale
make tutorial_videos_all                   # TUTORIAL_LOCALES (default: en de)
```

Output: `build/tutorial_videos/<scenario>_<locale>.mp4` plus intermediates
(raw + time-warped capture, narration mix, manifest, timeline, session)
next to it.

### Desktop vs. mobile

`--device desktop|mobile` (`make ... TUTORIAL_DEVICE=mobile`, default
`desktop`) picks the captured window size — `DEVICE_SIZES` in
`tutorial_videos/__main__.py`. Desktop is the original 1920×1080 capture
with an unsuffixed filename/R2 key (every already-published desktop video
keeps its existing URL).

Mobile's *physical* capture (Xvfb resolution, ffmpeg `-video_size`, and the
final MP4) is 804×1748 — sharp output, well under the app's own 960px
`kDesktopBreakpoint` (`lib/features/design_system/theme/breakpoints.dart`).
But Flutter's `MediaQuery` doesn't see that: `GDK_SCALE=2` plus a *halved*
`LOTTI_WINDOW_SIZE` (402×874, matching `proDevice`'s real phone logical
size) makes Flutter render at the correct real-phone *logical* width, the
same way a real HiDPI phone reports a smaller logical size than its pixel
count. This distinction is layout-critical, not cosmetic — width-based
breakpoints narrower than 960px (e.g. bottom sheets vs. centered dialogs
below 560px) only render correctly at the true 402px logical width; at
804px logical they'd render in their desktop/tablet shape even though the
bottom nav (which only checks 960px) looks right. Output gets a `_mobile`
suffix (`<scenario>_<locale>_mobile.mp4`). The TTS manifest
(`<scenario>_<locale>.manifest.json`, no device suffix) is shared between
both builds of the same (scenario, locale): narration is device-independent,
so there's no reason to re-synthesize it.

Scenario tests read `LOTTI_TUTORIAL_DEVICE` via
`tutorial_harness.dart`'s `tutorialDeviceIsMobile()` to branch only where
mobile and desktop genuinely diverge in the real app — e.g.
`category_setup` finds the create action by icon (`DesignSystemFloatingActionButton`)
on mobile vs. by its visible label on desktop's header button; `task_cover_art`
pops back to the task list with `GlassBackButton` before scrolling it into
view, since mobile's single-screen stack — unlike desktop's persistent
split view — doesn't keep the list mounted alongside the open task. Most
scenarios (`create_task_from_audio`, `task_filters`, `task_coding_prompt`)
need no changes at all: the bottom nav renders the same real text labels as
the desktop sidebar, so existing `find.text(...)` finders keep working.

The docs-site `TutorialVideo` component follows the same shared
`screenshotViewportStore` as `ManualScreenshot`
(`docs-site/src/components/ManualScreenshot/viewportPreference.mjs`) — one
mobile/desktop toggle drives both screenshots and videos on a page, and a
first-time visitor's real device width (`matchMedia`/`innerWidth` against
the same 960px breakpoint) picks the initial default before any manual
toggle is stored.

Requirements:

- `.env` at the repo root with `GEMINI_API_KEY`, `MELIOUS_API_KEY`,
  `MELIOUS_BASE_URL` (never committed), plus `ELEVENLABS_API_KEY` for
  narrating with ElevenLabs (see "TTS engines" below).
- A sibling **OpenMontage** checkout at `../OpenMontage`, set up and pinned
  per `config/openmontage.pin`.
- Host packages: `Xvfb`, `ffmpeg`, `pactl`/`paplay` (PipeWire or PulseAudio),
  `x11-utils`. Flutter via `fvm`.

## Publishing to Cloudflare R2

```sh
make tutorial_video_publish TUTORIAL_SCENARIO=create_task_from_audio TUTORIAL_LOCALE=de
```

Uploads the already-built `build/tutorial_videos/<scenario>_<locale>.mp4` to
R2 under `tutorial-videos/<scenario>_<locale>.mp4` and prints its public URL,
for embedding in the docs site. See `tutorial_videos/publish.py`.

One-time setup:

1. In the Cloudflare dashboard: R2 -> **Manage R2 API Tokens** -> Create API
   Token, scoped to the target bucket, permission "Object Read & Write".
   Yields an Access Key ID + Secret Access Key (S3-compatible; shown once).
2. R2 -> bucket -> Settings -> **Public Access** -> enable the r2.dev
   development URL (fine for docs embeds; Cloudflare notes it's rate-limited
   and not meant for high-traffic production — move to a custom domain if
   that becomes a problem).
3. Add to `.env` (never committed): `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`,
   `R2_SECRET_ACCESS_KEY`, `R2_BUCKET_NAME`, `R2_PUBLIC_BASE_URL` (the r2.dev
   URL from step 2, e.g. `https://pub-xxxxxxxx.r2.dev`).
4. `boto3` (plus `pyyaml`, since a fresh venv won't have the system
   interpreter's packages) — the one exception to this toolchain's
   otherwise stdlib-only dependency policy: correctly signing authenticated
   S3 requests by hand is a real source of subtle bugs, unlike the simple
   API-key calls the TTS adapters make. This host has an externally-managed
   system Python (PEP 668), so these install into a scoped venv instead of
   globally:
   ```sh
   cd tools/tutorial_videos
   python3 -m venv .venv
   .venv/bin/pip install boto3 pyyaml
   ```
   Run `publish` through that interpreter (`make` uses plain `python3` on
   PATH, so either activate the venv first or call
   `.venv/bin/python -m tutorial_videos publish ...` directly).

## Architecture

```mermaid
flowchart LR
    subgraph cloud [Cloud]
        GTTS[Gemini or ElevenLabs TTS]
        MEL[Melious: Voxtral chat + Qwen thinking]
    end
    subgraph host [Host orchestrator - python3 -m tutorial_videos]
        SC[config/scenarios/*.yaml\nper-locale narration + dictation] --> TTS[tts pre-pass\ncontent-hash cache\ndurations manifest]
        TTS --> GTTS
        TTS --> BUILD[build command]
        BUILD --> XV[session.XvfbDisplay :99 1280x720]
        BUILD --> MIC[session.VirtualMic\nnull sink = default source]
        BUILD --> CAP[session.ScreenCapture\nffmpeg x11grab, -draw_mouse 0\nrecords start epoch]
        BUILD --> DRIVE[fvm flutter drive\nGDK_BACKEND=x11]
        TL[timeline.json\nsteps + waits + zero epoch] --> WARP[timewarp.py\nplan fast segments]
        WARP --> COMP[compose.py -> om_compose_driver.py\npinned OpenMontage, headless]
        CAP --> COMP
        TTS --> COMP
        COMP --> MP4[scenario_locale.mp4\nffprobe-validated]
    end
    subgraph app [Real app - integration_test/tutorial]
        DRIVE --> H[TutorialAppHarness\nreal services incl. AGENT RUNTIME\nin-memory DBs, penguin world seeded]
        H --> D[TutorialDriver\nmanifest-paced steps\ncursor + HUD overlay]
        D -->|paplay dictation clip| MIC
        D -->|writes| TL
        D -->|records via parecord| MIC
        D -->|transcription + agent wake| MEL
    end
```

### The scenario flow (what the viewer sees)

```mermaid
sequenceDiagram
    participant U as Overlay cursor (fake user)
    participant A as App
    participant M as Melious cloud
    U->>A: click "Tasks" rail item
    U->>A: click + FAB — empty task opens
    Note over A: harness assigns category + task agent<br/>(auto-updates set-and-verified)
    U->>A: click mic, click record
    U-->>A: dictation clip plays through virtual microphone
    U->>A: click STOP
    A->>M: chat-endpoint transcription (speech dictionary in prompt)
    M-->>A: transcript appears ON the task (fast-forwarded wait)
    A->>M: transcription-complete wake (Qwen thinking model)
    M-->>A: change-set card: title + checklist proposals
    U->>A: click "Confirm all" — title + checklist land
    U->>A: check off the first item
```

### The timeline is the synchronization contract

Narration length differs per locale, cloud latency varies, and waits get
fast-forwarded — so nothing is synced in real time:

1. The **TTS pre-pass** (`tts/`) renders narrator + user-voice clips (Gemini
   or ElevenLabs TTS, cached by content hash) and writes a **manifest** with
   measured durations.
2. The **Dart harness** paces each step to
   `max(min_duration, narration + pad)`, records every pure-wait span longer
   than 3s (`pumpUntil` instrumentation), and emits **`timeline.json`**:
   actual step boundaries, wait spans, and `zero_epoch_ms`.
3. **`timewarp.py`** plans a piecewise-speed edit: wait footage accelerates
   (up to 8×, 0.6s readable lead-in) while narration stays at 1× — speeds are
   clamped so a step's narration always finishes before the next step's
   narration starts (no overlapping voices, pure functions, unit-tested).
4. **`compose.py`** trims the capture head
   (`zero_epoch − capture_start_epoch`), renders the warp (ffmpeg
   `trim/setpts/concat`), remaps narration starts through the warp, and hands
   everything to **OpenMontage** (`om_compose_driver.py`: `AudioMixer
   full_mix` + `VideoCompose compose`, executed headlessly with OpenMontage's
   own venv, approval gates bypassed). ffprobe validates duration,
   resolution, and audio.

### On-screen overlays (harness-drawn, part of the capture)

- **Cursor** (`TutorialCursorLayer`): synthetic taps don't move the real X
  pointer, so the harness draws its own — `TutorialDriver.tapLikeUser` glides
  it with easing and pulses on press; capture hides the real cursor
  (`x11grab -draw_mouse 0`).
- **Real-time HUD** (top-center chip, tabular figures): shows actual elapsed
  wall time, refreshed every frame via `TutorialDriver.tick()`. Because it
  shows REAL time, it visibly races during fast-forwarded waits — the
  honesty cue that the wait happened.

### The app-side harness (`integration_test/tutorial/`)

`TutorialAppHarness` boots the production `MyBeamerApp` shell on a real getIt
graph (real `PersistenceLogic`, `JournalDb`, `AiConfigRepository`, real audio
recorder, **real agent runtime** — `agentInitializationProvider` is NOT
stubbed) with in-memory databases and a temp documents directory — no dev
data is touched. Seeded state:

- the **Intergalactic Penguin Logistics** world
  (`test/helpers/manual_demo_world.dart`) through real repositories, with a
  `categoryTransform` hook (speech dictionary, default template/profile);
- **AI config**: Melious provider (env creds), Voxtral transcription model,
  Qwen thinking model (tool calling), and an inference profile wired to both
  — mirroring the dev app's proven Melious profile;
- the **UI language** (`MANUAL_LANGUAGE` settings row — the shell ignores
  test locale overrides);
- suppression of the AI-onboarding auto-modal.

The scenario test creates the task via the real + FAB, then (because
unfiltered lists create category-less tasks) assigns the category and creates
the task agent through the same services production uses
(`JournalRepository.updateCategoryId`, `TaskAgentService.createTaskAgent`),
and **set-and-verifies** `updateAutomaticUpdates(enabled: true)` — twice,
because the agent's initial wake can clobber an early write with a stale
config snapshot. Without that flag the transcription-complete wake never
re-runs the agent and no proposals appear.

`TutorialDriver` provides manifest-paced `step()`s, `tick()` (frame render +
HUD refresh), live `pumpUntil*` helpers with wait-span recording,
viewport-sweep scrolling (list rows are virtualized; pass **vertical**
scrollable finders — chip rows swallow drags), `tapLikeUser`, `speakIntoMic`
(`paplay` into the sink), timeline emission, and **failure-time screenshots**
to `LOTTI_SCREENSHOT_DIR` — the single most useful debugging tool this
project has.

Wall-clock pacing is intentional (video driver, not a CI unit test) — exempt
from the fake-time policy, see `test/README.md`.

## Hard-won constraints (do not "simplify" these away)

- **`flutter drive`, not `flutter test`**: `flutter test` runs integration
  tests without ever mapping a window — nothing to record.
- **`GDK_BACKEND=x11` + empty `WAYLAND_DISPLAY`**: otherwise GTK opens the
  app on the host Wayland session instead of the Xvfb display.
- **Prompts to Voxtral must be in the audio's language** — with an English
  prompt it *translates* German audio instead of transcribing it.
- **Assert transcript keywords, not exact strings** — chat-endpoint
  transcription is near-verbatim, not verbatim.
- **`AgentConfig.automaticUpdatesEnabled` defaults to OFF** and early writes
  race the initial wake — always set-and-verify.
- The recording modal's stop control is unkeyed — tap the localized
  STOP/STOPP label; generic gesture matching hits CANCEL and opens a
  discard dialog.
- Widget keys are duplicated across offstage tab stacks — scope finders to
  the visible page AND `.hitTestable()`; `.first`-wrapped finders throw on
  `evaluate()` when empty.
- Pump at ~16ms during every hold/wait — sparse pumping renders app
  animations at ~10fps, which reads as mushy cross-fades on video.
- Start the timeline only after startup settles — the Logbook auto-select
  navigates on its own right after boot.
- **A capture can drift off the app's clock** — under load x11grab once
  wrote a 234s file for 181s of app time, and the picture lagged the
  narration by almost a minute while every other check passed. `compose.py`
  (`check_capture_length`) now refuses a capture more than 3s or 5% off the
  head plus the timeline; the fix is to rebuild that video.
- **OpenMontage output is stream-deterministic, not byte-identical** —
  compare decoded streams (`ffmpeg -f framemd5`), never file hashes.

## The App Store preview reuses the narration

`make store_preview_ios` narrates the App Store App Preview with this
workbench: `config/scenarios/app_store_preview.yaml` is its script, and
`tool/store_screenshots/ios_preview.sh` runs the same `tts` pre-pass, in the
same narrator voice, on it. It is **not a tutorial scenario** — there is no
`integration_test/tutorial/app_store_preview_tutorial_test.dart`, so
`make tutorial_video` cannot build it. The walk is
`integration_test/store_preview_test.dart` on an iOS simulator, in real time:
no Xvfb, no virtual microphone, no time warp and no OpenMontage.
`tutorial_videos/app_preview.py` takes the manifest from there — each beat's
floor by `TutorialDriver.step`'s rule, handed to the walk as a dart-define;
the cut and every line placed from the timeline the walk writes, in epoch
milliseconds, since a simulator shares its host's clock; one narration track
rendered in the standard library for `app_preview.sh` to cut with the
picture. Its step ids are the walk's `_beatIds`, and
`tests/test_app_preview.py` fails when the two drift apart.

A scenario's `dictionary` is optional for this reason: required once a
scenario dictates or declares one, absent from a script that seeds nothing.
The recipe is in
[knowledge/conventions/screenshots.md](../../knowledge/conventions/screenshots.md#the-app-preview-is-the-same-world-walked-by-touch).

## The onboarding scenario starts empty

`onboarding_first_run` records the real first-run flow, so it is the one
scenario that boots with **no demo world and no provider**
(`seedDemoWorld: false`, `aiConfigs: const []`) and lets the FTUE welcome
open by itself (`autoShowOnboarding: true`). The Melious key it pastes comes
from `MELIOUS_API_KEY`; the field stays obscured and the test asserts that
before and after typing, so the published video only ever shows dots. The
harness registers the onboarding metrics store (in memory) because the
welcome flow records its funnel events through it from getIt. The first task
is dictated on the real task page the areas step opens — the page's own
microphone and recording strip, with the companion's guide above the task's
content.

## Adding a scenario or locale

- **Locale**: add the locale's blocks to the scenario YAML (title, per-step
  narration, dictation text, dictionary) and per-stream styles in
  `voices.yaml` — `validate` fails loudly on any gap. App-side plumbing
  follows `LOTTI_MANUAL_LOCALE` (same mechanism as manual screenshots).
- **Scenario**: new YAML in `config/scenarios/` (mirroring the schema
  documented in `create_task_from_audio.yaml`) + a matching
  `integration_test/tutorial/<scenario>_tutorial_test.dart` built on
  `TutorialAppHarness`/`TutorialDriver`. Iterate with
  `python3 -m tutorial_videos build` and read the failure screenshots.

Full step-by-step runbook: `.claude/skills/tutorial-videos/SKILL.md`.

## TTS engines

`config/voices.yaml` configures each engine's model and its two voices
(narrator, user voice); its `engine:` is the default, and `tts`/`build
--tts-engine <name>` overrides it for one run — the way to hear a scenario
in both before switching the default:

```sh
python3 -m tutorial_videos build --scenario category_setup --locale de --tts-engine elevenlabs
```

| Engine | Adapter | `.env` key | Delivery is set by |
|---|---|---|---|
| `gemini` (default) | `tts/gemini.py` | `GEMINI_API_KEY` | a spoken style instruction per locale (`style:`) |
| `elevenlabs` | `tts/elevenlabs.py` | `ELEVENLABS_API_KEY` | the voice and its ElevenLabs `voice_settings` (`settings:`) |

Both return 24 kHz mono PCM, wrapped into WAV by `tts/base.py`. ElevenLabs
uses `eleven_multilingual_v2`, which reads the language off the text, so one
voice narrates every locale. Clips are cached per engine, model, voice,
style and settings — switching engines back and forth never re-synthesizes,
and a voice without settings keeps the cache key it had before settings
existed. Both builds of a scenario write the same output name, so the second
overwrites the first: copy the MP4 away before building the other.

## Talking avatar

A narrator with a face: a cartoon character in a round badge presents the
narration from a corner of the video. It does not just move its mouth: it
nods on stressed syllables, re-poses its head for each phrase, lifts its
brows for emphasis, breathes, darts its eyes, and in a pause watches the app
before turning back to the viewer. Pip, a penguin, is the default; Theo, a
man in round glasses, presents the onboarding. Stdlib-only (plus ffmpeg), in
`tutorial_videos/avatar/`:

```mermaid
flowchart LR
    MF[manifest + timeline] --> NT[narration_track.narration_levels\nnarrator clips on the warped clock]
    NT --> LV[per-frame loudness]
    WAV[a plain WAV] --> FL[lipsync.frame_levels\nRMS per video frame] --> LV
    LV --> AC[acting.act\nphrases, stresses, glances,\nsprings, blinks]
    AC --> PO[poses\nmouth, eyes, gaze, brows]
    AC --> MO[motion\nhead roll, head/face/body offsets]
    CH[characters.py\nbody, head, face layers] --> LA[render.render_layers\nstill layers, drawn once]
    CH --> FI[render.render_pose_images\none face image per distinct pose]
    PO --> FI
    PO --> FC[render.write_concat\nffconcat: one entry per run]
    FI --> FC
    MO --> CM[render.write_commands\nsendcmd: per-frame moves]
    LA --> FF[ffmpeg: rotate, overlay,\nround mask, scale down, slide in]
    FC --> FF
    CM --> FF
```

- **The characters** (`characters.py`) are Pip, a penguin from the demo
  world whose beak does the talking, and Theo, head and shoulders of a man
  with side-swept hair, round glasses, light stubble and a mustard crewneck.
  A character is data split into layers the renderer moves on their own: a
  `body` that only breathes, a `head` that rolls about the neck `pivot`, and
  the face on top — `features`, `brows`, open/closed eyes and four mouth
  shapes — which rolls with the head and slides a little further when it
  turns, reading as a three-quarter turn. A `Pose` picks mouth, eyes, a gaze
  from `GAZES` and lifted brows. `CHARACTERS` names the characters.
- **Which character** a video gets: the scenario's optional `avatar:` key
  (`onboarding_first_run.yaml` says `theo`), else Pip. `build
  --avatar-character` overrides the scenario for one run; `avatar-preview`
  and `avatar-overlay` take `--character`.
- **What it lip-syncs to** (`narration_track.py`): the narrator clips
  alone, each dropped at its step's warped start through the same
  `timewarp.plan_segments` as `compose.py` and `captions.py`. The narration
  mix beside the video also carries the dictation — the "user" speaking
  into the app — so syncing to that file would make the avatar mouth the user's
  words too; the manifest's clips are read instead, and the dictation clip
  is never opened.
- **Lip-sync** (`lipsync.py`) is loudness-driven: each frame's RMS, relative
  to the 95th percentile of the frames above a small noise floor — the
  track's own speech, however little of a mostly-silent tutorial it covers —
  picks the mouth level, so it works on any WAV without word timings. The
  mouth only closes after two quiet frames, so it doesn't snap shut between
  syllables.
- **Acting** (`acting.py`) reads the same loudness for its structure:
  phrases (speech with gaps under 0.3 s merged) and stresses (sharp rises).
  Each phrase gets its own head tilt, alternating sides, and a slight turn;
  each stress kicks a springy nod, the strongest also a brow lift. A silence
  of a second or more is spent watching the app — eyes down-left, head
  turned — with a look back at the viewer every few seconds and small nods,
  and the avatar faces the viewer again just before it speaks. Blinks come
  at random, at every phrase start and on every glance. Damped springs give
  every move ease, overshoot and settle; all of it is seeded, so a rebuild
  acts identically.
- **Rendering** (`render.py`) never draws frames in Python. The still layers
  are drawn once at twice the badge size, the head and face on a canvas half
  as large again and centred on the neck pivot (so nothing clips when it
  rolls); one face image per distinct pose (a few dozen) goes into an
  ffconcat list. The motion becomes an ffmpeg `sendcmd` file that rotates
  and shifts the layers every frame; ffmpeg composites them, clips the badge
  round, scales it down (whole supersampled pixels become smooth sub-pixel
  motion) and slides it in from its edge after a beat. A three-minute video
  costs about a minute.

```sh
# Pip saying a WAV, as a square preview -> build/tutorial_videos/avatar/avatar_pip.mp4
python3 -m tutorial_videos avatar-preview --wav narration.wav
# The same for Theo -> avatar_theo.mp4
python3 -m tutorial_videos avatar-preview --wav narration.wav --character theo
# Pip (or --character theo) in the corner of a built tutorial, lip-synced to the narrator clips its
# manifest and timeline name (found beside the video) -> <stem>_avatar.mp4
python3 -m tutorial_videos avatar-overlay --video build/tutorial_videos/category_setup_en.mp4
# Or as part of the build, under the video's own name (publish and the docs
# site need no change): `make tutorial_video TUTORIAL_AVATAR=1`
python3 -m tutorial_videos build --scenario category_setup --locale en --avatar
```

The badge is 22% of the video height (desktop and mobile get the same
proportions) and sits **top right** by default: bottom right covers the
form's primary button on desktop (Create, Save) and the bottom navigation on
mobile, while the top row holds only the page title on the left and the
real-time HUD in the centre. `--position` / `--avatar-position` take
`top_right`, `top_left`, `bottom_right` or `bottom_left`. The overlay always
ends with the tutorial: the badge track is built one frame longer than the
video and cut there (`shortest=1`) — without that, ffmpeg freezes the
tutorial's last frame for as long as the badge track runs. The output may
hold one more frame than the input: the composed video's first frame sits a
few milliseconds in, and the overlay re-stamps from zero.

For a video without a manifest and timeline, `avatar-overlay --narration
<wav>` (or, those files missing, `<stem>.narration.wav` beside the video)
syncs to a WAV instead — including whatever that WAV carries.

## Tests

`tests/` (stdlib `unittest`, no network): scenario validation, TTS caching,
manifest shape, time-warp planning, the App Preview's pacing, cut and
narration placement, both TTS adapters with HTTP patched out
(`test_tts_*.py`), and the avatar (`test_avatar_*.py`, one file per module),
plus `test_main.py` for the CLI wiring. The avatar's two
end-to-end ffmpeg tests skip themselves when `ffmpeg`/`ffprobe` are not
installed. Run from `tools/tutorial_videos`:

```sh
python3 -m unittest discover -s tests
```
