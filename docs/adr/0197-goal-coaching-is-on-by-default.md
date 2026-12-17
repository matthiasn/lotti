# ADR 0197: Goal Coaching Is On by Default

- Status: Proposed
- Date: 2026-12-17
- Follows: the "turn on once unless someone set it" rule of [ADR 0190](0190-documents-replace-the-prompt-menu.md)
- Concepts: [Goal agents](../../knowledge/features/goals.md),
  [onboarding](../../knowledge/features/onboarding.md),
  [profile resolution](../../knowledge/features/ai/profile-resolution.md),
  [navigation](../../knowledge/architecture/navigation.md)

## Context

Goal coaching is made of four parts that each sat behind a switch seeded
off: the Goals page (`enable_unified_goals`), the companion who asks and
answers (`enable_companion`), read-aloud, through which she speaks
(`enable_ai_summary_tts`), and the Day page, whose briefing leads with the
goals (`enable_daily_os_page`). A new user saw none of it, and an existing
user had to find four switches.

A fresh install also had no Settings default profile: onboarding seeds a
profile for the connected provider and attaches it to the chosen areas, but
nothing made it the default. The guided goal setup runs on that default
alone, since a goal that does not exist yet has no category, so the first
thing a new user tried ended in "no model".

## Decision

1. **The four switches seed on.** New installs get Goals, the companion,
   read-aloud and the Day page.
2. **Existing installs are switched on once, unless someone chose.**
   `_turnOnUnlessChosen` generalises ADR 0190's rule to the list
   `defaultOnSinceSeededOff`: a flag that is off and that no version row
   stamps is set on; a stamped value, set here or on a synced device, is
   kept. The write stamps the flag, so it happens once.
3. **First run can end in a resolution.** The areas step offers "Make a
   resolution" beside Continue. It creates the same areas and opens the
   guided goal setup in place of the first task. A key stays required.
4. **Leaving the areas step chooses the default profile when none is
   chosen.** Either ending makes the just-connected provider's seeded profile
   the device's Settings default. A default someone chose is never replaced,
   and a failed write is logged without blocking the step.
5. **Goal surfaces say "coach".** Labels on the Goals page, the goal page,
   its form and its chat no longer say "agent", "signals" or "AI summary".
   Shared surfaces (the agent details panel, People) keep their words.

## Consequences

- An install that turned one of the four off through sync or by hand keeps
  it off; one that never touched them gains a Goals and a Day destination on
  its next start.
- Read-aloud being on shows the speak controls everywhere they exist, not
  only on goal surfaces.
- The Settings default is no longer set by the user alone. It stays
  device-local, and Settings › AI Settings changes or clears it as before.
- Turning Goals off still hides the page, the task row for goals and the
  banners.

## Alternatives considered

- **Seed on for new installs only.** Leaves every existing user without the
  release's main feature unless they find the switches.
- **Force the switches on.** Overrides a choice someone made, and a synced
  device would flip it back and forth.
- **Let the guided setup fall back to a built-in model.** A model the user
  did not choose would run on their words; the setup asks for a default
  instead, and first run now provides one from the provider they connected.
