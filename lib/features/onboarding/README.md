# Onboarding

Onboarding is a new user's first few minutes with Lotti. Its whole job is to get
them to one moment: speak a thought, and watch it become a structured task.

## What it does for the user

- **Explains the promise, then delivers it.** Four panels, each asking for one
  thing — a short welcome, the one key, pasting it, picking areas — and then
  the app itself: not a tour of menus, and nothing optional on the way. Her
  look and her voices are settings, in Settings › Companion and Settings ›
  Speech.
- **Makes the first task on the real task page.** Picking the areas closes
  the welcome onto a blank task in the first of them that transcribes
  recordings and lets its agent act (none, and the welcome just closes) —
  the same page every
  task has, with nothing on it that is not there the next day. The only
  addition is the companion with a few words above the task's content: she
  points at the page's own microphone, listens, says the task
  agent is at work, and says so once the task has its title. She can be
  closed at any point, and the task stays.
- **Or starts with a resolution.** "Make a resolution" on the areas step
  creates the same areas and opens the guided setup of a goal in place of the
  first task. Either way, the provider just connected becomes the default
  profile under Settings › AI Settings when none was chosen, so that setup has
  a model to run on.
- **Looks the same from step to step.** In the welcome she stands in one
  place, her speech bubble under her says what the step is about, and the
  step's own content sits in a tray below with the main button at its foot.
  Three segments at the top show how far along the key, the areas and the
  first task are.
- **Hears her for the first time when the key works.** She thinks while the
  key is checked and, once it is connected, the areas open with her first
  words, in the provider's own voice where it has one (Mistral's Voxtral). No
  screen sits in between just to be tapped away.
- **Offers an account where there is one.** A build with an account service
  leads with *Continue with email*: an address and the code sent to it. If the
  account includes AI, the areas come next and no key is needed; otherwise the
  key does. Skipping it costs nothing, and the own key stays one tap away. See the [account feature](../account/README.md).
- **Says what it takes: one API key.** The connect step leads with one
  recommended provider, Mistral, already chosen, whose single key covers
  thinking, transcription and the voice; the others sit behind a disclosure.
  A card chooses a provider and the main button goes on with it. TinyASR, the
  one without a server or a key, asks which language you speak and downloads its
  speech model instead; it
  transcribes in the areas but runs no agent there.
- **Never traps anyone.** Every step has the same close button. Closing before
  a key is connected persists nothing and keeps the offer available later.
- **Does not nag.** The welcome auto-shows a small number of times within a fixed
  window and then stops. Completing it retires the offer entirely.
- **Has a face.** The companion leads it, whether or not she is switched on
  elsewhere: she introduces herself on the welcome, recommends the one key,
  and on the task page waves the user on, listens while they record, thinks
  while the task agent works and celebrates when the task has its title. Her
  lines are speech bubbles in the welcome and a short text beside her on the
  task page. Where
  the on-device voice is already installed she says the headlines aloud. On a
  first run it is not, so she is silent until the key works, and after that
  too unless the connected provider gives her a cloud voice.
- **Can be replayed on purpose.** Settings › Onboarding reopens it any time.
- **Sets up areas with real consent.** Creating the first areas is also where
  automatic transcription and image analysis are switched on — because the user
  has just connected a provider and chosen those areas. An area where automation
  was previously switched off is left alone.

A separate Daily OS walkthrough teaches the day-planning ritual; it is still
behind a flag and off by default.

## What it owns

The welcome and connect flow; the blank first task and the guide that stands
on its page; the auto-show trigger and re-show cadence; the Settings replay
entry; and the onboarding metrics store and its funnel derivations.

It delegates the first task itself: the page, the recorder, the transcription
and the agent that names and structures the task are the
[tasks](../tasks/README.md), speech and agents features' own. The task page
offers a slot for a guide (`TaskPageGuide`) and knows nothing about
onboarding.

## Where the code lives

```text
lib/features/onboarding/
├── model/ · repository/ · services/ · state/
└── ui/
```

Metrics live in their own database, `onboarding_metrics.sqlite`, and never sync.

## How it works

The flow, why measurement has a dedicated store, the cadence rules, and where the
AI consent flag is written are documented in the knowledge bundle:

**→ [knowledge/features/onboarding.md](../../../knowledge/features/onboarding.md)**
