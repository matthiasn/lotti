# Granny in four worlds

A 3D prototype: four ad routes for Lotti in one 30-second flight, to compare
and pick from. Three.js from a CDN, no build step, no downloaded models or
pictures: Granny, the scenery, the cards and their photos are all made in code.

| | World | What it says about Lotti | File |
|---|---|---|---|
| 1 | Daylight: a glass gallery over the clouds | your day, at your fingertips | `scenes/daylight.js` |
| 2 | Deep space: surfing the year | the time tunnel | `scenes/time_tunnel.js` |
| 3 | Observatory: her study at dusk | say it once, it becomes a task and stays with you | `scenes/observatory.js` |
| 4 | Living deep: a glowing reef | memories, people and goals connect | `scenes/living_deep.js` |

Each world ends at a gate with the next one already running behind it, and the
last leads back to the first, so the clip loops without a cut.

## Look at it

```sh
python3 -m http.server 8000 -d tools/social_clips/worlds
# http://localhost:8000
```

`1`–`4` jump to a world, space pauses, drag looks around, `H` hides the
buttons, `F` is full screen. `?clean` starts with the buttons hidden and
`?t=12.5` at that second. With reduced motion set in the system, it starts
paused.

## Record it

```sh
uv run --with playwright playwright install firefox   # once
uv run --with playwright tools/social_clips/worlds/render.py
# -> build/social_clips/worlds/four_worlds_vertical.mp4
```

`--format landscape` or `square`, `--world 3` for one world
with its flight out into the next, `--still 18.6` for one picture, `--samples 1` for a quick run without motion blur. It
draws every frame however long that takes, so the clip is smooth on any
machine. It needs `ffmpeg` and a WebGL 2 window; on a box without a screen
start one first:

```sh
weston --backend=headless-backend.so --use-gl --socket=clip &
export WAYLAND_DISPLAY=clip MOZ_ENABLE_WAYLAND=1
```

Clips have no sound. A screen recording of `?clean` in full screen also works
where the machine keeps up.

## Take one further

`core/` is shared, a file in `scenes/` is one world, and `worlds.js` is the
running order. To keep a single world, keep `core/` and its file, and take the
others out of `worlds.js`, imports included; the buttons follow. Its gate then
leads back to itself. A world is a function that returns:

| | |
|---|---|
| `scene`, `look` | what is drawn, and its exposure, colour, bloom and blur |
| `update(t, ambient)` | poses everything. `t` is the world's own time, running from about -1.9 (seen through the gate before) to 7.5; `ambient` keeps going while the tour is paused |
| `aim(camera, t)`, `focus(t, camera)` | the shot: camera keys and what is sharp |
| `target(t)`, `hero` | what free look circles, and the moment a paused jump lands on |

`core/granny.js` sculpts her once and gives each world its own copy; pose her
with hand targets and a look direction. Everything is a function of time, with
no state carried between frames, which is what lets the recorder step through.
