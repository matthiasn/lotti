# Projects

Projects sit between areas and tasks: a place to group work that belongs
together and see how it is actually going.

A project is not just a folder. It has a status, a target date, and — when a
project agent is attached — a summary and health read that the agent maintains.

## What it does for the user

- **Groups related tasks.** A task belongs to at most one project, and the
  project shows its tasks and their rollup, each row led by the task's cover art
  when it has one. The list groups by the month each task was created, newest
  first, folds finished tasks into a collapsed Done
  group, and offers a Sort and group control (status, priority, due window or
  no grouping; actionability, creation, due date, estimate, priority, last
  update or title) as a popover on desktop and a sheet on a phone. Group
  headers stay pinned while their group scrolls past. Each row sets the time
  tracked against the estimate with a small bar, red once it is exceeded, and
  the project list shows the total tracked on each project. The choice, and which
  groups are folded, is remembered per project.
- **Says where a project stands.** Six statuses: open, active, monitoring, on
  hold (with a required reason), completed, archived. "Monitoring" is for work
  that is not finished but has no time scheduled — checked on when something
  comes up.
- **Feeds day planning.** Active projects form the pool the day planner schedules
  from; open, monitoring and on-hold ones stay available at lower priority;
  completed and archived ones drop out.
- **Keeps a running summary.** A project agent writes a short report and health
  read. Relevant project and linked-task activity schedules one coalesced
  refresh; an idle project has no recurring wake.
- **Keeps its own timeline.** Under the tasks, the project shows what is
  linked straight to it — notes the companion filed under it, entries linked
  to it — newest first, as a task shows its entries. Its tasks' own entries
  stay with those tasks; with nothing linked, the section is not there.
- **Takes notes where it is.** A sticky action bar at the foot of the project
  page records a voice note (its one filled action), writes a note (which
  opens at once), imports an image, or opens the Add sheet for the rest —
  each linked to the project, so it lands in the timeline and the project
  agent reads it. No timer and no stray task: time is tracked on the tasks,
  and tasks are added from the tasks panel.
- **Is honest when it does not know.** If the agent has not produced a usable
  health payload, the detail says that no health assessment exists yet —
  nothing is invented locally. Agent health stays categorical and explains its
  rationale. A project without an agent offers assignment in place.
- **Groups the overview by area.** The projects tab groups projects under their
  category with task counts and filters. It opens on current work, keeps
  completed/archived projects behind All, prioritizes actionable work, and lets
  each category collapse for focus. Agent one-liners load in one overview batch
  and participate in search instead of shifting into rows one by one. An agent
  update refreshes the list in place; it never blanks out while reloading.
- **Shows which model each project agent uses, on request.** A *Show inference
  profile* switch in the filter sheet (off by default) tags every project that
  has an agent with the name of its inference profile, or *No inference
  profile*, so projects can be checked and reassigned one by one.
- **Says which summaries are out of date.** A project change marks its
  agent's summary out of date; with automatic updates on, the summary
  refreshes in the agent's next update slot, at most once per slot across
  devices. The card shows *Out of
  date* with *Update now* and a countdown to that slot, the list marks such
  projects and can filter to them, and agent internals set how often the slot
  comes round (hourly to daily).
- **Opens a project as soon as it is made.** Saving the create form on the
  Projects page opens the new project, the way a tap on its row would; a
  cancelled or failed save stays on the list.
- **Gives a new project's agent the category's profile.** The agent created
  with a project uses the category's default inference profile. When the
  category names none, the agent falls back to the template's profile or
  model; unlike a task's agent, it is never created disabled.
- **Makes room to focus on one project.** On desktop, the project list can be
  hidden after a project is selected and restored without losing its filters,
  search or scroll position. The embedded detail has no misleading Back action.
- **Reads verdict first.** The AI card's header carries the health verdict
  and how long ago the agent reported; the summary is the headline, a blocked
  task is a chip with the task list's own blocked glyph that names it and
  opens it, and the health reasoning and confidence wait behind Read more.
- **Keeps agent output actionable.** When the agent wants to change the
  project itself (its status), **Needs your OK** comes first, as a before →
  after with **Apply** and **Keep as is**. Under it, **Up next** lists the
  agent's current next steps as one compact list, priority leading each row as
  a glyph. Each step offers two labelled actions: **Add
  task** creates a project-linked task and links the step to it, **Dismiss**
  sets it aside; on touch a swipe right or left does the same. Both can be
  undone, and a decided step stays in place with its tag instead of vanishing.
  The new task lights up in the list below, and the step's "Added → title"
  link scrolls it into view. A task the agent wants to create joins the same
  list, ranked by its priority and marked *Proposed*, with the same two
  actions. Bulk actions add or dismiss everything open. Deciding a proposal can
  be undone for eight seconds, which puts the project back and reopens the
  proposal. **Proposals do not accumulate.** A wake sees what is still awaiting a decision, is
  refused when it proposes a status the project already has or a change
  already on screen, and can withdraw one that has gone stale — landing that
  withdrawal with the same wake's replacements, so nothing blinks empty. Each
  successful analysis replaces the next-steps list; a run that was already fully
  decided collapses to a one-line summary with its history, and an empty run
  says when the agent last looked.

The whole visible experience is behind a feature flag; with it off there is no
projects tab, no category projects section, and no project chip on tasks.

## What it owns

Project persistence and editing; task-to-project linking; the top-level projects
tab; both project detail pages; project health assembled from project-agent
reports; and the filters and grouped list models the tab uses.
Project membership is category-scoped: repository writes reject moving a
project to another category while it has linked tasks or a live project agent.

## Where the code lives

```text
lib/features/projects/
├── model/ · repository/ · service/ · state/
└── ui/{pages,widgets}
```

## How it works

The data model and its denormalized membership column, the coalesced read paths,
how health is composed from agent reports, and the three ways a project agent
wakes are documented in the knowledge bundle:

**→ [knowledge/features/projects.md](../../../knowledge/features/projects.md)**
