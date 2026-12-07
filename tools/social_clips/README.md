# Social clips

Short videos of Lotti the grandmother ("Smart Granny") for X, LinkedIn and the
like, made from a script with no camera and no manual editing.

```sh
uv run --with playwright tools/social_clips/social_clips.py tools/social_clips/briefs/walk_in_the_park.json
# -> build/social_clips/walk_in_the_park/walk_in_the_park_vertical.mp4
```

| Flag | |
|---|---|
| `--format` | `vertical` 1080×1920 (default), `square` 1080×1080, `landscape` 1920×1080 |
| `--placeholder` | tones in place of a voice: no key, nothing sent to ElevenLabs |
| `--still 12.5` | one PNG of that second, to judge a layout without rendering the video |

## How it works

```mermaid
flowchart LR
  brief[brief.json] --> voice[ElevenLabs, one take<br/>with character timestamps]
  voice --> sync[mouth shapes, beat starts,<br/>caption sentences]
  sync --> stage[stage.html<br/>her, the screen, the caption]
  stage --> video[Firefox frame by frame<br/>+ ffmpeg with the voice]
```

The stage has no clock of its own: `frame(seconds)` draws the picture of that
moment, and the mouth is read from the voice's time. So the render is as fast
as the machine (a 45 second clip in about two minutes), nothing can drift, and
the same brief gives the same video. A script that has not changed is not sent
to ElevenLabs again.

The narrator, the ElevenLabs call and the lip sync are not copied here. They
are used in place from `../enablement_workshop/elearning` (`narrator/grandma`,
`tools/narrate.py`, `tools/analyse.py`); `ELEARNING_DIR` names another
location.

## The brief

`id`, `language`, the ElevenLabs `voice`, and `beats`. A beat:

| Key | |
|---|---|
| `id` | its name |
| `say` | what she says. All beats are read in one take, in order. |
| `layout` | `full`: she fills the frame. `corner`: a bust beside the screen in `ui`. |
| `scene` | the background: `park` or `home` |
| `ui` | the screen beside her: an image beside the brief, a capture in the clip's `build/social_clips/<id>/ui/` folder (see below), or a case id of the manual's screenshots (`docs-site/metadata/screenshot-cases.json`), which show the penguin demo world |
| `mood` | `calm` (default), `bright`, `proud`, `delighted`, `skeptical`, `stern` |
| `gesture` | played once as the beat starts: `wave`, `openBoth`, `thumbs`, … |

A line that changes layout half way is two beats (`handoff` and `cutaway` in
the walk in the park).

## Screens the manual does not have

A screen that is not in the manual's set comes from the widget test that
draws it, written into the clip's `ui` folder. The recorder on its task, which
the walk in the park names as `recording_on_task_mobile_dark.png`:

```sh
LOTTI_SCREENSHOT_DIR=build/social_clips/walk_in_the_park/ui fvm flutter test \
  test/features/speech/ui/widgets/recording/audio_recording_manual_screenshots_test.dart --plain-name mobile
```

## What it does not do yet

- The screens are stills. Moving UI (recorder bars, a tap, a checklist ticking
  off) needs frames captured from widget tests, as the walk-in-the-park script
  plans; a beat would then name a frame sequence in `ui`.
- The scenes are two flat drawings in `stage.html`.

## Needs

ffmpeg, `uv`, Playwright's Firefox (`uv run --with playwright playwright
install firefox`), and `ELEVEN_LABS_API_KEY` in the environment or in the
repository's `.env`. Tests: `python3 -m unittest tools/social_clips/test_social_clips.py`.
