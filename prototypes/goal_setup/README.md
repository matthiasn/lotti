# Goal setup, three ways

A playable prototype for choosing how a goal and its habits are set up. It is
not part of the app: nothing under `lib/` imports this folder, no release
builds it, and it has its own `main`. All data is invented. The coach and the
microphone are simulated, and nothing is read from or sent anywhere.

```sh
fvm flutter run -d macos -t prototypes/goal_setup/main.dart    # or a phone
fvm flutter test test/prototypes/goal_setup
```

Set `LOTTI_SCREENSHOT_DIR` on the second command to write every step as an
image, including the shipped setup played by
`current_flow_playthrough_test.dart`.

## What to try

1. Pick a sentence under "What the microphone hears", then a route.
2. **Talk it through**: tap the microphone, then the tick. Do it again to say
   the next sentence. Answer the questions, then "Start this goal".
3. **Pick and fit**: choose a card, set it, "Check it", "Start this goal".
4. **Say it once**: microphone and tick once. Answer in the page, or say a
   change with the microphone.
5. On the goal page, "Prototype: look ahead" lets time pass. "What was made"
   shows the app's own proposal and what it has no place for yet.

"What was sent" in every header shows what the real app would have sent.

## Where things are

| File | What |
| --- | --- |
| `plan.dart` | The plan: production's `GoalHabitProposal` plus what it lacks |
| `phone.dart` | The invented phone, and what starting a plan makes |
| `coach.dart` | Rules that stand in for the language model |
| `recipes.dart` | The ready-made habits |
| `route_talk.dart`, `route_pick.dart`, `route_say.dart` | The three routes |
| `goal_page.dart` | Progress that counts what was done |
| `common.dart` | Plan card, open choices, habit sheet, microphone |

Existing habits are found with production's `matchGoalHabits`, and the widgets
are the design system's. The text is English only.
