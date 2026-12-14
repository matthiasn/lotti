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
to ElevenLabs again. The voice is brought towards -14 LUFS as the video is
written, the loudness the platforms play at.

The mouth shapes come from [Rhubarb Lip Sync](https://github.com/DanielSWolf/rhubarb-lip-sync),
which listens to the voice. It must be on the PATH or named in `RHUBARB`:
without it a render stops before anything is sent to ElevenLabs. There is no
guessing the mouth from the text. Only `--placeholder`, whose tones are not
speech, moves the mouth by loudness.

The narrator, the ElevenLabs call and the lip sync are not copied here. They
are used in place from `../enablement_workshop/elearning` (`narrator/grandma`,
`tools/narrate.py`, `tools/analyse.py`); `ELEARNING_DIR` names another
location.

## The brief

`id`, `language`, the ElevenLabs `voice`, `beats`, and optionally `end`: the
card after her last word, with a `title`, a `link` and a `line` (a line break in it is kept).
`outfit` gives her other clothes for a clip: a colour like `#8E5BA8` for any of `dress`,
`cardigan` and `scarf`, their `Shade` and `Light`, and `scarfDot`; what it leaves out stays
as the narrator has it. A beat:

| Key | |
|---|---|
| `id` | its name |
| `say` | what she says. All beats are read in one take, in order. |
| `layout` | `full`: she fills the frame. `corner`: she stands beside a window onto the screen in `ui`, her words next to her. |
| `scene` | the background: `park`, `home`, or `walk`, the park going by while she rises and falls with her steps |
| `ui` | the screen beside her: an image beside the brief, a capture in the clip's `build/social_clips/<id>/ui/` folder (see below), or a case id of the manual's screenshots (`docs-site/metadata/screenshot-cases.json`), which show the penguin demo world |
| `focus` | the part of the screen she is talking about, `[left, top, width, height]` as shares of the screenshot. The window slides there, a ring picks it out and the rest dims. |
| `voice` | whose doing the ring points out, in Lotti's own colours: `user` (teal, default) or `agent` (violet) |
| `headline` | large words over the scene while a `full` beat is spoken; beats in a row that share a headline hold it, and a caption that says the same steps aside |
| `logos` | a row of app-icon tiles over the scene for the length of a `full` beat, each `{image, name}`. The tiles shrink to fit when there are many. The images are found like `ui` and are not kept in this repository: they are other companies' marks, so whoever renders a clip fetches them into the clip's `ui` folder and answers for using them. |
| `mood` | her face: `calm` (default), `bright`, `proud`, `delighted`, `skeptical`, `stern`. A mood's bounce is kept to the moment it sets in. |
| `gesture` | played once as the beat starts: `wave`, `openBoth`, `thumbs`, … |
| `dictate` | `true` on a `full` beat: what she says is what she tells Lotti. Her words come up one by one under a recorder's strip as she speaks them, in the caption's place. |
| `playback` | `true` on a `corner` beat: Lotti reads this line aloud, not she. It is spoken in the same take, sounds as from a phone's speaker, and is captioned in the agent's violet; her mouth rests while she listens. |
| `frames` | on a `corner` beat: the folder of pictures the app drew of this screen, one for every frame (see "A screen that moves"). `ui` stays the still a placeholder run shows. |
| `card` | `true` on the last beat: the end card comes up as she starts it, so she says its line over it and the clip does not end in silence |

A line that changes layout or focus half way is two beats (`proposal` and
`ask`, `message` and `handoff` in the walk in the park). A screen held for
more than about four seconds reads as a stall: give a long line a second
beat with a focus of its own (`payoff` and `read`).

Captions are made from what she says: a sentence, or its clauses when it is
longer than two lines, each shown from the moment it is spoken. "Lotti" is
set in teal. Over a scene her words stand on a dark card, as her dictation
does; beside a screen the ground is dark already and they need none.

While she fills the picture her frame runs off its foot, so she is cut by
the edge of the video and never fades out over the scene. The foot of the
picture is darkened by multiplying, which keeps the scene's colour; black
laid over grass turns to mud.

## Her own task on the screens

The manual's screenshots show the penguin demo world. A clip whose narrator
talks about a task of her own tells its story: a file in `stories/` that maps
the demo world's English wording to the clip's (`stories/walk_in_the_park.json`
turns the habitat inspection into the knitting club's sign-up sheet,
`stories/birthday_party.json` into a grandson's birthday party, and
`stories/duck_pond.json` into task documents for Lotti itself, which Lotti
writes and updates; each has a brief of the same name). A brief that tells
another's story names it in `story`: `briefs/duck_pond_full_circle.json` takes
the duck pond's on to the pull request coming back. The task, recorder,
summary card and task document screenshot suites read the story from
`LOTTI_CLIP_STORY` (no other suite does) and draw the same screens with those
words, into the clip's `ui` folder:

```sh
export LOTTI_CLIP_STORY=$PWD/tools/social_clips/stories/walk_in_the_park.json
export LOTTI_SCREENSHOT_DIR=$PWD/build/social_clips/walk_in_the_park/ui
fvm flutter test test/features/tasks/ui/widgets/task_manual_screenshots_test.dart \
  --name "mobile (task (agent suggestions|agent expanded)|clip task pull request \w+|clip task document \w+) — dark"
fvm flutter test \
  test/features/speech/ui/widgets/recording/audio_recording_manual_screenshots_test.dart --plain-name mobile
fvm flutter test test/features/agents/ui/ai_summary_card/screenshots_test.dart \
  --name "pro clip companion stage dark"
fvm flutter test test/features/documents/ui/task_document_page_manual_screenshots_test.dart \
  --name "mobile clip task document page — dark"
```

What a story adds to the task's captures:

- **Her on the summary card.** Her bust on the card and, on its right, the
  button that reads the summary aloud. In every clip capture she is drawn as
  the narrator is, in the pitch videos' outfit and with their blue eyes
  (`clipCompanionOverrides`); the app's own default is brown. The companion is
  behind the `enable_companion` flag in the app.
- **A project.** A story that words `No project` puts the task in a project of
  that name, so the breadcrumb reads `Lotti / Documents`.
- **A coding prompt, asked for out loud.** The agent's proposal of the
  document on its card, with the writing skill and the model to confirm and
  Generate (`task_document_proposal_mobile_dark.png`), and the written prompt
  among the task's documents (`task_document_written_mobile_dark.png`). The
  story words `Coding prompt: Habitat roll-call export`, its request and its
  one-liner. Coding prompts are documents now; the entry AI menu no longer
  offers one, so no clip shows it.
- **A pull request on the task's page**, titled by the story's wording of
  `Track pull requests`: while its checks run, once they passed, and merged
  (`task_pull_request_<state>_mobile_dark.png`), the page held at one height.

The summary card suite draws the stage her bust opens
(`pro_manual_clip-stage_dark.png`), and the document suite a task document as
the agent left it (`task_document_clip_page_mobile_dark.png`); task documents
are behind the `enable_task_documents` flag in the app.

### A screen that moves

On a `playback` beat the app's own figure reads the line, so that screen is
not a still: the app draws it once for every frame of the clip. A beat names
the folder in `frames`, and the beats after it that name the same folder run
on from it (she listens, then she is seen reacting); a folder is one run, so
beats apart from it name another. It takes two passes,
because the pictures follow the voice:

1. Render. The voice and its mouth shapes are made, the tool writes
   `ui/<frames>.json` (how many pictures, when she speaks, which shapes), and
   stops with the command for the next step.
2. Run that command. `pro clip companion speaking dark` opens her stage, has
   the player speak with the playhead on each frame's moment and her mouth on
   Rhubarb's shapes, and writes `ui/<frames>/0001.png` onwards.
3. Render again. A voice that was kept keeps its mouth shapes and timings
   too (`lip sync: kept`): Rhubarb never gives the same shapes twice, and new
   ones would make the pictures just drawn stale.

A new take, or a changed `playback`, changes `ui/<frames>.json`: the render
then removes that folder's pictures and stops until they are drawn again.
Nothing on a moving screen is ringed.

A beat then names the capture, e.g. `"ui": "task_agent_suggestions_mobile_dark.png"`.
A story changes words only: the task keeps the demo task's shape (its chips,
two proposals, four checklist items). Two things differ in a story: the AI
menu offers the prompt skill instead of the photo inspection, and the
expanded report's checklist shows all its items, so the ticked ones are seen. A demo text that is reworded
drops out of the story without a warning, so look at the captures.

## What it does not do yet

- The screens are stills. Moving UI (recorder bars, a tap, a checklist ticking
  off) needs frames captured from widget tests, as the walk-in-the-park script
  plans; a beat would then name a frame sequence in `ui`.
- The pull request with its before and after pictures, and the finished
  coding prompt with its copy button, have no capture yet; the walk in the
  park shows the agent's report and the AI menu in their place.
- The scenes are drawings in `stage.html`, lit from the upper left with
  shared gradients and contact shadows, not painted or photographed; trees
  pass on `walk`, clouds, ducks and the kettle's steam move, and the screen
  beside her comes slowly closer.
- What the app's figure reads aloud is the narrator's own voice narrowed to a
  phone's speaker, not the app's voice, and her mouth takes Rhubarb's shapes
  for it, not the ones the app works out from its own clip.
- The recorder's strip over a dictation is drawn by the stage, not captured
  from the app, and its wave follows no sound.
- There is no music.
- Her skin is a step darker and warmer than the rig's palette (`SKIN` in
  `stage.html`); the rig itself is unchanged.
- Square and landscape use the same parts in other places; they are checked
  with stills, the vertical format with whole renders.

## Needs

ffmpeg, `uv`, Playwright's Firefox (`uv run --with playwright playwright
install firefox`), and `ELEVEN_LABS_API_KEY` in the environment or in the
repository's `.env`. Tests: `python3 -m unittest tools/social_clips/test_social_clips.py`.
