# ADR 0194: A Goal Link Ties a Task to the Goal It Serves

- Status: Proposed
- Date: 2026-12-16
- Concepts: [Goal agents](../../knowledge/features/goals.md#tasks-that-serve-a-goal),
  [Entry links](../../knowledge/domain/entry-links.md)

## Context

A goal says what the user wants; nothing said what they would do next to
get there. Goals were measured (habits, numbers, check-ins) but had no tie
to tasks, so a goal such as "run ten kilometres" or "reach a revenue
figure" could not hold the task that moves it this week, the goal's agent
could not see whether any work was under way, and a task could not say
which goal it was for.

Three constraints shaped the tie:

- A goal's check-ins are `BasicLink`s **from** the goal's journal row, and
  every check-in reader walks those links. A task tied by a basic link from
  the goal would be read as a check-in.
- Writing a journal entity notifies every entry that links **to** it
  (`parentLinkedEntityIds`). The goal agent treats a notification of its
  goal's row as a new check-in, which marks its report out of date and can
  cost a model call. A task linked from its goal is edited many times a day.
- Tasks rank below goals in the layer order, so the task page cannot import
  the goals feature.

## Decision

1. **A new `EntryLink` variant, `goal` (`GoalLink`, stored type
   `'GoalLink'`), points from the goal's journal row to the task.** The
   direction matches `ProjectLink` and `RelationshipLink`: the owner is the
   source. Check-in readers select `BasicLink`s only, so they never see it.
2. **A task may serve several goals.** The task's *Goals* row picks any
   number of active goals; the write is the difference between the old and
   the new set.
3. **A goal link does not propagate a task's edits to the goal's row.**
   `parentLinkedEntityIds` leaves `GoalLink` rows out. Instead
   `GoalCheckInNotifier` keeps the task ids of each goal it watches and, on
   a change to one of them, marks that goal's report out of date. It never
   wakes the agent for it. Writing or removing the link itself still
   notifies both ends.
4. **The next step is derived, never stored.** It is the open linked task
   with the earliest due date, else the one created last
   (`goalOpenTasks(...).firstOrNull`). Finishing it promotes the next one
   without a write.
5. **The goal agent reads the work and may propose the next step.** FACTS
   gains a `work` section (next step, up to five other open and five
   recently done tasks, counts; titles only). The tool
   `propose_goal_next_step` is offered only while `work.nextStep` is null
   and no earlier proposal waits, at most once per wake. The proposal is a
   pending change the user confirms; nothing is created before that
   (ADR 0006).
6. **An accepted proposal makes one task on any number of devices.** The
   task's id is derived from the confirmed change item, so accepting twice,
   or on two devices, lands on the same task; a second acceptance only
   repairs a missing link, and a task the user deleted since stays deleted.
7. **Tasks reach goals through two ports** (`taskGoalsProvider`,
   `taskGoalEditorProvider`), filled at the composition root and empty
   while the Goals feature is off, as people on tasks are.

## Consequences

- A build that predates the variant folds it into a `BasicLink` with the
  same endpoints and the same derived id. Such a build lists the task in
  the goal's check-ins and propagates the task's edits to the goal's row,
  so its agent's report goes out of date more often. Reads on current
  builds recover the tie: `JournalDb.goalLinkTargets` and
  `goalLinkSources` also accept a `BasicLink` whose id is the one a goal
  link between those two entries would have. The same id is how a current
  build removes such a row when the task stops serving the goal, and how it
  keeps the task's edits from reaching the goal's row.
- Linking a task still notifies the goal's row once, and the agent reads
  that as activity. Accepted: it is one event per link, not one per edit.
- The task's *Linked from* list leaves goals out, as it does projects and
  people: a goal owns a page that list cannot route to, and the *Goals* row
  already names it.
- The `work` section sends task titles to the goal agent's model. Titles
  are capped at 120 characters and the lists at five; task bodies, notes
  and recordings are not read.
- The system prompt is at its size cap, so the rules for the tool live in
  the tool's own description.

## Alternatives considered

- **Task to goal direction**, as charter links use. A reverse lookup would
  have kept edits away from the goal without a query change, but the
  owner-as-source direction is what project and person links use and what
  the existing typed-link reads are indexed for.
- **A field on the task.** One goal per task, a schema change for older
  builds, and no tombstone to converge a removal across devices.
- **Storing the next step on the goal.** A second source of truth that goes
  stale whenever a task is finished elsewhere.

## Related

- ADR 0042 — typed task relationship links; this variant is not one of its
  five task-to-task verbs and adds nothing to that vocabulary.
- ADR 0096 — an entry link is its natural key, the id the fold above
  recovers.
- ADR 0140 — charter links, the other goal link whose direction carries
  its meaning.
- ADR 0006 — the user as final validator.
