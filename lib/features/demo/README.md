# Demo mode

Demo mode lets a new user explore a fully working Lotti — the Intergalactic
Penguin Logistics play world — without committing any real data. The demo is
a separate sandbox world with its own databases and files; nothing syncs, and
nothing reaches the real journal except work the user explicitly picks to
copy over in the exit sheet.

## What it does for the user

- **A populated app from the first second.** Twenty-nine linked tasks across
  three areas — the twenty-eight penguin-world tasks each have unique cover
  art, at least two attached photos or operational artifacts, and a four-step
  themed checklist; the guided first-mission task has five checklist items —
  plus logged time, labels, notes, and a fictional AI setup.
- **Lived-in routines.** Six active logistics habits and one retired habit
  carry four imperfect weeks of completions, skips, and failures ending
  yesterday, so there is useful work waiting today.
- **A world worth walking.** Tasks link to each other and to their notes,
  photos and logged sessions, so the per-task knowledge graph opens onto a
  real neighbourhood; due dates are relative to now, so today is today.
- **A year to fly through.** A penguin delegation spends twelve weeks on
  Earth, from Antarctica by way of Nuuk and New York to the launch pad: 33
  events with two to four photos each, six projects, nineteen tasks and a
  summary of most days, for the time tunnel, the events, the projects and the
  people.
- **Ways in.** The onboarding welcome ("Explore with sample data"), a button on
  the empty tasks list and in the empty time tunnel, and Settings → Demo world,
  which stays once the journal fills up. Each one first asks
  whether to download the demo's photos, showing the download's size; the
  demo works without them.
- **Always clearly marked.** A persistent banner sits above the app while the
  demo is active; tapping it (or its Exit button) opens the exit sheet.
- **Exit without losing work.** Leaving keeps the demo world resumable, and
  the exit sheet offers to copy demo-created tasks, entries, and connected AI
  setup into the real journal. Reset and Delete are separate, explicit
  settings actions.
- **Real AI as an opt-in step.** The seeded AI configs are fictional; the
  first AI tap (or a settings row) offers the guided flow to connect a real
  provider — inside the demo only, until copied over on exit.

## Module map

```text
lib/features/demo/
├── seed/    penguin-logistics fixture + locale tables, DemoSeeder,
│            seed manifest, tutorial "first mission" content
│            └── earth_tour/  the journey: plan, builder, text by language
├── media/   immutable R2 catalog + checksummed background hydration,
│            the user's download choice, generated ThumbHash and
│            byte-size maps (make demo_media_thumb_hashes)
├── state/   DemoModeGateway — enter/resume/reseed/exit/delete decisions
├── ui/      banner + scaffold, entry launcher & Try button, photo
│            download prompt, exit sheet, real-AI setup sheet
├── ai/      real-AI availability gate (nudge decision) + the wiring that
│            points seeded tasks/category at the connected real profile
└── copy/    exit copy-over: candidate discovery + the copier
```

The `seed/` fixture doubles as the manual's deterministic screenshot fixture,
so it grows **additively**: never rename, remove or reorder an existing id,
name or list position. Everything the manual quotes stays exactly where it is;
new work is appended. Demo-only content (the guided "first mission") still
lives in `DemoTutorialContent`, and the journey in `DemoEarthTour`, outside the
shared world.

The media catalog (190 images, about 36 MB) is hosted exclusively on
Cloudflare R2. Seeding writes image metadata only and never waits for the
network. Nothing downloads until the user chooses to: entering the demo asks
first, with the size, and the choice is kept in the demo world. In a world
whose user chose to download, every demo-world startup compares the
manifest-owned catalog with tenant-local checksums and downloads missing or
corrupt files in the background; a slow or failed request
is retried on a later startup. While that reconciliation runs, the persistent
demo banner shows its exact completed-item count without blocking the
workspace, and every cover slot already shows the picture's ThumbHash — a
blurred stand-in a few dozen bytes long that ships with the app
(`media/generated/`, backfilled from the bucket by
`make demo_media_thumb_hashes`) and cross-fades into the real picture when it
lands.

## What it delegates

The demo does not know how to create, isolate, or switch worlds. The profile
registry, the guest-world isolation contract (no sync stack, own host ID,
single path authority), `WorldHandle`, and the in-app switch all belong to
[`lib/features/profiles/`](../profiles/README.md).

## How it works

The seed manifest lifecycle, copy-over closure semantics and v1 exclusions,
the real-AI nudge, and the content-ownership rule are documented in the
knowledge bundle:

**→ [knowledge/features/demo.md](../../../knowledge/features/demo.md)**
