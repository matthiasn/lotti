# ADR 0196: Goal Blocks Are One Catalog, Seen and Heard

- Status: Proposed
- Date: 2026-12-17
- Concepts: [Goal agents](../../knowledge/features/goals.md#goal-blocks),
  [Daily OS UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md#the-written-day-briefing)

## Context

The Goals page says what each goal asks for today (ADR 0194 and the page's
rows). The day starts somewhere else: on the Agenda, whose briefing card
knew a goal only by its title and whether the day met it. A goal that
needed a run today was one row far down the page.

Two surfaces drawing the same goal had to agree on it, and the briefing is
read aloud: whatever is drawn at its head must also be said. Agent replies
are already drawn from A2UI surfaces (`AgentReplySurfaces`), which is also
how an agent will arrange a surface later.

## Decision

1. **A goal block is one record with a drawn and a spoken form.**
   `GoalBlock` (`lib/features/goals/ui/a2ui/goal_block_catalog.dart`) holds
   a component name, the widget for a goal id and the sentence for it. The
   A2UI `goalBlockCatalog` and `goalSurfaceSpokenText` are both derived from
   the one list `goalBlocks`, so a block cannot be drawn without being
   heard. A test walks the list and fails for a block that says nothing.
2. **A surface names goals, never their data.** A component carries only
   `goalId`. The block reads the goal live through the providers the Goals
   page reads (`goalHomeRowProvider`), so nothing is snapshotted into the
   surface, two surfaces cannot disagree about a goal, and a reload updates
   the block in place.
3. **The app composes the surface for now.** `goalTodaySurface`
   (`lib/features/goals/model/goal_surface.dart`) lists one `GoalToday`
   block per goal. The message is ordinary A2UI v1.0, so an agent can
   compose the same surface later without a change to the catalog.
4. **The day briefing leads with the goals, today only.** The card shows
   the coach's line and one block per goal under Today, above the written
   briefing and without a model call. Read aloud, the goals come first on
   the card and in the header companion's briefing. Another day has no
   goals at its head: only today has something still asked for.
5. **A goal is on the day once.** The Agenda's Goals section leaves out the
   goals the briefing shows above.
6. **The model is told what the blocks show, and not to repeat it.** Today
   `DayBriefingFacts` carries per goal whether it needs the user, whether
   it is behind, the habits open today by name, the period's count and the
   next step. These are titles, names and counts, inside ADR 0193's
   boundary. The prompt says the goals are already shown and asks for the
   day weighed against them.

## Consequences

- The briefing card has something to show and say every morning before any
  model is asked.
- Component ids must be identifiers, and goal ids are UUIDs, so a block's
  id is derived from the goal id. It is stable for a goal, which is what
  keeps its row mounted when the goals around it change.
- A build that does not know a block draws nothing for it and says nothing.
- A goal's promise is not sent to the briefing's model. It stays in the goal
  agent's own facts (ADR 0195).
- A task that is a goal's next step and due today is still listed under the
  due tasks: the goal's row cannot tick it off yet.

## Alternatives considered

- **Draw the Goals page's row widget in the card directly.** Less code now,
  but the spoken form would be a second list to keep in step, and an agent
  could not arrange the surface.
- **Put the goal's numbers into the surface.** A snapshot goes stale the
  moment a habit is marked, and the count on the card would differ from the
  one on the Goals page.
- **Let the model write the goal lines.** The card would be empty until
  asked, and a count written by a model can be wrong.

## Related

- ADR 0193: the briefing's facts are typed; the goal fields stay within it.
- ADR 0194: the next step a block names.
