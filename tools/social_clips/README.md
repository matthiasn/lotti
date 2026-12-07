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
  sync --> stage[stage.html<br/>her, the screen, the captions]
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

`id`, `language`, the ElevenLabs `voice`, `beats`, and optionally `end`: the
card after her last word, with a `title`, a `link` and a `line` (a line break in it is kept). A beat:

| Key | |
|---|---|
| `id` | its name |
| `say` | what she says. All beats are read in one take, in order. |
| `layout` | `full`: she fills the frame. `corner`: she stands beside a window onto the screen in `ui`, her words next to her. |
| `scene` | the background: `park` or `home` |
| `ui` | the screen beside her: an image beside the brief, a capture in the clip's `build/social_clips/<id>/ui/` folder (see below), or a case id of the manual's screenshots (`docs-site/metadata/screenshot-cases.json`), which show the penguin demo world |
| `focus` | the part of the screen she is talking about, `[left, top, width, height]` as shares of the screenshot. The window slides there, a ring picks it out and the rest dims. |
| `voice` | whose doing the ring points out, in Lotti's own colours: `user` (teal, default) or `agent` (violet) |
| `headline` | large words over the scene while a `full` beat is spoken; beats in a row that share a headline hold it, and a caption that says the same steps aside |
| `logos` | a row of app-icon tiles over the scene for the length of a `full` beat, each `{image, name}`. The tiles shrink to fit when there are many. The images are found like `ui` and are not kept in this repository: they are other companies' marks, so whoever renders a clip fetches them into the clip's `ui` folder (the walk in the park names five, `logos/claude.svg` to `logos/pi.svg`) and answers for using them. |
| `mood` | her face: `calm` (default), `bright`, `proud`, `delighted`, `skeptical`, `stern`. A mood's bounce is kept to the moment it sets in. |
| `gesture` | played once as the beat starts: `wave`, `openBoth`, `thumbs`, … |

A line that changes layout or focus half way is two beats (`proposal` and
`ask`, `handoff` and `cutaway` in the walk in the park).

Captions are made from what she says: a sentence, or its clauses when it is
longer than two lines, each shown from the moment it is spoken. "Lotti" is
set in teal.

## Her own task on the screens

The manual's screenshots show the penguin demo world. A clip whose narrator
talks about a task of her own tells its story: a file in `stories/` that maps
the demo world's English wording to the clip's (`stories/walk_in_the_park.json`
turns the habitat inspection into the knitting club's sign-up sheet). The
task and recorder screenshot suites read it from `LOTTI_CLIP_STORY` (no other
suite does) and draw the same
screens with those words, into the clip's `ui` folder:

```sh
export LOTTI_CLIP_STORY=$PWD/tools/social_clips/stories/walk_in_the_park.json
export LOTTI_SCREENSHOT_DIR=$PWD/build/social_clips/walk_in_the_park/ui
fvm flutter test test/features/tasks/ui/widgets/task_manual_screenshots_test.dart \
  --name "mobile task (agent suggestions|agent expanded|AI skills) — dark"
fvm flutter test \
  test/features/speech/ui/widgets/recording/audio_recording_manual_screenshots_test.dart --plain-name mobile
```

A beat then names the capture, e.g. `"ui": "task_agent_suggestions_mobile_dark.png"`.
A story changes words only: the task keeps the demo task's shape (its chips,
two proposals, four checklist items), and in a story the AI menu offers the
prompt skill instead of the photo inspection. A demo text that is reworded
drops out of the story without a warning, so look at the captures.

## What it does not do yet

- The screens are stills. Moving UI (recorder bars, a tap, a checklist ticking
  off) needs frames captured from widget tests, as the walk-in-the-park script
  plans; a beat would then name a frame sequence in `ui`.
- The pull request with its before and after pictures, and the finished
  coding prompt with its copy button, have no capture yet; the walk in the
  park shows the agent's report and the AI menu in their place.
- The scenes are two flat drawings in `stage.html`.
- Her skin is a step darker and warmer than the rig's palette (`SKIN` in
  `stage.html`); the rig itself is unchanged.
- Square and landscape use the same parts in other places; they are checked
  with stills, the vertical format with whole renders.

## Needs

ffmpeg, `uv`, Playwright's Firefox (`uv run --with playwright playwright
install firefox`), and `ELEVEN_LABS_API_KEY` in the environment or in the
repository's `.env`. Tests: `python3 -m unittest tools/social_clips/test_social_clips.py`.
